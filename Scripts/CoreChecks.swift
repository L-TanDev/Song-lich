import Foundation

@main
struct CoreCheck {
    static func main() throws {
        var failures = [String]()
        var assertions = 0
        func expect(_ condition: @autoclosure () -> Bool, _ label: String) {
            assertions += 1
            if !condition() { failures.append(label) }
        }
        let fixtures = [(1900,1,31), (1985,1,21), (2007,2,17), (2020,1,25), (2021,2,12),
                        (2022,2,1), (2023,1,22), (2024,2,10), (2025,1,29), (2026,2,17),
                        (2027,2,6), (2028,1,26), (2029,2,13), (2030,2,2), (2031,1,23),
                        (2032,2,11), (2033,1,31), (2034,2,19), (2035,2,8), (2053,2,18)]
        for (y,m,d) in fixtures {
            let result = try VietnameseCalendar.lunar(from: CivilDate(year:y,month:m,day:d))
            expect(result == LunarDate(year:y,month:1,day:1,isLeapMonth:false), "Tet \(y): \(result)")
        }
        for day in VietnameseCalendar.supportedDays {
            let solar = CivilDate(dayNumber: day)
            let lunar = try VietnameseCalendar.lunar(from: solar)
            let back = try VietnameseCalendar.solar(from: lunar)
            expect(solar.dayNumber == day && back == solar, "Roundtrip \(solar)")
        }
        let months = VietnameseCalendar.allMonths
        for (a,b) in zip(months,months.dropFirst()) {
            expect([29,30].contains(a.dayCount) && a.endDay+1 == b.startDay, "Month continuity \(a)")
        }
        expect(VietnameseCalendar.months(in:2025).filter(\.isLeapMonth).map(\.month) == [6], "Leap 2025")
        expect(VietnameseCalendar.months(in:2033).filter(\.isLeapMonth).map(\.month) == [11], "Leap 2033")
        let current = try VietnameseCalendar.lunar(from:CivilDate(year:2026,month:12,day:21))
        expect(current == LunarDate(year:2026,month:11,day:13,isLeapMonth:false), "Design date")
        expect(CivilDate(year:2024,month:1,day:31).movingSolarMonth(1) == CivilDate(year:2024,month:2,day:29), "Leap February")
        let ordinary6 = try VietnameseCalendar.solar(from: LunarDate(year:2025,month:6,day:10,isLeapMonth:false))
        let leap6 = try VietnameseCalendar.lunar(from:VietnameseCalendar.movingLunarMonth(from:ordinary6,by:1))
        expect(leap6 == LunarDate(year:2025,month:6,day:10,isLeapMonth:true), "Traverse leap month")
        do {
            _ = try VietnameseCalendar.solar(from:LunarDate(year:2026,month:6,day:1,isLeapMonth:true))
            failures.append("Accepted invalid leap month")
        } catch CalendarError.invalidLunarDate { assertions += 1 }
        let before = ISO8601DateFormatter().date(from:"2026-12-21T16:59:59Z")!
        let after = before.addingTimeInterval(2)
        var state = CalendarState()
        expect(state.selectedDate(at:before).day == 21 && state.selectedDate(at:after).day == 22, "Midnight")
        state.apply(.selectDay(CivilDate(year:2026,month:12,day:9).dayNumber),now:before)
        state.apply(.setMode(.lunar),now:before)
        expect(state.selectedDate(at:after).day == 9 && state.mode == .lunar, "Mode preserves date")
        state.apply(.today,now:after)
        expect(state.selectedDay == nil && state.selectedDate(at:after).day == 22, "Follow today")
        expect(CalendarTimeline.dates(after:before)[1].timeIntervalSince(before) == 1, "Timeline midnight")
        state.apply(.selectDay(Int.max),now:before)
        expect(state.selectedDate(at:before) == VietnameseCalendar.maximum, "Hostile integer")
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at:folder) }
        let store = StateRepository(directory:folder)
        let initial = try store.load()
        expect(initial == CalendarState(), "Initial storage")
        let mutex = NSLock()
        var errors = [String]()
        DispatchQueue.concurrentPerform(iterations:80) { i in
            do { try store.update(i % 2 == 0 ? .setMode(.lunar) : .setSecondary(true)) }
            catch { mutex.lock(); errors.append(error.localizedDescription); mutex.unlock() }
        }
        let saved = try store.load()
        expect(errors.isEmpty && saved.mode == .lunar && saved.showsSecondaryDay, "Concurrent persistence")
        try Data("corrupt".utf8).write(to:folder.appendingPathComponent("state.json"))
        do { _ = try store.load(); failures.append("Accepted corrupt state") }
        catch StateRepositoryError.corruptData { assertions += 1 }
        let reset = try store.reset()
        expect(reset == CalendarState(), "Reset storage")
        print("Checked \(VietnameseCalendar.supportedDays.count) Gregorian days; \(fixtures.count) independent Tet fixtures; \(assertions) assertions")
        if !failures.isEmpty {
            for failure in failures { print("FAIL: \(failure)") }
            exit(1)
        }
        print("All core checks passed")
    }
}
