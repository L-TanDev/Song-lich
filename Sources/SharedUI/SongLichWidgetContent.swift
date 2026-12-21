#if os(macOS)
import AppKit
#else
import UIKit
#endif
import SwiftUI
import WidgetKit

enum SongLichColors {
    #if os(macOS)
    static let background = Color(nsColor: NSColor(name: nil) { appearance in
        appearance.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua
            ? NSColor(calibratedRed: 0.145, green: 0.145, blue: 0.137, alpha: 1)
            : NSColor(calibratedRed: 0.980, green: 0.977, blue: 0.965, alpha: 1)
    })
    static func accent(_ kind: CalendarKind) -> Color {
        Color(nsColor: NSColor(name: nil) { appearance in
            let dark = appearance.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua
            if kind == .solar { return dark ? NSColor(calibratedRed: 1, green: 0.60, blue: 0.59, alpha: 1) : NSColor(calibratedRed: 0.70, green: 0.24, blue: 0.24, alpha: 1) }
            return dark ? NSColor(calibratedRed: 0.58, green: 0.80, blue: 0.85, alpha: 1) : NSColor(calibratedRed: 0.20, green: 0.42, blue: 0.48, alpha: 1)
        })
    }
    #else
    static let background = Color(uiColor: UIColor { traits in
        traits.userInterfaceStyle == .dark
            ? UIColor(red: 0.145, green: 0.145, blue: 0.137, alpha: 1)
            : UIColor(red: 0.980, green: 0.977, blue: 0.965, alpha: 1)
    })
    static func accent(_ kind: CalendarKind) -> Color {
        Color(uiColor: UIColor { traits in
            let dark = traits.userInterfaceStyle == .dark
            if kind == .solar {
                return dark ? UIColor(red: 1, green: 0.60, blue: 0.59, alpha: 1)
                    : UIColor(red: 0.70, green: 0.24, blue: 0.24, alpha: 1)
            }
            return dark ? UIColor(red: 0.58, green: 0.80, blue: 0.85, alpha: 1)
                : UIColor(red: 0.20, green: 0.42, blue: 0.48, alpha: 1)
        })
    }
    #endif
}

struct CalendarActionButton<Label: View>: View {
    let action: CalendarAction
    let onAction: ((CalendarAction) -> Void)?
    let label: Label

    init(_ action: CalendarAction, onAction: ((CalendarAction) -> Void)?, @ViewBuilder label: () -> Label) {
        self.action = action; self.onAction = onAction; self.label = label()
    }

    var body: some View {
        Group {
            if let onAction {
                Button { onAction(action) } label: { label }
            } else {
                Button(intent: CalendarWidgetIntent(action: action)) { label }
            }
        }
        .buttonStyle(.plain)
    }
}

struct SongLichWidgetContent: View {
    let state: CalendarState
    let referenceDate: Date
    let family: WidgetFamily
    var issue: String? = nil
    var onAction: ((CalendarAction) -> Void)? = nil

    private var selected: CivilDate { state.selectedDate(at: referenceDate) }
    private var isSmall: Bool { family == .systemSmall }
    private var isLarge: Bool { family == .systemLarge }

