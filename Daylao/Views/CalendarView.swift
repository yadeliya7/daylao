import SwiftData
import SwiftUI
import UIKit

private enum CalendarMode: Int, CaseIterable {
    case month = 0
    case year = 1
}

struct CalendarView: View {
    @Environment(AppState.self) private var state
    @Query private var entries: [DailyEntry]

    @State private var mode: CalendarMode = .month
    @State private var displayedMonth: Date = Date()
    @State private var selectedYear: Int = Calendar.current.component(.year, from: Date())
    @State private var editorConfig: EditorSheetConfig?
    @State private var renderedShareImage: UIImage?
    @State private var showShareSheet = false

    private var entryMap: [String: DailyEntry] {
        Dictionary(uniqueKeysWithValues: entries.map { ($0.dateKey, $0) })
    }

    var body: some View {
        let s = state.strings
        let accent = state.palette.accent

        NavigationStack {
            ScrollView {
                VStack(spacing: 18) {
                    Picker("", selection: $mode) {
                        Text(s.monthSegment).tag(CalendarMode.month)
                        Text(s.yearSegment).tag(CalendarMode.year)
                    }
                    .pickerStyle(.segmented)

                    shareableCard(s: s, accent: accent)
                }
                .padding(.horizontal, 20)
                .padding(.top, 16)
                .padding(.bottom, 104)
            }
            .background(DaylaoAmbientBackground(palette: state.palette))
            .navigationTitle(s.tabCalendar)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        renderAndShare(s: s, accent: accent)
                    } label: {
                        Image(systemName: "square.and.arrow.up")
                    }
                    .tint(accent)
                }
            }
            .sheet(item: $editorConfig) { cfg in
                DailyEditorView(initialDate: cfg.date)
            }
            .sheet(isPresented: $showShareSheet) {
                if let img = renderedShareImage {
                    ShareSheet(items: [img])
                }
            }
        }
    }

    @ViewBuilder
    private func shareableCard(s: DaylaoStrings, accent: Color) -> some View {
        VStack(spacing: 16) {
            if mode == .month {
                monthGrid(s: s, accent: accent)
            } else {
                yearInPixels(s: s)
            }

            // Legend
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 84), spacing: 6)], spacing: 6) {
                ForEach(DaylaoMood.allCases) { mood in
                    HStack(spacing: 5) {
                        Circle()
                            .fill(mood.color)
                            .frame(width: 9, height: 9)
                        Text(s.moodName(mood))
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }
                }
            }

            Text(s.createdWithDaylao)
                .font(.caption2)
                .foregroundStyle(.tertiary)
        }
        .daylaoCard()
    }

    private func monthGrid(s: DaylaoStrings, accent: Color) -> some View {
        let cal = Calendar.current
        let monthTitle = monthYearString(displayedMonth, locale: s.locale)
        let weekdaySymbols = s.isTr
            ? ["Pzt", "Sal", "Çar", "Per", "Cum", "Cmt", "Paz"]
            : ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"]

        let firstOfMonth = cal.date(from: cal.dateComponents([.year, .month], from: displayedMonth))!
        let daysInMonth = cal.range(of: .day, in: .month, for: firstOfMonth)!.count
        let firstWeekday = (cal.component(.weekday, from: firstOfMonth) + 5) % 7 // Monday = 0
        let totalCells = firstWeekday + daysInMonth

        return VStack(spacing: 14) {
            HStack {
                Button {
                    displayedMonth = cal.date(byAdding: .month, value: -1, to: displayedMonth) ?? displayedMonth
                } label: {
                    Image(systemName: "chevron.left").font(.headline)
                }
                Spacer()
                Text(monthTitle).font(.headline)
                Spacer()
                Button {
                    displayedMonth = cal.date(byAdding: .month, value: 1, to: displayedMonth) ?? displayedMonth
                } label: {
                    Image(systemName: "chevron.right").font(.headline)
                }
            }
            .tint(accent)

            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 7), spacing: 8) {
                ForEach(weekdaySymbols, id: \.self) { label in
                    Text(label)
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(.secondary)
                }

                ForEach(0..<totalCells, id: \.self) { idx in
                    if idx < firstWeekday {
                        Color.clear.frame(height: 36)
                    } else {
                        let dayNum = idx - firstWeekday + 1
                        let date = cal.date(byAdding: .day, value: dayNum - 1, to: firstOfMonth)!
                        let entry = entryMap[DailyEntry.makeDateKey(date)]
                        let isToday = cal.isDateInToday(date)

                        Button {
                            editorConfig = EditorSheetConfig(date: date)
                        } label: {
                            Text("\(dayNum)")
                                .font(.subheadline.weight(entry != nil || isToday ? .bold : .regular))
                                .foregroundStyle(entry != nil ? .white : .primary)
                                .frame(width: 36, height: 36)
                                .background(
                                    entry != nil
                                        ? entry!.mood.color
                                        : (isToday ? accent.opacity(0.16) : Color.clear)
                                )
                                .overlay(
                                    Circle().stroke(isToday ? accent : Color.clear, lineWidth: 1.8)
                                )
                                .clipShape(Circle())
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }

    private func yearInPixels(s: DaylaoStrings) -> some View {
        let cal = Calendar.current
        let months = s.isTr
            ? ["O", "Ş", "M", "N", "M", "H", "T", "A", "E", "E", "K", "A"]
            : ["J", "F", "M", "A", "M", "J", "J", "A", "S", "O", "N", "D"]

        return VStack(spacing: 10) {
            HStack {
                Button { selectedYear -= 1 } label: { Image(systemName: "chevron.left") }
                Spacer()
                Text("\(selectedYear)").font(.headline.bold())
                Spacer()
                Button { selectedYear += 1 } label: { Image(systemName: "chevron.right") }
            }

            HStack(spacing: 3) {
                Text("").frame(width: 18)
                ForEach(0..<12, id: \.self) { m in
                    Text(months[m])
                        .font(.system(size: 10, weight: .bold))
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity)
                }
            }

            VStack(spacing: 3) {
                ForEach(1...31, id: \.self) { day in
                    HStack(spacing: 3) {
                        Text("\(day)")
                            .font(.system(size: 8))
                            .foregroundStyle(.secondary)
                            .frame(width: 18, alignment: .trailing)

                        ForEach(1...12, id: \.self) { month in
                            let comps = DateComponents(year: selectedYear, month: month, day: day)
                            if let date = cal.date(from: comps), cal.component(.month, from: date) == month {
                                let entry = entryMap[DailyEntry.makeDateKey(date)]
                                Button {
                                    editorConfig = EditorSheetConfig(date: date)
                                } label: {
                                    RoundedRectangle(cornerRadius: 3, style: .continuous)
                                        .fill(entry?.mood.color ?? Color.secondary.opacity(0.14))
                                        .frame(height: 11)
                                }
                                .buttonStyle(.plain)
                            } else {
                                Color.clear.frame(height: 11)
                            }
                        }
                    }
                }
            }
        }
    }

    @MainActor
    private func renderAndShare(s: DaylaoStrings, accent: Color) {
        let renderer = ImageRenderer(
            content: shareableCard(s: s, accent: accent)
                .frame(width: 360)
                .padding(16)
                .background(Color(.systemGroupedBackground))
        )
        renderer.scale = 3.0
        if let img = renderer.uiImage {
            renderedShareImage = img
            showShareSheet = true
        }
    }

    private func monthYearString(_ date: Date, locale: Locale) -> String {
        let f = DateFormatter()
        f.locale = locale
        f.dateFormat = "LLLL yyyy"
        return f.string(from: date).capitalized
    }
}

struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]
    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }
    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}
