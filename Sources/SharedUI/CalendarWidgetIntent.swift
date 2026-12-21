import AppIntents
import WidgetKit

struct CalendarWidgetIntent: AppIntent {
    static var title: LocalizedStringResource = "Cập nhật Song lịch"
    static var description = IntentDescription("Đổi chế độ, chọn ngày hoặc chuyển tháng ngay trên widget.")
    static var openAppWhenRun: Bool = false
    static var isDiscoverable: Bool = false

    @Parameter(title: "Thao tác") var operation: String
    @Parameter(title: "Giá trị") var value: Int
    @Parameter(title: "Chế độ") var mode: String

    init() { operation = "today"; value = 0; mode = "both" }

    init(action: CalendarAction) {
        self.init()
        switch action {
        case .setMode(let mode): operation = "mode"; self.mode = mode.rawValue
        case .selectDay(let day): operation = "day"; value = day
        case .shiftMonth(let kind, let offset): operation = kind == .solar ? "solarMonth" : "lunarMonth"; value = offset
        case .today: operation = "today"
        case .setSecondary(let enabled): operation = "secondary"; value = enabled ? 1 : 0
        }
    }

    func perform() async throws -> some IntentResult {
        let action: CalendarAction
        switch operation {
        case "mode":
            guard let displayMode = CalendarDisplayMode(rawValue: mode) else { return .result() }
            action = .setMode(displayMode)
        case "day": action = .selectDay(value)
        case "solarMonth": action = .shiftMonth(.solar, value)
        case "lunarMonth": action = .shiftMonth(.lunar, value)
        case "secondary": action = .setSecondary(value != 0)
        case "today": action = .today
        default: return .result()
        }
        // Complete the write before returning: WidgetKit then reloads its timeline.
        // The explicit reload also updates other instances sharing this state.
        do { try StateRepository.live().update(action) }
        catch {
            // Reload persisted state; setup/read failures offer a link to the app.
            WidgetCenter.shared.reloadTimelines(ofKind: SongLichConstants.widgetKind)
            return .result()
        }
        WidgetCenter.shared.reloadTimelines(ofKind: SongLichConstants.widgetKind)
        return .result()
    }
}

enum SongLichConstants {
    static let widgetKind = "SongLichCalendar"
    static let appURL = URL(string: "songlich://calendar")!
}
