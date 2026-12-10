import SwiftData
import SwiftUI
import WidgetKit

struct HomeView: View {
    @Environment(AppState.self) private var state
    @Environment(\.modelContext) private var context
    @Environment(\.scenePhase) private var scenePhase

    @Query(sort: \DailyEntry.date, order: .reverse) private var entries: [DailyEntry]
    @Query(sort: \CustomHabit.sortOrder, order: .forward) private var habits: [CustomHabit]
    @Query(sort: \TodoItem.createdAt, order: .forward) private var allTodos: [TodoItem]

    let onProfileTap: () -> Void

    @State private var editorConfig: EditorSheetConfig?
    @State private var showAddHabit = false
    @State private var editingHabit: CustomHabit?
    @State private var newTodoText = ""
    @State private var levelUpMessage: String?
    @State private var hapticTrigger = 0

    private var today: Date { Calendar.current.startOfDay(for: Date()) }
    private var todayKey: String { DailyEntry.makeDateKey(today) }

    private var yesterdayKey: String {
        let y = Calendar.current.date(byAdding: .day, value: -1, to: today) ?? today
        return DailyEntry.makeDateKey(y)
    }

    private var todayEntry: DailyEntry? {
        entries.first(where: { $0.dateKey == todayKey })
    }

    private var todayTodos: [TodoItem] {
        allTodos.filter { $0.dateKey == todayKey }
    }

