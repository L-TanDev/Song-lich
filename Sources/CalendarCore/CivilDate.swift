import Foundation

/// A Gregorian calendar day, independent of the machine's time zone and DST.
struct CivilDate: Hashable, Codable, Sendable, Comparable {
    let year: Int
    let month: Int
    let day: Int

    init(year: Int, month: Int, day: Int) {
        self.year = year
        self.month = month
        self.day = day
    }

    init(dayNumber: Int) {
        let a = dayNumber + 32044
        let b = (4 * a + 3) / 146097
        let c = a - (146097 * b) / 4
        let d = (4 * c + 3) / 1461
        let e = c - (1461 * d) / 4
        let m = (5 * e + 2) / 153
        self.init(year: 100 * b + d - 4800 + m / 10,
                  month: m + 3 - 12 * (m / 10),
                  day: e - (153 * m + 2) / 5 + 1)
    }

    init(instant: Date, timeZone: TimeZone = .vietnam) {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = timeZone
        let parts = calendar.dateComponents([.year, .month, .day], from: instant)
        self.init(year: parts.year!, month: parts.month!, day: parts.day!)
    }

    var dayNumber: Int {
        let a = (14 - month) / 12
        let y = year + 4800 - a
        let m = month + 12 * a - 3
        return day + (153 * m + 2) / 5 + 365 * y + y / 4 - y / 100 + y / 400 - 32045
    }

    var isValid: Bool {
        (1...12).contains(month) && (1...Self.daysInMonth(year: year, month: month)).contains(day)
    }

    var mondayBasedWeekday: Int { dayNumber % 7 }
    var weekdayName: String { ["Thứ Hai", "Thứ Ba", "Thứ Tư", "Thứ Năm", "Thứ Sáu", "Thứ Bảy", "Chủ Nhật"][mondayBasedWeekday] }
    var numericLabel: String { "\(day)/\(month)/\(year)" }

    func date(timeZone: TimeZone = .vietnam) -> Date {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = timeZone
        // Local noon avoids midnight normalization in date pickers.
        return calendar.date(from: DateComponents(year: year, month: month, day: day, hour: 12))!
    }

    static func daysInMonth(year: Int, month: Int) -> Int {
        switch month {
        case 2: return year % 4 == 0 && (year % 100 != 0 || year % 400 == 0) ? 29 : 28
        case 4, 6, 9, 11: return 30
        default: return 31
        }
    }

    func movingSolarMonth(_ offset: Int) -> CivilDate {
        let ordinal = year * 12 + month - 1 + offset
        let y = ordinal / 12, m = ordinal % 12 + 1
        return CivilDate(year: y, month: m, day: min(day, Self.daysInMonth(year: y, month: m)))
    }

    static func < (lhs: CivilDate, rhs: CivilDate) -> Bool { lhs.dayNumber < rhs.dayNumber }
}

extension TimeZone {
    static let vietnam = TimeZone(secondsFromGMT: 7 * 3600)!
}
