import Foundation

enum CalendarDisplayMode: String, Codable, CaseIterable, Identifiable, Sendable {
    case solar, lunar, both
    var id: String { rawValue }
    var title: String {
        switch self { case .solar: return "Dương"; case .lunar: return "Âm"; case .both: return "Song lịch" }
    }
}

enum CalendarKind: String, Sendable { case solar, lunar }

struct CalendarState: Codable, Equatable, Sendable {
    var mode: CalendarDisplayMode = .both
    /// nil means follow today's date, including future timeline entries.
    var selectedDay: Int? = nil
    var showsSecondaryDay = false

    func selectedDate(at instant: Date) -> CivilDate {
        if let selectedDay {
            return CivilDate(dayNumber: min(VietnameseCalendar.maximum.dayNumber, max(VietnameseCalendar.minimum.dayNumber, selectedDay)))
        }
        return VietnameseCalendar.clamped(CivilDate(instant: instant))
    }

    mutating func apply(_ action: CalendarAction, now: Date) {
        switch action {
        case .setMode(let value): mode = value
        case .selectDay(let value): selectedDay = min(VietnameseCalendar.maximum.dayNumber, max(VietnameseCalendar.minimum.dayNumber, value))
        case .shiftMonth(let kind, let offset):
            // Intents accept external parameters too; constrain them before arithmetic.
            let step = max(-1, min(1, offset))
            let current = selectedDate(at: now)
            let next = kind == .solar ? current.movingSolarMonth(step) : VietnameseCalendar.movingLunarMonth(from: current, by: step)
            selectedDay = VietnameseCalendar.clamped(next).dayNumber
        case .today: selectedDay = nil
        case .setSecondary(let value): showsSecondaryDay = value
        }
    }
}

enum CalendarAction: Sendable {
    case setMode(CalendarDisplayMode)
    case selectDay(Int)
    case shiftMonth(CalendarKind, Int)
    case today
    case setSecondary(Bool)
}

enum CalendarTimeline {
    static func dates(after now: Date, days: Int = 7) -> [Date] {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = .vietnam
        let start = calendar.startOfDay(for: now)
        return [now] + (1...max(1, days)).compactMap { calendar.date(byAdding: .day, value: $0, to: start) }
    }
}