    var body: some View {
        GeometryReader { geometry in
            VStack(spacing: isSmall ? 6 : (isLarge ? 8 : 4)) {
                header
                modePicker
                if isLarge {
                    monthPanels(cellHeight: max(15, min(25, (geometry.size.height - 240) / 6)))
                        .frame(maxHeight: .infinity, alignment: .top)
                } else {
                    dayPanels
                        .frame(maxHeight: .infinity, alignment: .center)
                    if !isSmall { weekStrip }
                }
                footer
            }
            .padding(isSmall ? 10 : (isLarge ? 12 : 8))
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .invalidatableContent()
        .environment(\.locale, Locale(identifier: "vi_VN"))
    }

    private var header: some View {
        HStack(spacing: 5) {
            Image(systemName: "calendar").font(.system(size: isSmall ? 10 : 12))
            Text("Song lịch").font(.system(size: isSmall ? 10 : 12, weight: .semibold))
            Spacer(minLength: 2)
            CalendarActionButton(.today, onAction: onAction) {
                Group {
                    if isSmall { Image(systemName: "arrow.counterclockwise") }
                    else { Text("Hôm nay") }
                }
                .font(.system(size: 10, weight: .medium))
                .padding(.horizontal, 6).padding(.vertical, 3)
                .background(.primary.opacity(0.055), in: RoundedRectangle(cornerRadius: 5))
                .contentShape(Rectangle())
            }
            .accessibilityLabel("Về hôm nay và tự động theo ngày mới")
            .disabled(issue != nil)
        }
        .frame(height: 16)
    }

    private var modePicker: some View {
        HStack(spacing: 2) {
            ForEach(CalendarDisplayMode.allCases) { mode in
                CalendarActionButton(.setMode(mode), onAction: onAction) {
                    Text(mode.title)
                        .font(.system(size: isSmall ? 9 : 11, weight: .medium))
                        .lineLimit(1).minimumScaleFactor(0.8)
                        .frame(maxWidth: .infinity).frame(height: isLarge ? 22 : 19)
                        .background(state.mode == mode ? Color.primary.opacity(0.10) : .clear, in: RoundedRectangle(cornerRadius: 5))
                        .contentShape(Rectangle())
                }
                .accessibilityLabel("Xem \(mode.title)")
                .accessibilityAddTraits(state.mode == mode ? .isSelected : [])
                .disabled(issue != nil)
            }
        }
        .padding(2)
        .background(.primary.opacity(0.045), in: RoundedRectangle(cornerRadius: 7))
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Chế độ lịch")
    }

    private var dayPanels: some View {
        HStack(spacing: isSmall ? 8 : 18) {
            if state.mode != .lunar { daySummary(.solar) }
            if state.mode == .both { Divider() }
            if state.mode != .solar { daySummary(.lunar) }
        }
    }

    private func daySummary(_ kind: CalendarKind) -> some View {
        let lunar = VietnameseCalendar.month(containing: selected.dayNumber)
        let day = kind == .solar ? selected.day : selected.dayNumber - lunar.startDay + 1
        let month = kind == .solar ? "Tháng \(selected.month) · \(String(selected.year))" : lunar.label
        return VStack(alignment: .leading, spacing: 1) {
            Text(kind == .solar ? "DƯƠNG LỊCH" : "ÂM LỊCH")
                .font(.system(size: isSmall ? 8 : 9, weight: .semibold)).tracking(0.7)
            HStack(alignment: .firstTextBaseline, spacing: 7) {
                Text(String(day)).font(.system(size: isSmall ? 30 : 28, weight: .regular)).monospacedDigit()
                if !isSmall && state.mode != .both {
                    Text(month).font(.system(size: 11)).foregroundStyle(Color.secondary)
                }
            }
            if isSmall || state.mode == .both {
                Text(month).font(.system(size: isSmall ? 8 : 10)).foregroundStyle(Color.secondary)
                    .lineLimit(1).minimumScaleFactor(0.75)
            }
        }
        .foregroundStyle(SongLichColors.accent(kind))
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }

    private func monthPanels(cellHeight: CGFloat) -> some View {
        HStack(alignment: .top, spacing: 10) {
            if state.mode != .lunar { panel(.solar, cellHeight: cellHeight) }
            if state.mode == .both { Divider() }
            if state.mode != .solar { panel(.lunar, cellHeight: cellHeight) }
        }
    }

    private func panel(_ kind: CalendarKind, cellHeight: CGFloat) -> some View {
        CalendarMonthPanel(kind: kind, selected: selected, today: CivilDate(instant: referenceDate),
                           showsSecondary: state.showsSecondaryDay, cellHeight: cellHeight,
                           isSplit: state.mode == .both, disabled: issue != nil, onAction: onAction)
    }

    private var weekStrip: some View {
        let start = selected.dayNumber - selected.mondayBasedWeekday
        return HStack(spacing: 3) {
            ForEach(0..<7, id: \.self) { index in
                let date = CivilDate(dayNumber: start + index)
                let month = VietnameseCalendar.month(containing: date.dayNumber)
                let primary = state.mode == .lunar ? date.dayNumber - month.startDay + 1 : date.day
                CalendarActionButton(.selectDay(date.dayNumber), onAction: onAction) {
                    HStack(spacing: 3) {
                        Text(["T2", "T3", "T4", "T5", "T6", "T7", "CN"][index]).foregroundStyle(.secondary)
                        Text(String(primary)).fontWeight(date == selected ? .semibold : .regular)
                    }
                    .font(.system(size: 9)).monospacedDigit()
                    .frame(maxWidth: .infinity).frame(height: 20)
                    .background(date == selected ? Color.primary.opacity(0.09) : .clear, in: RoundedRectangle(cornerRadius: 4))
                    .contentShape(Rectangle())
                }
                .disabled(issue != nil || !VietnameseCalendar.supportedDays.contains(date.dayNumber))
                .accessibilityLabel(date.weekdayName + ", " + date.numericLabel + " dương lịch")
            }
        }
    }

    private var footer: some View {
        Group {
            if issue != nil {
                Link(destination: SongLichConstants.appURL) {
                    Label("Mở app để thiết lập", systemImage: "exclamationmark.triangle")
                }
                .font(.system(size: 9)).foregroundStyle(.secondary)
            } else if isSmall {
                Text(selected.weekdayName).font(.system(size: 9)).foregroundStyle(.secondary)
            } else {
                let month = VietnameseCalendar.month(containing: selected.dayNumber)
                HStack(spacing: 4) {
                    Text("\(selected.day)/\(selected.month) dương ↔ \(selected.dayNumber - month.startDay + 1)/\(month.month) âm" + (month.isLeapMonth ? " nhuận" : ""))
                        .monospacedDigit().lineLimit(1).minimumScaleFactor(0.75)
                    Spacer(minLength: 0)
                    Text("VN · UTC+7").foregroundStyle(.secondary)
                }
                .font(.system(size: 9))
            }
        }
        .frame(height: isLarge ? 16 : 12)
    }
}

struct CalendarMonthPanel: View {
    let kind: CalendarKind
    let selected: CivilDate
    let today: CivilDate
    let showsSecondary: Bool
    let cellHeight: CGFloat
    let isSplit: Bool
    let disabled: Bool
    let onAction: ((CalendarAction) -> Void)?
    var isApp = false

