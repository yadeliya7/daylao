import AppIntents
import SwiftUI
import WidgetKit

// MARK: - Interactive AppIntent (iOS 17+)

struct ToggleHabitIntent: AppIntent {
    static var title: LocalizedStringResource = "Toggle Habit"
    static var description = IntentDescription("Marks a Daylao habit as done or undone for today.")

    @Parameter(title: "Habit ID")
    var habitID: String

    init() {
        self.habitID = ""
    }

    init(habitID: String) {
        self.habitID = habitID
    }

    func perform() async throws -> some IntentResult {
        SharedWidgetStore.toggleHabitFromWidget(habitID: habitID)
        WidgetCenter.shared.reloadAllTimelines()
        return .result()
    }
}

// MARK: - Timeline Provider

struct DaylaoWidgetEntry: TimelineEntry {
    let date: Date
    let snapshot: DaylaoWidgetSnapshot
}

struct DaylaoTimelineProvider: TimelineProvider {
    func placeholder(in context: Context) -> DaylaoWidgetEntry {
        DaylaoWidgetEntry(date: Date(), snapshot: SharedWidgetStore.loadSnapshot())
    }

    func getSnapshot(in context: Context, completion: @escaping (DaylaoWidgetEntry) -> Void) {
        completion(DaylaoWidgetEntry(date: Date(), snapshot: SharedWidgetStore.loadSnapshot()))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<DaylaoWidgetEntry>) -> Void) {
        let now = Date()
        let entry = DaylaoWidgetEntry(date: now, snapshot: SharedWidgetStore.loadSnapshot())
        let nextMidnight = Calendar.current.nextDate(
            after: now,
            matching: DateComponents(hour: 0, minute: 1),
            matchingPolicy: .nextTime
        ) ?? now.addingTimeInterval(3600)
        completion(Timeline(entries: [entry], policy: .after(nextMidnight)))
    }
}

// MARK: - Widget Views

struct DaylaoWidgetView: View {
    @Environment(\.widgetFamily) private var family
    let entry: DaylaoWidgetEntry

    var body: some View {
        switch family {
        case .systemSmall:
            smallView
        case .systemMedium:
            mediumInteractiveView
        case .accessoryCircular:
            lockScreenCircularView
        default:
            mediumInteractiveView
        }
    }

    private var doneCount: Int {
        entry.snapshot.habits.filter(\.isDoneToday).count
    }

    private var totalCount: Int {
        max(1, entry.snapshot.habits.count)
    }

    private var progress: Double {
        Double(doneCount) / Double(totalCount)
    }

    private var smallView: some View {
        let accent = Color(widgetHex: "#D1603D")
        return VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("Daylao")
                    .font(.caption.bold())
                    .foregroundStyle(accent)
                Spacer()
                if let moodCode = entry.snapshot.todayMoodEmoji {
                    MoodCharacterView(moodCode: moodCode, size: 22)
                }
            }

            Spacer(minLength: 0)

            HStack(spacing: 12) {
                ZStack {
                    Circle()
                        .stroke(accent.opacity(0.18), lineWidth: 5)
                    Circle()
                        .trim(from: 0, to: progress)
                        .stroke(accent, style: StrokeStyle(lineWidth: 5, lineCap: .round))
                        .rotationEffect(.degrees(-90))
                    Text("\(doneCount)/\(entry.snapshot.habits.count)")
                        .font(.caption2.bold())
                }
                .frame(width: 48, height: 48)

                VStack(alignment: .leading, spacing: 4) {
                    Label("\(entry.snapshot.journalStreak)", systemImage: "flame.fill")
                        .font(.subheadline.bold())
                        .foregroundStyle(.orange)
                    Label("\(entry.snapshot.pendingTodosCount)", systemImage: "checklist")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.secondary)
                }
            }
        }
        .containerBackground(.fill.tertiary, for: .widget)
    }

    private var mediumInteractiveView: some View {
        let accent = Color(widgetHex: "#D1603D")
        let displayedHabits = Array(entry.snapshot.habits.prefix(4))

        return VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("Daylao")
                    .font(.caption.bold())
                    .foregroundStyle(accent)
                Spacer()
                HStack(spacing: 10) {
                    Label("\(entry.snapshot.journalStreak)", systemImage: "flame.fill")
                        .font(.caption.bold())
                        .foregroundStyle(.orange)
                    Text("\(doneCount)/\(entry.snapshot.habits.count)")
                        .font(.caption.bold())
                        .foregroundStyle(.secondary)
                }
            }

            LazyVGrid(columns: [GridItem(.flexible(), spacing: 8), GridItem(.flexible(), spacing: 8)], spacing: 8) {
                ForEach(displayedHabits) { habit in
                    let habitColor = Color(widgetHex: habit.colorHex)
                    Button(intent: ToggleHabitIntent(habitID: habit.id)) {
                        HStack(spacing: 8) {
                            Image(systemName: habit.isDoneToday ? "checkmark.circle.fill" : habit.sfSymbol)
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(habit.isDoneToday ? .white : habitColor)
                            Text(habit.name)
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(habit.isDoneToday ? .white : .primary)
                                .lineLimit(1)
                            Spacer(minLength: 0)
                        }
                        .padding(.horizontal, 10)
                        .padding(.vertical, 9)
                        .background(habit.isDoneToday ? habitColor : habitColor.opacity(0.14))
                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .containerBackground(.fill.tertiary, for: .widget)
    }

    private var lockScreenCircularView: some View {
        Gauge(value: progress) {
            Image(systemName: "flame.fill")
        } currentValueLabel: {
            Text("\(doneCount)")
                .font(.caption.bold())
        }
        .gaugeStyle(.accessoryCircular)
        .containerBackground(.clear, for: .widget)
    }
}

// MARK: - Widget Bundle Entry

@main
struct DaylaoHabitsWidget: Widget {
    let kind: String = "DaylaoHabitsWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: DaylaoTimelineProvider()) { entry in
            DaylaoWidgetView(entry: entry)
        }
        .configurationDisplayName("Daylao")
        .description("Günlük alışkanlıklarını ve serini ana ekrandan takip et.")
        .supportedFamilies([.systemSmall, .systemMedium, .accessoryCircular])
    }
}

private extension Color {
    init(widgetHex hex: String) {
        let cleaned = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var value: UInt64 = 0
        Scanner(string: cleaned).scanHexInt64(&value)
        let r = Double((value >> 16) & 0xFF) / 255.0
        let g = Double((value >> 8) & 0xFF) / 255.0
        let b = Double(value & 0xFF) / 255.0
        self.init(red: r, green: g, blue: b)
    }
}
