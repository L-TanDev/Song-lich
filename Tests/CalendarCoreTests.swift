import XCTest
#if SWIFT_PACKAGE
@testable import SongLichCore
#else
@testable import SongLich
#endif

final class CalendarCoreTests: XCTestCase {
    private func date(_ year: Int, _ month: Int, _ day: Int) -> CivilDate {
        CivilDate(year: year, month: month, day: day)
    }

    func testIndependentTetFixturesIncludingVietnamChinaDifferences() throws {
        // Reference links and scope of the historical UTC+7 model: SOURCES.md.
        let fixtures = [(1900,1,31), (1985,1,21), (2007,2,17), (2020,1,25),
                        (2021,2,12), (2022,2,1), (2023,1,22), (2024,2,10),
                        (2025,1,29), (2026,2,17), (2027,2,6), (2028,1,26),
                        (2029,2,13), (2030,2,2), (2031,1,23), (2032,2,11),
                        (2033,1,31), (2034,2,19), (2035,2,8), (2053,2,18)]
        for (year, month, day) in fixtures {
            let expected = LunarDate(year: year, month: 1, day: 1, isLeapMonth: false)
            XCTAssertEqual(try VietnameseCalendar.lunar(from: date(year, month, day)), expected, "Tết \(year)")
            XCTAssertEqual(try VietnameseCalendar.solar(from: expected), date(year, month, day))
        }
    }

    func testDesignAndMonthBoundaryFixtures() throws {
        let fixtures = [(2026,11,1,9,23), (2026,11,9,10,1), (2026,12,8,10,30),
                        (2026,12,9,11,1), (2026,12,21,11,13), (2027,1,7,11,30), (2027,1,8,12,1)]
        for (year, month, day, lunarMonth, lunarDay) in fixtures {
            let result = try VietnameseCalendar.lunar(from: date(year, month, day))
            XCTAssertEqual(result, LunarDate(year: 2026, month: lunarMonth, day: lunarDay, isLeapMonth: false))
        }
    }

    func testLeapMonthsAndInvalidInputs() throws {
        XCTAssertEqual(try VietnameseCalendar.lunar(from: date(2025,7,25)),
                       LunarDate(year: 2025, month: 6, day: 1, isLeapMonth: true))
        XCTAssertEqual(VietnameseCalendar.months(in: 2025).filter(\.isLeapMonth).map(\.month), [6])
        XCTAssertEqual(VietnameseCalendar.months(in: 2033).filter(\.isLeapMonth).map(\.month), [11])
        XCTAssertThrowsError(try VietnameseCalendar.solar(from: LunarDate(year: 2026, month: 6, day: 1, isLeapMonth: true)))
        XCTAssertThrowsError(try VietnameseCalendar.solar(from: LunarDate(year: 2025, month: 6, day: 31, isLeapMonth: false)))
        XCTAssertThrowsError(try VietnameseCalendar.lunar(from: date(2026,2,30)))
        XCTAssertThrowsError(try VietnameseCalendar.lunar(from: date(2100,1,1)))
        XCTAssertThrowsError(try VietnameseCalendar.lunar(from: date(Int.max,1,1)))
    }

    func testAllSupportedDaysRoundTripAndMonthContinuity() throws {
        for day in VietnameseCalendar.supportedDays {
            let solar = CivilDate(dayNumber: day)
            XCTAssertEqual(solar.dayNumber, day)
            let lunar = try VietnameseCalendar.lunar(from: solar)
            XCTAssertEqual(try VietnameseCalendar.solar(from: lunar), solar, solar.numericLabel)
        }
        let months = VietnameseCalendar.allMonths
        for (left, right) in zip(months, months.dropFirst()) {
            XCTAssertTrue([29, 30].contains(left.dayCount))
            XCTAssertEqual(left.endDay + 1, right.startDay)
        }
    }

    func testNavigationClampsDayAndTraversesLeapMonth() throws {
        XCTAssertEqual(date(2024,1,31).movingSolarMonth(1), date(2024,2,29))
        XCTAssertEqual(date(2026,1,31).movingSolarMonth(1), date(2026,2,28))
        let regular = try VietnameseCalendar.solar(from: LunarDate(year: 2025, month: 6, day: 10, isLeapMonth: false))
        let next = VietnameseCalendar.movingLunarMonth(from: regular, by: 1)
        XCTAssertEqual(try VietnameseCalendar.lunar(from: next), LunarDate(year: 2025, month: 6, day: 10, isLeapMonth: true))
        XCTAssertEqual(VietnameseCalendar.movingLunarMonth(from: VietnameseCalendar.minimum, by: -1), VietnameseCalendar.minimum)
        XCTAssertEqual(VietnameseCalendar.movingLunarMonth(from: VietnameseCalendar.maximum, by: 1), VietnameseCalendar.maximum)
    }

    func testMidnightFollowTodayAndModePreserveSelection() throws {
        let before = ISO8601DateFormatter().date(from: "2026-12-21T16:59:59Z")!
        let after = before.addingTimeInterval(2)
        var state = CalendarState()
        XCTAssertEqual(state.selectedDate(at: before), date(2026,12,21))
        XCTAssertEqual(state.selectedDate(at: after), date(2026,12,22))
        state.apply(.selectDay(date(2026,12,9).dayNumber), now: before)
        state.apply(.setMode(.lunar), now: before)
        XCTAssertEqual(state.selectedDate(at: after), date(2026,12,9))
        state.apply(.today, now: after)
        XCTAssertNil(state.selectedDay)
        XCTAssertEqual(state.selectedDate(at: after), date(2026,12,22))
        let timeline = CalendarTimeline.dates(after: before)
        XCTAssertEqual(timeline.count, 8)
        XCTAssertEqual(CivilDate(instant: timeline[1]), date(2026,12,22))
        XCTAssertEqual(timeline[1].timeIntervalSince(before), 1, accuracy: 0.001)
        state.apply(.selectDay(Int.max), now: before)
        XCTAssertEqual(state.selectedDate(at: before), VietnameseCalendar.maximum)
        state.apply(.selectDay(Int.min), now: before)
        XCTAssertEqual(state.selectedDate(at: before), VietnameseCalendar.minimum)
    }

    func testPersistenceCorruptionAndConcurrentWriters() throws {
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: folder) }
        let store = StateRepository(directory: folder)
        XCTAssertEqual(try store.load(), CalendarState())
        let lock = NSLock()
        var errors: [Error] = []
        DispatchQueue.concurrentPerform(iterations: 80) { index in
            do { try store.update(index % 2 == 0 ? .setMode(.lunar) : .setSecondary(true)) }
            catch { lock.lock(); errors.append(error); lock.unlock() }
        }
        XCTAssertTrue(errors.isEmpty)
        let saved = try store.load()
        XCTAssertEqual(saved.mode, .lunar)
        XCTAssertTrue(saved.showsSecondaryDay)
        try Data("corrupted".utf8).write(to: folder.appendingPathComponent("state.json"))
        XCTAssertThrowsError(try store.load())
        XCTAssertEqual(try store.reset(), CalendarState())
        XCTAssertThrowsError(try StateRepository(directory: nil).update(.today))
    }
}
