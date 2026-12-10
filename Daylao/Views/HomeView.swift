import SwiftData
import SwiftUI

struct HomeView: View {
    @Environment(AppState.self) private var state
    @Environment(\.modelContext) private var context
    @Query(sort: \DailyEntry.date, order: .reverse) private var entries: [DailyEntry]

    let onProfileTap: () -> Void

    @State private var editorConfig: EditorSheetConfig?
    @State private var showSelectMoodAlert = false
    @State private var levelUpMessage: String?
    @State private var hapticTrigger = 0

    private var today: Date { Calendar.current.startOfDay(for: Date()) }

    private var todayEntry: DailyEntry? {
        let key = DailyEntry.makeDateKey(today)
        return entries.first(where: { $0.dateKey == key })
    }

    private var earlierThisMonth: [DailyEntry] {
        let cal = Calendar.current
        return entries.filter { entry in
            cal.isDate(entry.date, equalTo: today, toGranularity: .month) &&
            !cal.isDate(entry.date, inSameDayAs: today)
        }
    }

    var body: some View {
        let s = state.strings
        let accent = state.palette.accent
        let displayName = state.userName.isEmpty ? s.guestName : state.userName
        let prompt = s.prompt(for: today)

        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    // Quick Stats Row (Streak + Total Memories)
                    HStack(spacing: 12) {
                        statTile(
                            symbol: "flame.fill",
                            color: Color(red: 0.88, green: 0.45, blue: 0.30),
                            label: s.streakLabel,
                            value: "\(state.journalStreak(entries: entries)) \(s.daysUnit)"
                        )
                        statTile(
                            symbol: "book.closed.fill",
                            color: Color(red: 0.19, green: 0.56, blue: 0.46),
                            label: s.memoriesLabel,
                            value: "\(entries.count)"
                        )
                    }

                    // Quick Mood Selector Card
                    VStack(alignment: .leading, spacing: 14) {
                        HStack {
                            Text(s.howAreYou).font(.headline)
                            Spacer()
                            if todayEntry != nil {
                                Button(s.t("Düzenle", "Edit")) {
                                    editorConfig = EditorSheetConfig(date: today)
                                }
                                .font(.subheadline.weight(.semibold))
                                .tint(accent)
                            }
                        }

                        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 10), count: 4), spacing: 10) {
                            ForEach(DaylaoMood.allCases) { mood in
                                let isSelected = todayEntry?.mood == mood
                                Button {
                                    hapticTrigger += 1
                                    editorConfig = EditorSheetConfig(date: today, mood: mood)
                                } label: {
                                    VStack(spacing: 5) {
                                        Text(mood.emoji).font(.title2)
                                        Text(s.moodName(mood))
                                            .font(.caption2.weight(isSelected ? .bold : .medium))
                                            .lineLimit(1)
                                    }
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 10)
                                    .background(isSelected ? mood.color.opacity(0.2) : Color(.tertiarySystemGroupedBackground))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                                            .stroke(isSelected ? mood.color : Color.clear, lineWidth: 1.8)
                                    )
                                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                    .daylaoCard()

                    // Daily Reflection Prompt Card (New York Serif)
                    VStack(alignment: .leading, spacing: 12) {
                        Label(s.dailyPromptTitle, systemImage: "lightbulb.fill")
                            .font(.caption.weight(.bold))
                            .foregroundStyle(accent)

                        Text(prompt)
                            .font(.system(.title3, design: .serif))
                            .fixedSize(horizontal: false, vertical: true)

                        HStack {
                            Spacer()
                            Button {
                                editorConfig = EditorSheetConfig(date: today, prompt: prompt)
                            } label: {
                                Label(s.answerPrompt, systemImage: "square.and.pencil")
                                    .font(.subheadline.weight(.semibold))
                            }
                            .buttonStyle(.borderedProminent)
                            .tint(accent)
                            .controlSize(.small)
                        }
                    }
                    .padding(18)
                    .background(
                        LinearGradient(
                            colors: [accent.opacity(0.14), accent.opacity(0.05)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 22, style: .continuous)
                            .stroke(accent.opacity(0.22), lineWidth: 1)
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))

                    // Daily Habits & Auto-Leveling Streaks
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Text(s.dailyHabits).font(.headline)
                            Spacer()
                            Text("\(s.goalTarget): \(state.goalDuration) \(s.daysUnit)")
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(accent)
                        }

                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 10) {
                                ForEach(DaylaoActivity.habits) { habit in
                                    let isDone = todayEntry?.activityIDs.contains(habit.id) ?? false
                                    let streak = state.habitStreak(habitID: habit.id, entries: entries, referenceDate: today)
                                    let progress = min(Double(streak) / Double(max(1, state.goalDuration)), 1.0)

                                    Button {
                                        toggleHabit(habit.id)
                                    } label: {
                                        VStack(spacing: 8) {
                                            ZStack {
                                                Circle()
                                                    .stroke(
                                                        isDone ? Color.white.opacity(0.28) : accent.opacity(0.15),
                                                        lineWidth: 3.5
                                                    )
                                                Circle()
                                                    .trim(from: 0, to: progress)
                                                    .stroke(
                                                        isDone ? Color.white : accent,
                                                        style: StrokeStyle(lineWidth: 3.5, lineCap: .round)
                                                    )
                                                    .rotationEffect(.degrees(-90))
                                                Image(systemName: habit.sfSymbol)
                                                    .font(.system(size: 16, weight: .semibold))
                                                    .foregroundStyle(isDone ? .white : accent)
                                            }
                                            .frame(width: 40, height: 40)

                                            Text(s.activityName(habit.id))
                                                .font(.caption2.weight(.semibold))
                                                .foregroundStyle(isDone ? .white : .primary)
                                                .lineLimit(1)

                                            Text("\(streak)/\(state.goalDuration)")
                                                .font(.caption2)
                                                .foregroundStyle(isDone ? .white.opacity(0.78) : .secondary)
                                        }
                                        .frame(width: 90)
                                        .padding(.vertical, 12)
                                        .padding(.horizontal, 6)
                                        .background(isDone ? accent : Color(.secondarySystemGroupedBackground))
                                        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                        }
                    }

                    // Today's Entry Card
                    if let todayEntry {
                        VStack(alignment: .leading, spacing: 10) {
                            Text(s.todayEntry).font(.headline)
                            EntryPreviewCard(entry: todayEntry, strings: s) {
                                editorConfig = EditorSheetConfig(date: todayEntry.date)
                            }
                        }
                    }

                    // Earlier This Month
                    if !earlierThisMonth.isEmpty {
                        VStack(alignment: .leading, spacing: 10) {
                            Text(s.recentMemories).font(.headline)
                            ForEach(earlierThisMonth) { entry in
                                EntryPreviewCard(entry: entry, strings: s) {
                                    editorConfig = EditorSheetConfig(date: entry.date)
                                }
                            }
                        }
                    } else if todayEntry == nil {
                        VStack(spacing: 12) {
                            Image(systemName: "book.pages")
                                .font(.system(size: 36))
                                .foregroundStyle(accent.opacity(0.6))
                            Text(s.emptyHome)
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                                .multilineTextAlignment(.center)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 28)
                        .daylaoCard()
                    }
                }
                .padding(20)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("\(s.greeting()), \(displayName)")
            .navigationBarTitleDisplayMode(.large)
            .sensoryFeedback(.impact(weight: .light), trigger: hapticTrigger)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(action: onProfileTap) {
                        if let file = state.avatarFilename, let img = AppState.loadImage(filename: file) {
                            Image(uiImage: img)
                                .resizable()
                                .scaledToFill()
                                .frame(width: 34, height: 34)
                                .clipShape(Circle())
                        } else {
                            Circle()
                                .fill(accent.opacity(0.16))
                                .frame(width: 34, height: 34)
                                .overlay(
                                    Text(String(displayName.prefix(1)).uppercased())
                                        .font(.subheadline.bold())
                                        .foregroundStyle(accent)
                                )
                        }
                    }
                }
            }
            .sheet(item: $editorConfig) { cfg in
                DailyEditorView(
                    initialDate: cfg.date,
                    preselectedMood: cfg.mood,
                    initialPrompt: cfg.prompt
                )
            }
            .alert(s.selectMoodFirst, isPresented: $showSelectMoodAlert) {
                Button("OK", role: .cancel) {}
            }
            .alert(levelUpMessage ?? "", isPresented: Binding(
                get: { levelUpMessage != nil },
                set: { if !$0 { levelUpMessage = nil } }
            )) {
                Button("OK", role: .cancel) {}
            }
        }
    }

    private func statTile(symbol: String, color: Color, label: String, value: String) -> some View {
        HStack(spacing: 10) {
            Image(systemName: symbol)
                .font(.title3)
                .foregroundStyle(color)
                .frame(width: 38, height: 38)
                .background(color.opacity(0.14))
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            VStack(alignment: .leading, spacing: 2) {
                Text(label).font(.caption).foregroundStyle(.secondary)
                Text(value).font(.subheadline.bold())
            }
            Spacer()
        }
        .padding(12)
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
    }

    private func toggleHabit(_ habitID: String) {
        guard let entry = todayEntry else {
            showSelectMoodAlert = true
            return
        }
        hapticTrigger += 1
        if entry.activityIDs.contains(habitID) {
            entry.activityIDs.removeAll { $0 == habitID }
        } else {
            entry.activityIDs.append(habitID)
        }
        entry.savedStory = StoryService.shared.generate(
            mood: entry.mood,
            sleep: entry.sleepQuality.flatMap { SleepQuality(rawValue: $0) },
            weather: entry.weather.flatMap { DaylaoWeather(rawValue: $0) },
            activityIDs: entry.activityIDs,
            locale: state.languageCode
        )
        try? context.save()

        if entry.activityIDs.contains(habitID) {
            let streak = state.habitStreak(habitID: habitID, entries: entries, referenceDate: today)
            let goal = state.goalDuration
            if streak == goal {
                let next: Int? = (goal == 7) ? 14 : (goal == 14 ? 21 : (goal == 21 ? 30 : nil))
                if let next {
                    state.goalDuration = next
                    levelUpMessage = state.strings.t(
                        "Harika! \(goal) günlük hedef tamamlandı, yeni hedef: \(next) gün 🎉",
                        "Awesome! \(goal)-day goal reached! Next target: \(next) days 🎉"
                    )
                }
            }
        }
    }
}