    private var yesterdayUnfinishedTodos: [TodoItem] {
        allTodos.filter { $0.dateKey == yesterdayKey && !$0.isCompleted }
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
                    // 1. Quick Stats Row (Streak + Habits Today)
                    let doneHabitsCount = habits.filter { $0.isCompleted(on: today) }.count
                    HStack(spacing: 12) {
                        statTile(
                            symbol: "flame.fill",
                            color: Color(red: 0.88, green: 0.45, blue: 0.30),
                            label: s.streakLabel,
                            value: "\(state.journalStreak(entries: entries)) \(s.daysUnit)"
                        )
                        statTile(
                            symbol: "checkmark.circle.fill",
                            color: Color(red: 0.19, green: 0.56, blue: 0.46),
                            label: s.dailyHabits,
                            value: "\(doneHabitsCount)/\(habits.count)"
                        )
                    }

                    // 2. Daily To-Do ("Bugünün Odağı")
                    todoSection(s: s, accent: accent)

                    // 3. Custom Habits with Rings + Add/Edit
                    habitsSection(s: s, accent: accent)

                    // 4. Quick Mood Selector Card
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
                                        MoodCharacterView(moodCode: mood.rawValue, size: 36)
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

                    // 5. Daily Reflection Prompt Card (New York Serif)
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

                    // 6. Today's Entry Card
                    if let todayEntry {
                        VStack(alignment: .leading, spacing: 10) {
                            Text(s.todayEntry).font(.headline)
                            EntryPreviewCard(entry: todayEntry, strings: s) {
                                editorConfig = EditorSheetConfig(date: todayEntry.date)
                            }
                        }
                    }

                    // 7. Earlier This Month
                    if !earlierThisMonth.isEmpty {
                        VStack(alignment: .leading, spacing: 10) {
                            Text(s.recentMemories).font(.headline)
                            ForEach(earlierThisMonth) { entry in
                                EntryPreviewCard(entry: entry, strings: s) {
                                    editorConfig = EditorSheetConfig(date: entry.date)
                                }
                            }
                        }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 16)
                .padding(.bottom, 104)
            }
            .background(DaylaoAmbientBackground(palette: state.palette))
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
            .sheet(item: $editorConfig, onDismiss: syncWidgetSnapshot) { cfg in
                DailyEditorView(
                    initialDate: cfg.date,
                    preselectedMood: cfg.mood,
                    initialPrompt: cfg.prompt
                )
            }
            .sheet(isPresented: $showAddHabit) {
                HabitEditorSheet(onChanged: syncWidgetSnapshot)
            }
            .sheet(item: $editingHabit) { habit in
                HabitEditorSheet(habitToEdit: habit, onChanged: syncWidgetSnapshot)
            }
            .alert(levelUpMessage ?? "", isPresented: Binding(
                get: { levelUpMessage != nil },
                set: { if !$0 { levelUpMessage = nil } }
            )) {
                Button("OK", role: .cancel) {}
            }
            .onAppear {
                CustomHabit.seedDefaultsIfNeeded(context: context, isTr: s.isTr)
                applyPendingWidgetToggles()
                syncWidgetSnapshot()
            }
            .onChange(of: scenePhase) { _, phase in
                if phase == .active {
                    applyPendingWidgetToggles()
                    syncWidgetSnapshot()
                }
            }
        }
    }

    // MARK: - To-Do Section

    private func todoSection(s: DaylaoStrings, accent: Color) -> some View {
        let completed = todayTodos.filter(\.isCompleted).count

        return VStack(alignment: .leading, spacing: 12) {
            HStack {
                Label(s.t("Bugünün Odağı", "Today's Focus"), systemImage: "checklist")
                    .font(.headline)
                Spacer()
                if !todayTodos.isEmpty {
                    Text("\(completed)/\(todayTodos.count)")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(accent)
                }
            }

            if !yesterdayUnfinishedTodos.isEmpty {
                Button {
                    carryOverYesterdayTodos()
                } label: {
                    HStack(spacing: 8) {
                        Image(systemName: "arrow.uturn.forward.circle.fill")
                        Text(s.t(
                            "Dünden kalan \(yesterdayUnfinishedTodos.count) görevi bugüne taşı",
                            "Move \(yesterdayUnfinishedTodos.count) unfinished task(s) from yesterday"
                        ))
                        .font(.caption.weight(.semibold))
                        Spacer()
                    }
                    .foregroundStyle(accent)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(accent.opacity(0.1))
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                }
                .buttonStyle(.plain)
            }

            // Inline Add Field
            HStack(spacing: 10) {
                TextField(s.t("Bugün neyi tamamlamak istiyorsun?", "Add a task for today..."), text: $newTodoText)
                    .font(.subheadline)
                    .submitLabel(.done)
                    .onSubmit { addTodo() }

                Button {
                    addTodo()
                } label: {
                    Image(systemName: "plus.circle.fill")
                        .font(.title3)
                        .foregroundStyle(newTodoText.trimmingCharacters(in: .whitespaces).isEmpty ? Color.secondary.opacity(0.4) : accent)
                }
                .disabled(newTodoText.trimmingCharacters(in: .whitespaces).isEmpty)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 9)
            .background(Color(.tertiarySystemGroupedBackground))
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))

            if !todayTodos.isEmpty {
                VStack(spacing: 8) {
                    ForEach(todayTodos) { item in
                        HStack(spacing: 10) {
                            Button {
                                withAnimation(.snappy) {
                                    item.isCompleted.toggle()
                                    try? context.save()
                                    hapticTrigger += 1
                                    syncWidgetSnapshot()
                                }
                            } label: {
                                Image(systemName: item.isCompleted ? "checkmark.circle.fill" : "circle")
                                    .font(.title3)
                                    .foregroundStyle(item.isCompleted ? accent : .secondary)
                            }
                            .buttonStyle(.plain)

                            Text(item.title)
                                .font(.subheadline)
                                .strikethrough(item.isCompleted, color: .secondary)
                                .foregroundStyle(item.isCompleted ? .secondary : .primary)
                                .frame(maxWidth: .infinity, alignment: .leading)

                            Button {
                                withAnimation {
                                    context.delete(item)
                                    try? context.save()
                                    syncWidgetSnapshot()
                                }
                            } label: {
                                Image(systemName: "xmark")
                                    .font(.caption2.weight(.bold))
                                    .foregroundStyle(.tertiary)
                                    .padding(6)
                            }
                            .buttonStyle(.plain)
                        }
                        .padding(.vertical, 2)
                    }
                }
            }
        }
        .daylaoCard()
    }

    // MARK: - Custom Habits Section

    private func habitsSection(s: DaylaoStrings, accent: Color) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(s.dailyHabits).font(.headline)
                Spacer()
                Button {
                    showAddHabit = true
                } label: {
                    Label(s.t("Ekle", "Add"), systemImage: "plus")
                        .font(.caption.weight(.bold))
                }
                .buttonStyle(.bordered)
                .controlSize(.mini)
                .tint(accent)
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach(habits) { habit in
                        let isDone = habit.isCompleted(on: today)
                        let streak = habit.currentStreak(referenceDate: today)
                        let progress = min(Double(streak) / Double(max(1, state.goalDuration)), 1.0)

                        Button {
                            toggleCustomHabit(habit)
                        } label: {
                            VStack(spacing: 8) {
                                ZStack {
                                    Circle()
                                        .stroke(
                                            isDone ? Color.white.opacity(0.28) : habit.color.opacity(0.18),
                                            lineWidth: 3.5
                                        )
                                    Circle()
                                        .trim(from: 0, to: progress)
                                        .stroke(
                                            isDone ? Color.white : habit.color,
                                            style: StrokeStyle(lineWidth: 3.5, lineCap: .round)
                                        )
                                        .rotationEffect(.degrees(-90))
                                    Image(systemName: habit.sfSymbol)
                                        .font(.system(size: 16, weight: .semibold))
                                        .foregroundStyle(isDone ? .white : habit.color)
                                }
                                .frame(width: 40, height: 40)

                                Text(habit.name)
                                    .font(.caption2.weight(.semibold))
                                    .foregroundStyle(isDone ? .white : .primary)
                                    .lineLimit(1)

                                Text("\(streak)/\(state.goalDuration)")
                                    .font(.caption2)
                                    .foregroundStyle(isDone ? .white.opacity(0.8) : .secondary)
                            }
                            .frame(width: 92)
                            .padding(.vertical, 12)
                            .padding(.horizontal, 6)
                            .background(isDone ? habit.color : Color(.secondarySystemGroupedBackground))
                            .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                        }
                        .buttonStyle(.plain)
                        .contextMenu {
                            Button {
                                editingHabit = habit
                            } label: {
                                Label(s.t("Düzenle", "Edit"), systemImage: "pencil")
                            }
                            Button(role: .destructive) {
                                context.delete(habit)
                                try? context.save()
                                syncWidgetSnapshot()
                            } label: {
                                Label(s.delete, systemImage: "trash")
                            }
                        }
                    }
                }
            }
        }
    }

    // MARK: - Actions & Widget Sync

    private func addTodo() {
        let trimmed = newTodoText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        withAnimation(.snappy) {
            context.insert(TodoItem(title: trimmed, date: today))
            try? context.save()
            newTodoText = ""
            hapticTrigger += 1
            syncWidgetSnapshot()
        }
    }

    private func carryOverYesterdayTodos() {
        withAnimation(.snappy) {
            for old in yesterdayUnfinishedTodos {
                old.dateKey = todayKey
            }
            try? context.save()
            hapticTrigger += 1
            syncWidgetSnapshot()
        }
    }

    private func toggleCustomHabit(_ habit: CustomHabit) {
        hapticTrigger += 1
        habit.toggle(on: today)
        try? context.save()
        syncWidgetSnapshot()

        if habit.isCompleted(on: today) {
            let streak = habit.currentStreak(referenceDate: today)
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

    private func applyPendingWidgetToggles() {
        let pending = SharedWidgetStore.consumePendingWidgetToggles()
        guard !pending.isEmpty else { return }
        for id in pending {
            if let habit = habits.first(where: { $0.id == id }) {
                habit.toggle(on: today)
            }
        }
        try? context.save()
    }

    private func syncWidgetSnapshot() {
        let habitSnapshots = habits.prefix(6).map { h in
            WidgetHabitSnapshot(
                id: h.id,
                name: h.name,
                sfSymbol: h.sfSymbol,
                colorHex: h.colorHex,
                isDoneToday: h.isCompleted(on: today),
                streak: h.currentStreak(referenceDate: today)
            )
        }
        let snapshot = DaylaoWidgetSnapshot(
            dateKey: todayKey,
            journalStreak: state.journalStreak(entries: entries),
            todayMoodEmoji: todayEntry?.mood.rawValue,
            pendingTodosCount: todayTodos.filter { !$0.isCompleted }.count,
            completedTodosCount: todayTodos.filter(\.isCompleted).count,
            habits: habitSnapshots,
            updatedAt: Date()
        )
        SharedWidgetStore.saveSnapshot(snapshot)
        WidgetCenter.shared.reloadAllTimelines()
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
        .daylaoCard(cornerRadius: 20, padding: 12)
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
                    HStack(spacing: 6) {
                        MoodCharacterView(moodCode: entry.mood.rawValue, size: 20)
                        Text(strings.moodName(entry.mood))
                            .font(.caption.weight(.bold))
                            .foregroundStyle(entry.mood.color)
                    }
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(entry.mood.color.opacity(0.15))
                    .clipShape(Capsule())
                    Spacer()
                    Text(shortDate(entry.date, locale: strings.locale))
                        .font(.caption.weight(.medium))
                        .foregroundStyle(.secondary)
                }

                if let note = entry.note, !note.isEmpty {
                    Text(note)
                        .font(.subheadline)
                        .foregroundStyle(.primary)
                        .lineLimit(3)
                        .multilineTextAlignment(.leading)
                }

                if let story = entry.effectiveStory, !story.isEmpty {
                    Text(story)
                        .font(.system(.footnote, design: .serif))
                        .foregroundStyle(.secondary)
                        .lineLimit(3)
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
