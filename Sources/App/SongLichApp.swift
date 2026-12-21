import AppKit
import Combine
import SwiftUI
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

@main
struct SongLichApp: App {
    @StateObject private var model = CalendarAppModel()

    var body: some Scene {
        WindowGroup("Song lịch") {
            CalendarAppView(model: model)
                .onOpenURL { _ in model.reload() }
        }
        .defaultSize(width: 820, height: 610)
        .commands {
            CommandGroup(after: .newItem) {
                Button("Về hôm nay") { model.perform(.today) }.keyboardShortcut("t", modifiers: [.command])
                Button("Đọc lại dữ liệu widget") { model.reload() }.keyboardShortcut("r", modifiers: [.command])
            }
        }
    }
}

private enum PreviewSize: String, CaseIterable, Identifiable {
    case small = "Nhỏ", medium = "Vừa", large = "Lớn"
    var id: String { rawValue }
    var family: WidgetFamily { switch self { case .small: return .systemSmall; case .medium: return .systemMedium; case .large: return .systemLarge } }
    var size: CGSize { switch self { case .small: return CGSize(width: 170, height: 170); case .medium: return CGSize(width: 360, height: 170); case .large: return CGSize(width: 360, height: 376) } }
}

struct CalendarAppView: View {
    @ObservedObject var model: CalendarAppModel
    @State private var previewSize = PreviewSize.large
    @State private var lunarYear = CivilDate(instant: Date()).year
    @State private var lunarMonthID = 0
    @State private var lunarDay = 1
    @State private var confirmsReset = false
    private let clock = Timer.publish(every: 60, on: .main, in: .common).autoconnect()

    private var selected: CivilDate { model.state.selectedDate(at: model.now) }
    private var months: [LunarMonth] { VietnameseCalendar.months(in: lunarYear) }
    private var chosenMonth: LunarMonth? { months.first { $0.id == lunarMonthID } ?? months.first }
    private var conversion: Result<CivilDate, Error> {
        Result {
            guard let month = chosenMonth else { throw CalendarError.invalidLunarDate }
            return try VietnameseCalendar.solar(from: LunarDate(year: lunarYear, month: month.month,
                                                                day: lunarDay, isLeapMonth: month.isLeapMonth))
        }
    }

