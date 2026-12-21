import Combine
import SwiftUI
import WidgetKit

struct CalendarPhoneView: View {
    @ObservedObject var model: CalendarAppModel
    @Environment(\.scenePhase) private var scenePhase
    @State private var showsConverter = false
    @State private var showsSettings = false
    private let clock = Timer.publish(every: 60, on: .main, in: .common).autoconnect()

    private var selected: CivilDate { model.state.selectedDate(at: model.now) }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    HStack {
                        Label(selected.weekdayName, systemImage: "calendar")
                        Spacer()
                        Text("Âm lịch Việt Nam · UTC+7")
                    }
                    .font(.caption).foregroundStyle(.secondary)

                    Picker("Chế độ lịch", selection: Binding(
                        get: { model.state.mode },
                        set: { model.perform(.setMode($0)) }
                    )) {
                        ForEach(CalendarDisplayMode.allCases) { Text($0.title).tag($0) }
                    }
                    .pickerStyle(.segmented)
                    .accessibilityIdentifier("mode-picker")

                    HStack(spacing: 12) {
                        if model.state.mode != .lunar { summary(.solar) }
                        if model.state.mode != .solar { summary(.lunar) }
                    }

                    HStack {
                        Text(model.state.selectedDay == nil ? "Đang theo dõi hôm nay" : "Đang xem ngày đã chọn")
                            .font(.caption).foregroundStyle(.secondary)
                        Spacer()
                        Button("Hôm nay") { model.perform(.today) }
                            .font(.subheadline.weight(.semibold))
                            .accessibilityIdentifier("today-button")
                    }

                    if let issue = model.issue {
                        VStack(alignment: .leading, spacing: 10) {
                            Label("Chưa đọc được dữ liệu lịch", systemImage: "exclamationmark.triangle")
                                .font(.headline)
                            Text(issue).font(.caption)
                            Button("Thử lại") { model.reload() }
                        }
                        .padding().frame(maxWidth: .infinity, alignment: .leading)
                        .background(.red.opacity(0.08), in: RoundedRectangle(cornerRadius: 18))
                    }

                    if model.state.mode != .lunar { monthCard(.solar) }
                    if model.state.mode != .solar { monthCard(.lunar) }

                    Text("Chạm vào một ngày để đối chiếu lịch âm và dương.")
                        .font(.footnote).foregroundStyle(.secondary)
                        .multilineTextAlignment(.center).padding(.bottom, 12)
                }
                .padding(.horizontal, 20).padding(.top, 12)
                .frame(maxWidth: 620)
                .frame(maxWidth: .infinity)
            }
            .background(SongLichColors.background)
            .navigationTitle("Song lịch")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button { showsSettings = true } label: {
                        Image(systemName: "slider.horizontal.3")
                    }
                    .accessibilityLabel("Hiển thị và widget")
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Đổi ngày", systemImage: "arrow.left.arrow.right") { showsConverter = true }
                        .accessibilityIdentifier("convert-date-button")
                }
            }
            .sheet(isPresented: $showsConverter) { PhoneDateConverter(model: model) }
            .sheet(isPresented: $showsSettings) { PhoneSettingsView(model: model) }
            .onChange(of: scenePhase) { _, phase in if phase == .active { model.reload() } }
            .onReceive(clock) { _ in if scenePhase == .active { model.reload() } }
        }
        .tint(SongLichColors.accent(.solar))
    }

    private func summary(_ kind: CalendarKind) -> some View {
        let month = VietnameseCalendar.month(containing: selected.dayNumber)
        let day = kind == .solar ? selected.day : selected.dayNumber - month.startDay + 1
        let title = kind == .solar ? "DƯƠNG LỊCH" : "ÂM LỊCH"
        let subtitle = kind == .solar ? "Tháng \(selected.month) · \(String(selected.year))"
            : month.label + " · " + VietnameseCalendar.yearName(month.year)
        let accent = SongLichColors.accent(kind)
        return VStack(alignment: .leading, spacing: 10) {
            Label(title, systemImage: kind == .solar ? "sun.max.fill" : "moon.fill")
                .font(.system(size: 10, weight: .semibold)).tracking(0.7)
            Text(String(day))
                .font(.system(size: 64, weight: .light, design: .rounded)).monospacedDigit()
                .lineLimit(1).minimumScaleFactor(0.6)
            Text(subtitle).font(.caption).lineLimit(2).frame(minHeight: 30, alignment: .topLeading)
        }
        .foregroundStyle(accent)
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(accent.opacity(0.08), in: RoundedRectangle(cornerRadius: 24))
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier(kind == .solar ? "solar-summary" : "lunar-summary")
    }

    private func monthCard(_ kind: CalendarKind) -> some View {
        CalendarMonthPanel(kind: kind, selected: selected, today: CivilDate(instant: model.now),
                           showsSecondary: model.state.showsSecondaryDay, cellHeight: 44,
                           isSplit: false, disabled: model.issue != nil,
                           onAction: model.perform, isApp: true)
            .padding(16)
            .background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 24))
            .overlay(RoundedRectangle(cornerRadius: 24).strokeBorder(.primary.opacity(0.06)))
    }
}

private struct PhoneSettingsView: View {
    @ObservedObject var model: CalendarAppModel
    @Environment(\.dismiss) private var dismiss
    @State private var previewSize = WidgetFamily.systemLarge

    var body: some View {
        NavigationStack {
            Form {
                Section("Hiển thị") {
                    Toggle("Thêm ngày đối chiếu trong ô lịch", isOn: Binding(
                        get: { model.state.showsSecondaryDay },
                        set: { model.perform(.setSecondary($0)) }
                    ))
                    LabeledContent("Lịch", value: "Âm lịch Việt Nam")
                    LabeledContent("Múi giờ tính lịch", value: "UTC+7")
                    LabeledContent("Khoảng ngày", value: "1900–2099")
                }
                Section("Xem trước widget") {
                    Picker("Kích thước", selection: $previewSize) {
                        Text("Nhỏ").tag(WidgetFamily.systemSmall)
                        Text("Vừa").tag(WidgetFamily.systemMedium)
                        Text("Lớn").tag(WidgetFamily.systemLarge)
                    }.pickerStyle(.segmented)
                    HStack {
                        Spacer(minLength: 0)
                        SongLichWidgetContent(state: model.state, referenceDate: model.now,
                                              family: previewSize, issue: model.issue, onAction: model.perform)
                            .frame(maxWidth: previewSize == .systemSmall ? 170 : 360)
                            .frame(height: previewSize == .systemLarge ? 376 : 170)
                            .background(SongLichColors.background, in: RoundedRectangle(cornerRadius: 24))
                        Spacer(minLength: 0)
                    }.padding(.vertical, 8)
                }
                Section("Thêm widget vào màn hình chính") {
                    Text("Nhấn giữ một vùng trống trên màn hình chính → Sửa → Thêm tiện ích → tìm Song lịch → chọn kích thước → Thêm tiện ích.")
                    Text("Có thể chuyển Dương, Âm và Song lịch ngay trên widget. App và các widget dùng chung lựa chọn trên iPhone này.")
                        .foregroundStyle(.secondary)
                }
            }
            .navigationTitle("Hiển thị và widget")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .confirmationAction) { Button("Xong") { dismiss() } } }
        }
    }
}
