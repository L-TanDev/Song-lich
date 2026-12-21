import Foundation

struct LunarDate: Equatable, Sendable {
    let year: Int
    let month: Int
    let day: Int
    let isLeapMonth: Bool
    var numericLabel: String { "\(day)/\(month)/\(year)" + (isLeapMonth ? " (nhuận)" : "") }
}

struct LunarMonth: Identifiable, Hashable, Sendable {
    let year: Int
    let month: Int
    let isLeapMonth: Bool
    let startDay: Int
    let dayCount: Int
    var id: Int { startDay }
    var endDay: Int { startDay + dayCount - 1 }
    var label: String { "Tháng \(month)" + (isLeapMonth ? " nhuận" : "") }
}

enum CalendarError: Error, LocalizedError {
    case unsupportedDate, invalidLunarDate
    var errorDescription: String? {
        switch self {
        case .unsupportedDate: return "Chọn ngày dương trong khoảng 01/01/1900–31/12/2099."
        case .invalidLunarDate: return "Ngày âm hoặc tháng nhuận không tồn tại trong năm đã chọn."
        }
    }
}

/// Modern Vietnamese calendar rules, computed at UTC+7 throughout the range.
/// Historical regional/time-zone changes are intentionally outside this model.
enum VietnameseCalendar {
    static let minimum = CivilDate(year: 1900, month: 1, day: 1)
    static let maximum = CivilDate(year: 2099, month: 12, day: 31)
    static let supportedDays = minimum.dayNumber...maximum.dayNumber

    // Immutable, initialized once by Swift. Shared safely between intent threads.
    static let allMonths: [LunarMonth] = (1898...2100).flatMap { cycle(winterYear: $0) }

    private static func cycle(winterYear: Int) -> [LunarMonth] {
        let first = Astronomy.winterMonthLunation(year: winterYear)
        let next = Astronomy.winterMonthLunation(year: winterYear + 1)
        let count = next - first
        precondition(count == 12 || count == 13, "Invalid astronomical year")
        let starts = (first...next).map { Astronomy.newMoonDay(lunation: $0) }
        let leapIndex: Int? = count == 13 ? (1..<count).first {
            Astronomy.principalTermAtStart(of: starts[$0]) == Astronomy.principalTermAtStart(of: starts[$0 + 1])
        } : nil
        precondition(count != 13 || leapIndex != nil, "Leap month not found")
        return (0..<count).map { index in
            let adjustment = leapIndex.map { index >= $0 ? 1 : 0 } ?? 0
            let month = (10 + index - adjustment) % 12 + 1
            return LunarMonth(year: month >= 11 ? winterYear : winterYear + 1,
                              month: month, isLeapMonth: index == leapIndex,
                              startDay: starts[index], dayCount: starts[index + 1] - starts[index])
        }
    }

    static func month(containing dayNumber: Int) -> LunarMonth {
        // Upper bound search; callers use supported Gregorian days or adjacent grids.
        var lo = 0, hi = allMonths.count
        while lo < hi {
            let mid = (lo + hi) / 2
            if allMonths[mid].startDay <= dayNumber { lo = mid + 1 } else { hi = mid }
        }
        return allMonths[max(0, lo - 1)]
    }

    static func lunar(from solar: CivilDate) throws -> LunarDate {
        guard (1900...2099).contains(solar.year), solar.isValid, supportedDays.contains(solar.dayNumber) else { throw CalendarError.unsupportedDate }
        let month = month(containing: solar.dayNumber)
        return LunarDate(year: month.year, month: month.month,
                         day: solar.dayNumber - month.startDay + 1, isLeapMonth: month.isLeapMonth)
    }

    static func solar(from lunar: LunarDate) throws -> CivilDate {
        guard let month = allMonths.first(where: {
            $0.year == lunar.year && $0.month == lunar.month && $0.isLeapMonth == lunar.isLeapMonth
        }), (1...month.dayCount).contains(lunar.day) else { throw CalendarError.invalidLunarDate }
        let result = CivilDate(dayNumber: month.startDay + lunar.day - 1)
        guard supportedDays.contains(result.dayNumber) else { throw CalendarError.unsupportedDate }
        return result
    }

    static func months(in year: Int) -> [LunarMonth] {
        allMonths.filter { $0.year == year && $0.endDay >= minimum.dayNumber && $0.startDay <= maximum.dayNumber }
    }

    static func movingLunarMonth(from solar: CivilDate, by offset: Int) -> CivilDate {
        let month = month(containing: solar.dayNumber)
        guard let current = allMonths.firstIndex(where: { $0.id == month.id }) else { return solar }
        let index = max(0, min(allMonths.count - 1, current + offset))
        let destination = allMonths[index]
        let day = min(solar.dayNumber - month.startDay + 1, destination.dayCount)
        return clamped(CivilDate(dayNumber: destination.startDay + day - 1))
    }

    static func clamped(_ date: CivilDate) -> CivilDate {
        CivilDate(dayNumber: min(maximum.dayNumber, max(minimum.dayNumber, date.dayNumber)))
    }

    static func yearName(_ year: Int) -> String {
        let stems = ["Giáp", "Ất", "Bính", "Đinh", "Mậu", "Kỷ", "Canh", "Tân", "Nhâm", "Quý"]
        let branches = ["Tý", "Sửu", "Dần", "Mão", "Thìn", "Tỵ", "Ngọ", "Mùi", "Thân", "Dậu", "Tuất", "Hợi"]
        return stems[(year + 6) % 10] + " " + branches[(year + 8) % 12]
    }
}