    var body: some View {
        HStack(alignment: .top, spacing: 0) {
            preview
                .frame(width: 410)
            Divider()
            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    Text("Ngày đang xem").font(.title2.weight(.semibold))
                    solarPicker
                    lunarConverter
                    settings
                    instructions
                    if let issue = model.issue {
                        VStack(alignment: .leading, spacing: 8) {
                            Label("Cần thiết lập dữ liệu chung", systemImage: "exclamationmark.triangle")
                                .font(.headline)
                            Text(issue).font(.callout)
                            Button("Đặt lại dữ liệu") { confirmsReset = true }
                                .confirmationDialog("Đặt lại chế độ và ngày đang chọn?", isPresented: $confirmsReset) {
                                    Button("Đặt lại", role: .destructive) { model.reset() }
                                }
                        }
                        .foregroundStyle(.red)
                    }
                }
                .padding(24).frame(maxWidth: .infinity, alignment: .leading)
            }
            .frame(minWidth: 320)
        }
        .frame(minWidth: 760, minHeight: 560)
        .onAppear { syncLunarForm() }
        .onChange(of: selected) { syncLunarForm() }
        .onChange(of: lunarYear) {
            if !months.contains(where: { $0.id == lunarMonthID }) { lunarMonthID = months.first?.id ?? 0 }
            lunarDay = min(lunarDay, chosenMonth?.dayCount ?? 29)
        }
        .onChange(of: lunarMonthID) { lunarDay = min(lunarDay, chosenMonth?.dayCount ?? 29) }
        .onReceive(NotificationCenter.default.publisher(for: NSApplication.didBecomeActiveNotification)) { _ in model.reload() }
        .onReceive(clock) { _ in if NSApplication.shared.isActive { model.reload() } }
        .environment(\.locale, Locale(identifier: "vi_VN"))
        .environment(\.timeZone, .vietnam)
    }

    private var preview: some View {
        VStack(spacing: 18) {
            HStack(spacing: 8) {
                Image(systemName: "calendar").foregroundStyle(SongLichColors.accent(.solar))
                Text("Song lịch").font(.title2.weight(.semibold))
                Spacer()
            }
            Picker("Kích thước xem trước", selection: $previewSize) {
                ForEach(PreviewSize.allCases) { Text($0.rawValue).tag($0) }
            }
            .pickerStyle(.segmented).labelsHidden()
            ZStack {
                SongLichWidgetContent(state: model.state, referenceDate: model.now, family: previewSize.family,
                                     issue: model.issue, onAction: model.perform)
                    .frame(width: previewSize.size.width, height: previewSize.size.height)
                    .background(SongLichColors.background, in: RoundedRectangle(cornerRadius: 24))
                    .overlay(RoundedRectangle(cornerRadius: 24).strokeBorder(.primary.opacity(0.10), lineWidth: 1))
            }
            .frame(height: 376)
            Text("Bấm vào ngày để đối chiếu hai lịch.")
                .font(.callout).foregroundStyle(.secondary)
            Text("Chế độ và ngày đang chọn được dùng chung với các widget Song lịch trên máy.")
                .font(.caption).foregroundStyle(.secondary).multilineTextAlignment(.center)
            Spacer(minLength: 0)
        }
        .padding(24)
    }

    private var solarPicker: some View {
        VStack(alignment: .leading, spacing: 8) {
            DatePicker("Dương lịch", selection: Binding(
                get: { selected.date() },
                set: { model.perform(.selectDay(CivilDate(instant: $0).dayNumber)) }
            ), in: VietnameseCalendar.minimum.date()...VietnameseCalendar.maximum.date(), displayedComponents: .date)
            if let lunar = try? VietnameseCalendar.lunar(from: selected) {
                Text("\(lunar.numericLabel) âm · \(VietnameseCalendar.yearName(lunar.year))")
                    .font(.callout).foregroundStyle(.secondary)
            }
            if model.state.selectedDay != nil {
                Button("Theo dõi hôm nay") { model.perform(.today) }
                    .help("Tự động chuyển ngày lúc nửa đêm theo giờ Việt Nam.")
            }
        }
    }

    private var lunarConverter: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Đổi âm sang dương").font(.headline)
            Stepper("Năm \(String(lunarYear))", value: $lunarYear, in: 1899...2099)
            Picker("Tháng âm", selection: $lunarMonthID) {
                ForEach(months) { month in Text(month.label).tag(month.id) }
            }
            Stepper("Ngày \(lunarDay)", value: $lunarDay, in: 1...(chosenMonth?.dayCount ?? 29))
            switch conversion {
            case .success(let date):
                Text(date.weekdayName + ", " + date.numericLabel + " dương lịch")
                    .font(.callout).foregroundStyle(.secondary)
                Button("Xem ngày này") { model.perform(.selectDay(date.dayNumber)) }
            case .failure(let error):
                Text(error.localizedDescription).font(.caption).foregroundStyle(.red)
            }
        }
    }

    private var settings: some View {
        VStack(alignment: .leading, spacing: 9) {
            Text("Hiển thị").font(.headline)
            Toggle("Thêm ngày đối chiếu trong ô lịch tháng", isOn: Binding(
                get: { model.state.showsSecondaryDay }, set: { model.perform(.setSecondary($0)) }
            ))
            .toggleStyle(.switch).controlSize(.small)
            Text("Âm lịch Việt Nam · UTC+7\nKhoảng ngày: 1900–2099 dương lịch")
                .font(.caption).foregroundStyle(.secondary)
        }
    }

    private var instructions: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Thêm ra màn hình nền").font(.headline)
            Text("Bấm chuột phải trên màn hình nền → Sửa tiện ích / Edit Widgets → tìm Song lịch → chọn kích thước.")
                .font(.callout).foregroundStyle(.secondary)
        }
    }

    private func syncLunarForm() {
        let month = VietnameseCalendar.month(containing: selected.dayNumber)
        lunarYear = month.year
        lunarMonthID = month.id
        lunarDay = selected.dayNumber - month.startDay + 1
    }
}
