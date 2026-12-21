import Foundation
import Darwin

enum StateRepositoryError: Error, LocalizedError {
    case groupUnavailable, lockFailed, corruptData
    var errorDescription: String? {
        switch self {
        case .groupUnavailable: return "Chưa truy cập được dữ liệu chung. Chọn cùng Signing Team cho app và widget theo README."
        case .lockFailed: return "Chưa thể lưu thay đổi. Hãy thử lại."
        case .corruptData: return "Dữ liệu đã lưu không hợp lệ. Dùng ‘Đặt lại dữ liệu’ trong ứng dụng."
        }
    }
}

/// Atomic file replacement plus flock protects read-modify-write across the app
/// and WidgetKit processes. Tests supply an isolated temporary directory.
struct StateRepository: Sendable {
    let directory: URL?

    static func appGroupIdentifier(bundle: Bundle = .main) -> String? {
        guard let value = bundle.object(forInfoDictionaryKey: "SongLichAppGroup") as? String,
              !value.hasPrefix("."), !value.contains("$("), !value.isEmpty else { return nil }
        return value
    }

    static func live() -> StateRepository {
        guard let identifier = appGroupIdentifier(),
              let container = FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: identifier) else {
            return StateRepository(directory: nil)
        }
        return StateRepository(directory: container.appendingPathComponent("SongLich", isDirectory: true))
    }

    func load() throws -> CalendarState {
        try withLock { folder in try read(from: folder) }
    }

    @discardableResult
    func update(_ action: CalendarAction, now: Date = Date()) throws -> CalendarState {
        try withLock { folder in
            var state = try read(from: folder)
            state.apply(action, now: now)
            try JSONEncoder().encode(state).write(to: folder.appendingPathComponent("state.json"), options: .atomic)
            return state
        }
    }

    func reset() throws -> CalendarState {
        try withLock { folder in
            let state = CalendarState()
            try JSONEncoder().encode(state).write(to: folder.appendingPathComponent("state.json"), options: .atomic)
            return state
        }
    }

    private func read(from folder: URL) throws -> CalendarState {
        let file = folder.appendingPathComponent("state.json")
        guard FileManager.default.fileExists(atPath: file.path) else { return CalendarState() }
        let data = try Data(contentsOf: file)
        guard let state = try? JSONDecoder().decode(CalendarState.self, from: data),
              state.selectedDay.map({ VietnameseCalendar.supportedDays.contains($0) }) ?? true else {
            throw StateRepositoryError.corruptData
        }
        return state
    }

    private func withLock<T>(_ operation: (URL) throws -> T) throws -> T {
        guard let folder = directory else { throw StateRepositoryError.groupUnavailable }
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        let descriptor = open(folder.appendingPathComponent("state.lock").path, O_CREAT | O_RDWR, mode_t(0o600))
        guard descriptor >= 0 else { throw StateRepositoryError.lockFailed }
        defer { close(descriptor) }
        guard flock(descriptor, LOCK_EX) == 0 else { throw StateRepositoryError.lockFailed }
        defer { flock(descriptor, LOCK_UN) }
        return try operation(folder)
    }
}
