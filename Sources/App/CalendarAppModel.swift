import Combine
import Foundation
import WidgetKit

@MainActor
final class CalendarAppModel: ObservableObject {
    @Published var state = CalendarState()
    @Published var now = Date()
    @Published var issue: String?

    init() { reload() }

    func reload() {
        now = Date()
        do {
            let loaded = try StateRepository.live().load()
            if state != loaded { state = loaded }
            issue = nil
        } catch { issue = error.localizedDescription }
    }

    func perform(_ action: CalendarAction) {
        do {
            state = try StateRepository.live().update(action)
            issue = nil
            WidgetCenter.shared.reloadTimelines(ofKind: SongLichConstants.widgetKind)
        } catch { issue = error.localizedDescription }
        now = Date()
    }

    func reset() {
        do {
            state = try StateRepository.live().reset()
            issue = nil
            WidgetCenter.shared.reloadTimelines(ofKind: SongLichConstants.widgetKind)
        } catch { issue = error.localizedDescription }
    }
}
