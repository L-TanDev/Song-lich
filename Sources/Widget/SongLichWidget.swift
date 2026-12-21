import SwiftUI
import WidgetKit

struct CalendarEntry: TimelineEntry {
    let date: Date
    let state: CalendarState
    var issue: String? = nil
}

struct CalendarProvider: TimelineProvider {
    func placeholder(in context: Context) -> CalendarEntry {
        CalendarEntry(date: Date(), state: CalendarState())
    }

    func getSnapshot(in context: Context, completion: @escaping (CalendarEntry) -> Void) {
        completion(context.isPreview ? placeholder(in: context) : currentEntry())
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<CalendarEntry>) -> Void) {
        let current = currentEntry()
        let entries = CalendarTimeline.dates(after: current.date).map {
            CalendarEntry(date: $0, state: current.state, issue: current.issue)
        }
        completion(Timeline(entries: entries, policy: .atEnd))
    }

    private func currentEntry() -> CalendarEntry {
        do { return CalendarEntry(date: Date(), state: try StateRepository.live().load()) }
        catch { return CalendarEntry(date: Date(), state: CalendarState(), issue: error.localizedDescription) }
    }
}

struct SongLichEntryView: View {
    let entry: CalendarEntry
    @Environment(\.widgetFamily) private var family

    var body: some View {
        SongLichWidgetContent(state: entry.state, referenceDate: entry.date, family: family, issue: entry.issue)
            .containerBackground(for: .widget) { SongLichColors.background }
            .widgetURL(SongLichConstants.appURL)
    }
}

struct SongLichCalendarWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: SongLichConstants.widgetKind, provider: CalendarProvider()) { entry in
            SongLichEntryView(entry: entry)
        }
        .configurationDisplayName("Song lịch")
        .description("Xem, chuyển đổi và đối chiếu lịch âm Việt Nam với lịch dương.")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
        .contentMarginsDisabled()
    }
}

@main
struct SongLichWidgetBundle: WidgetBundle {
    var body: some Widget { SongLichCalendarWidget() }
}

struct SongLichWidgetPreviews: PreviewProvider {
    static var previews: some View {
        Group {
            SongLichEntryView(entry: CalendarEntry(date: Date(), state: CalendarState()))
                .previewContext(WidgetPreviewContext(family: .systemLarge))
                .previewDisplayName("Song lịch · Lớn")
            SongLichEntryView(entry: CalendarEntry(date: Date(), state: CalendarState(mode: .solar)))
                .previewContext(WidgetPreviewContext(family: .systemMedium))
                .previewDisplayName("Dương · Vừa")
            SongLichEntryView(entry: CalendarEntry(date: Date(), state: CalendarState(mode: .lunar)))
                .previewContext(WidgetPreviewContext(family: .systemSmall))
                .previewDisplayName("Âm · Nhỏ")
        }
    }
}