    private var lunarMonth: LunarMonth { VietnameseCalendar.month(containing: selected.dayNumber) }
    private var firstDay: Int {
        kind == .solar ? CivilDate(year: selected.year, month: selected.month, day: 1).dayNumber : lunarMonth.startDay
    }
    private var length: Int {
        kind == .solar ? CivilDate.daysInMonth(year: selected.year, month: selected.month) : lunarMonth.dayCount
    }
    private var number: Int { kind == .solar ? selected.day : selected.dayNumber - lunarMonth.startDay + 1 }
    private var title: String {
        kind == .solar ? "Tháng \(selected.month) · \(String(selected.year))" : lunarMonth.label + " · " + VietnameseCalendar.yearName(lunarMonth.year)
    }
    private var accent: Color { SongLichColors.accent(kind) }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(kind == .solar ? "DƯƠNG LỊCH" : "ÂM LỊCH")
                .font(.system(size: isApp ? 11 : 9, weight: .semibold)).tracking(0.8).foregroundStyle(accent)
                .frame(height: isApp ? 18 : 10, alignment: .leading)
            if !isApp {
                Text(String(number)).font(.system(size: 44, weight: .regular)).monospacedDigit().foregroundStyle(accent)
                    .frame(height: 47, alignment: .leading)
                Text(selected.weekdayName).font(.system(size: 10)).foregroundStyle(.secondary).frame(height: 12)
                Spacer().frame(height: 10)
            }
            HStack(spacing: 1) {
                monthArrow(-1)
                Text(title).font(.system(size: isApp ? 16 : (isSplit ? 9 : 11), weight: .semibold))
                    .lineLimit(2).minimumScaleFactor(0.85).multilineTextAlignment(.center).frame(maxWidth: .infinity)
                monthArrow(1)
            }
            .frame(height: isApp ? 44 : 24)
            Spacer().frame(height: 4)
            HStack(spacing: 1) {
                ForEach(["T2", "T3", "T4", "T5", "T6", "T7", "CN"], id: \.self) { value in
                    Text(value).font(.system(size: isApp ? 11 : 8)).foregroundStyle(.secondary).frame(maxWidth: .infinity)
                }
            }
            .frame(height: isApp ? 24 : 12)
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 1), count: 7), spacing: 2) {
                ForEach(0..<42, id: \.self) { position in
                    let day = position - (firstDay % 7) + 1
                    if day > 0 && day <= length { dayCell(day) }
                    else { Color.clear.frame(height: cellHeight).accessibilityHidden(true) }
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .contain)
        .accessibilityLabel(kind == .solar ? "Tháng dương lịch" : "Tháng âm lịch")
    }

    private func monthArrow(_ offset: Int) -> some View {
        let destination = kind == .solar
            ? VietnameseCalendar.clamped(selected.movingSolarMonth(offset))
            : VietnameseCalendar.movingLunarMonth(from: selected, by: offset)
        return CalendarActionButton(.shiftMonth(kind, offset), onAction: onAction) {
            Image(systemName: offset < 0 ? "chevron.left" : "chevron.right")
                .font(.system(size: isApp ? 14 : 9, weight: .medium)).foregroundStyle(.secondary)
                .frame(width: isApp ? 44 : 18, height: isApp ? 44 : 24).contentShape(Rectangle())
        }
        .disabled(disabled || destination == selected)
        .accessibilityLabel((offset < 0 ? "Tháng trước, " : "Tháng sau, ") + (kind == .solar ? "dương lịch" : "âm lịch"))
    }

    private func dayCell(_ day: Int) -> some View {
        let dayNumber = firstDay + day - 1
        let date = CivilDate(dayNumber: dayNumber)
        let lunar = VietnameseCalendar.month(containing: dayNumber)
        let lunarDay = dayNumber - lunar.startDay + 1
        let secondary = kind == .solar ? lunarDay : date.day
        let isSelected = dayNumber == selected.dayNumber
        return CalendarActionButton(.selectDay(dayNumber), onAction: onAction) {
            VStack(spacing: 0) {
                Text(String(day)).font(.system(size: isApp ? 16 : (isSplit ? 10 : 12), weight: isSelected ? .semibold : .regular))
                if showsSecondary { Text(String(secondary)).font(.system(size: isApp ? 10 : 7)).foregroundStyle(.secondary) }
            }
            .monospacedDigit()
            .frame(maxWidth: .infinity).frame(height: cellHeight)
            .foregroundStyle(isSelected ? accent : .primary)
            .background(isSelected ? accent.opacity(0.13) : .clear, in: RoundedRectangle(cornerRadius: 5))
            .overlay(RoundedRectangle(cornerRadius: 5).strokeBorder(isSelected ? accent : .clear, lineWidth: 1))
            .overlay(alignment: .bottom) {
                if dayNumber == today.dayNumber { Circle().fill(accent).frame(width: 2, height: 2).padding(.bottom, 1) }
            }
            .contentShape(Rectangle())
        }
        .disabled(disabled || !VietnameseCalendar.supportedDays.contains(dayNumber))
        .accessibilityLabel(date.weekdayName + ", " + date.numericLabel + " dương lịch; \(lunarDay)/\(lunar.month)/\(lunar.year) âm lịch" + (lunar.isLeapMonth ? ", tháng nhuận" : ""))
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
