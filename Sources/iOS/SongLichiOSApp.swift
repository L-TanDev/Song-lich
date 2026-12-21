import SwiftUI

@main
struct SongLichiOSApp: App {
    @StateObject private var model = CalendarAppModel()

    private var calendar: Calendar {
        var value = Calendar(identifier: .gregorian)
        value.timeZone = .vietnam
        return value
    }

    var body: some Scene {
        WindowGroup {
            CalendarPhoneView(model: model)
                .environment(\.locale, Locale(identifier: "vi_VN"))
                .environment(\.calendar, calendar)
                .environment(\.timeZone, .vietnam)
                .onOpenURL { _ in model.reload() }
        }
    }
}