struct EditorSheetConfig: Identifiable {
    let id = UUID()
    let date: Date
    var mood: DaylaoMood? = nil
    var prompt: String? = nil
}

struct EntryPreviewCard: View {
    let entry: DailyEntry
    let strings: DaylaoStrings
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Text("\(entry.mood.emoji) \(strings.moodName(entry.mood))")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(entry.mood.color)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background(entry.mood.color.opacity(0.15))
                        .clipShape(Capsule())
                    Spacer()
                    Text(shortDate(entry.date, locale: strings.locale))
                        .font(.caption.weight(.medium))
                        .foregroundStyle(.secondary)
                }

                if let story = entry.effectiveStory, !story.isEmpty {
                    Text(story)
                        .font(.system(.subheadline, design: .serif))
                        .foregroundStyle(.primary)
                        .lineLimit(4)
                        .multilineTextAlignment(.leading)
                }

                if let note = entry.note, !note.isEmpty {
                    Text(note)
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                        .multilineTextAlignment(.leading)
                }

                if !entry.mediaFilenames.isEmpty {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(entry.mediaFilenames, id: \.self) { file in
                                if let img = AppState.loadImage(filename: file) {
                                    Image(uiImage: img)
                                        .resizable()
                                        .scaledToFill()
                                        .frame(width: 62, height: 62)
                                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                                }
                            }
                        }
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .daylaoCard()
        }
        .buttonStyle(.plain)
    }

    private func shortDate(_ date: Date, locale: Locale) -> String {
        let f = DateFormatter()
        f.locale = locale
        f.dateFormat = "d MMM"
        return f.string(from: date)
    }
}
