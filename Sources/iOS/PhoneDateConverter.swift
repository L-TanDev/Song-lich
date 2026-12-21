import SwiftUI

struct PhoneDateConverter: View {
    @ObservedObject var model: CalendarAppModel
    @Environment(\.dismiss) private var dismiss
    @State private var usesLunarInput = false
    @State private var solarDate = Date()
    @State private var lunarYear = 2026
    @State private var lunarMonthID = 0
    @State private var lunarDay = 1

    private var months: [LunarMonth] { VietnameseCalendar.months(in: lunarYear) }
    private var month: LunarMonth? { months.first { $0.id == lunarMonthID } ?? months.first }
    private var converted: Result<CivilDate, Error> {
        Result {
            if !usesLunarInput { return CivilDate(instant: solarDate) }
            guard let month else { throw CalendarError.invalidLunarDate }
            return try VietnameseCalendar.solar(from: LunarDate(year: lunarYear, month: month.month,
                                                                day: lunarDay, isLeapMonth: month.isLeapMonth))
        }
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Picker("Nhập ngày", selection: $usesLunarInput) {
                        Text("Dương → Âm").tag(false)
                        Text("Âm → Dương").tag(true)
                    }.pickerStyle(.segmented)
                }
                if usesLunarInput {
                    Section("Ngày âm lịch") {
                        Stepper("Năm \(String(lunarYear))", value: $lunarYear, in: 1899...2099)
                        Picker("Tháng âm", selection: $lunarMonthID) {
                            ForEach(months) { Text($0.label).tag($0.id) }
                        }
                        Stepper("Ngày \(lunarDay)", value: $lunarDay, in: 1...(month?.dayCount ?? 29))
                    }
                } else {
                    Section("Ngày dương lịch") {
                        DatePicker("Dương lịch", selection: $solarDate,
                                   in: VietnameseCalendar.minimum.date()...VietnameseCalendar.maximum.date(),
                                   displayedComponents: .date)
                            .datePickerStyle(.graphical).labelsHidden()
                    }
                }
                Section("Kết quả đối chiếu") {
                    switch converted {
                    case .success(let date):
                        LabeledContent("Dương lịch", value: date.numericLabel)
                        if let lunar = try? VietnameseCalendar.lunar(from: date) {
                            LabeledContent("Âm lịch", value: lunar.numericLabel)
                            LabeledContent("Năm âm", value: VietnameseCalendar.yearName(lunar.year))
                        }
                        Button("Xem ngày này") {
                            model.perform(.selectDay(date.dayNumber))
                            if model.issue == nil { dismiss() }
                        }
                        .fontWeight(.semibold)
                        .accessibilityIdentifier("use-converted-date")
                    case .failure(let error):
                        Text(error.localizedDescription).foregroundStyle(.red)
                    }
                    if let issue = model.issue { Text(issue).foregroundStyle(.red) }
                }
            }
            .navigationTitle("Đổi ngày âm dương")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .cancellationAction) { Button("Đóng") { dismiss() } } }
            .onAppear {
                solarDate = model.state.selectedDate(at: model.now).date()
                syncLunar(from: CivilDate(instant: solarDate))
            }
            .onChange(of: usesLunarInput) { _, usesLunar in
                if usesLunar { syncLunar(from: CivilDate(instant: solarDate)) }
                else if case .success(let date) = lunarConversion() { solarDate = date.date() }
            }
            .onChange(of: lunarYear) { _, _ in
                if !months.contains(where: { $0.id == lunarMonthID }) { lunarMonthID = months.first?.id ?? 0 }
                lunarDay = min(lunarDay, month?.dayCount ?? 29)
            }
            .onChange(of: lunarMonthID) { _, _ in lunarDay = min(lunarDay, month?.dayCount ?? 29) }
        }
    }

    private func lunarConversion() -> Result<CivilDate, Error> {
        Result {
            guard let month else { throw CalendarError.invalidLunarDate }
            return try VietnameseCalendar.solar(from: LunarDate(year: lunarYear, month: month.month,
                                                                day: lunarDay, isLeapMonth: month.isLeapMonth))
        }
    }

    private func syncLunar(from date: CivilDate) {
        let value = VietnameseCalendar.month(containing: date.dayNumber)
        lunarYear = value.year
        lunarMonthID = value.id
        lunarDay = date.dayNumber - value.startDay + 1
    }
}
