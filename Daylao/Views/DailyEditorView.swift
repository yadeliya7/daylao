import PhotosUI
import SwiftData
import SwiftUI

struct DailyEditorView: View {
    @Environment(AppState.self) private var state
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Query private var allEntries: [DailyEntry]

    let initialDate: Date
    let preselectedMood: DaylaoMood?
    let initialPrompt: String?

    @State private var selectedDate: Date = Date()
    @State private var selectedMood: DaylaoMood = .peaceful
    @State private var selectedSleep: SleepQuality?
    @State private var selectedWeather: DaylaoWeather?
    @State private var selectedActivities: Set<String> = []
    @State private var storyText: String = ""
    @State private var noteText: String = ""
    @State private var mediaFilenames: [String] = []
    @State private var promptQuestion: String?

    @State private var pickerItems: [PhotosPickerItem] = []
    @State private var showDeleteConfirm = false
    @State private var hapticTick = 0

    init(
        initialDate: Date,
        preselectedMood: DaylaoMood? = nil,
        initialPrompt: String? = nil
    ) {
        self.initialDate = initialDate
        self.preselectedMood = preselectedMood
        self.initialPrompt = initialPrompt
    }

    private var existingEntry: DailyEntry? {
        let key = DailyEntry.makeDateKey(selectedDate)
        return allEntries.first(where: { $0.dateKey == key })
    }

    var body: some View {
        let s = state.strings
        let accent = state.palette.accent

        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    // 14-Day Horizontal Date Strip
                    dateStrip(accent: accent, strings: s)

                    // Mood Section
                    VStack(alignment: .leading, spacing: 12) {
                        Text(s.howAreYou).font(.headline)
                        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 10), count: 4), spacing: 10) {
                            ForEach(DaylaoMood.allCases) { mood in
                                let isSelected = selectedMood == mood
                                Button {
                                    selectedMood = mood
                                    hapticTick += 1
                                } label: {
                                    VStack(spacing: 5) {
                                        Text(mood.emoji).font(.title2)
                                        Text(s.moodName(mood))
                                            .font(.caption2.weight(isSelected ? .bold : .medium))
                                            .lineLimit(1)
                                    }
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 10)
                                    .background(isSelected ? mood.color.opacity(0.2) : Color(.secondarySystemGroupedBackground))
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

                    // Sleep Quality
                    VStack(alignment: .leading, spacing: 10) {
                        Text(s.sleepLabel).font(.headline)
                        HStack(spacing: 10) {
                            ForEach(SleepQuality.allCases) { sleep in
                                let isSelected = selectedSleep == sleep
                                Button {
                                    selectedSleep = isSelected ? nil : sleep
                                    hapticTick += 1
                                } label: {
                                    VStack(spacing: 6) {
                                        Image(systemName: sleep.sfSymbol)
                                            .font(.title3)
                                            .foregroundStyle(isSelected ? sleep.color : .secondary)
                                        Text(s.sleepName(sleep))
                                            .font(.caption.weight(isSelected ? .semibold : .regular))
                                    }
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 12)
                                    .background(isSelected ? sleep.color.opacity(0.16) : Color(.secondarySystemGroupedBackground))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                                            .stroke(isSelected ? sleep.color : Color.clear, lineWidth: 1.5)
                                    )
                                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }

                    // Weather
                    VStack(alignment: .leading, spacing: 10) {
                        Text(s.weatherLabel).font(.headline)
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                ForEach(DaylaoWeather.allCases) { weather in
                                    let isSelected = selectedWeather == weather
                                    Button {
                                        selectedWeather = isSelected ? nil : weather
                                        hapticTick += 1
                                    } label: {
                                        Label(s.weatherName(weather), systemImage: weather.sfSymbol)
                                            .font(.subheadline.weight(.medium))
                                            .padding(.horizontal, 14)
                                            .padding(.vertical, 9)
                                            .background(isSelected ? accent.opacity(0.18) : Color(.secondarySystemGroupedBackground))
                                            .foregroundStyle(isSelected ? accent : .primary)
                                            .clipShape(Capsule())
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                        }
                    }

                    // Activities
                    VStack(alignment: .leading, spacing: 10) {
                        Text(s.activitiesLabel).font(.headline)
                        LazyVGrid(columns: [GridItem(.adaptive(minimum: 104), spacing: 8)], spacing: 8) {
                            ForEach(DaylaoActivity.all) { act in
                                let isSelected = selectedActivities.contains(act.id)
                                Button {
                                    if isSelected {
                                        selectedActivities.remove(act.id)
                                    } else {
                                        selectedActivities.insert(act.id)
                                    }
                                    hapticTick += 1
                                } label: {
                                    HStack(spacing: 6) {
                                        Image(systemName: act.sfSymbol)
                                            .font(.caption)
                                        Text(s.activityName(act.id))
                                            .font(.caption.weight(.medium))
                                            .lineLimit(1)
                                    }
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 9)
                                    .padding(.horizontal, 8)
                                    .background(isSelected ? accent.opacity(0.18) : Color(.secondarySystemGroupedBackground))
                                    .foregroundStyle(isSelected ? accent : .primary)
                                    .clipShape(Capsule())
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }

                    // Magic Story Generator (New York Serif)
                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            Text(s.storyLabel).font(.headline)
                            Spacer()
                            Button {
                                storyText = StoryService.shared.generate(
                                    mood: selectedMood,
                                    sleep: selectedSleep,
                                    weather: selectedWeather,
                                    activityIDs: Array(selectedActivities),
                                    locale: state.languageCode
                                )
                                hapticTick += 1
                            } label: {
                                Label(storyText.isEmpty ? s.generateStory : s.refreshStory, systemImage: "sparkles")
                                    .font(.subheadline.weight(.semibold))
                            }
                            .tint(accent)
                        }

                        TextEditor(text: $storyText)
                            .font(.system(.body, design: .serif))
                            .frame(minHeight: 96)
                            .padding(10)
                            .scrollContentBackground(.hidden)
                            .background(Color(.secondarySystemGroupedBackground))
                            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                    }

                    // Personal Note
                    VStack(alignment: .leading, spacing: 10) {
                        Text(s.personalNote).font(.headline)
                        if let promptQuestion {
                            Text("✦ \(promptQuestion)")
                                .font(.system(.subheadline, design: .serif).italic())
                                .foregroundStyle(accent)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 8)
                                .background(accent.opacity(0.1))
                                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                        }

                        TextField(s.notePlaceholder, text: $noteText, axis: .vertical)
                            .lineLimit(4...8)
                            .padding(14)
                            .background(Color(.secondarySystemGroupedBackground))
                            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                    }

                    // Photos
                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            Text("\(s.photosLabel) (\(mediaFilenames.count)/5)").font(.headline)
                            Spacer()
                            PhotosPicker(
                                selection: $pickerItems,
                                maxSelectionCount: max(0, 5 - mediaFilenames.count),
                                matching: .images
                            ) {
                                Label(s.addPhoto, systemImage: "photo.badge.plus")
                                    .font(.subheadline.weight(.semibold))
                            }
                            .disabled(mediaFilenames.count >= 5)
                            .tint(accent)
                        }

                        if !mediaFilenames.isEmpty {
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 10) {
                                    ForEach(mediaFilenames, id: \.self) { filename in
                                        if let uiImg = AppState.loadImage(filename: filename) {
                                            ZStack(alignment: .topTrailing) {
                                                Image(uiImage: uiImg)
                                                    .resizable()
                                                    .scaledToFill()
                                                    .frame(width: 92, height: 92)
                                                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))

                                                Button {
                                                    mediaFilenames.removeAll { $0 == filename }
                                                } label: {
                                                    Image(systemName: "xmark.circle.fill")
                                                        .foregroundStyle(.white, .black.opacity(0.6))
                                                        .padding(4)
                                                }
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
                .padding(20)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle(formattedDateTitle(selectedDate, locale: s.locale))
            .navigationBarTitleDisplayMode(.inline)
            .sensoryFeedback(.selection, trigger: hapticTick)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(s.cancel) { dismiss() }
                }
                ToolbarItemGroup(placement: .confirmationAction) {
                    if existingEntry != nil {
                        Button(role: .destructive) {
                            showDeleteConfirm = true
                        } label: {
                            Image(systemName: "trash")
                                .foregroundStyle(.red)
                        }
                    }
                    Button(s.save) { saveEntry() }
                        .fontWeight(.semibold)
                        .tint(accent)
                }
            }
            .confirmationDialog(s.deleteConfirm, isPresented: $showDeleteConfirm, titleVisibility: .visible) {
                Button(s.delete, role: .destructive) {
                    if let existingEntry {
                        context.delete(existingEntry)
                        try? context.save()
                    }
                    dismiss()
                }
                Button(s.cancel, role: .cancel) {}
            }
            .onAppear {
                selectedDate = Calendar.current.startOfDay(for: initialDate)
                loadDate(selectedDate, applyOverrides: true)
            }
            .onChange(of: pickerItems) { _, items in
                Task {
                    for item in items {
                        guard mediaFilenames.count < 5 else { break }
                        if let data = try? await item.loadTransferable(type: Data.self),
                           let saved = AppState.saveImageData(data) {
                            await MainActor.run { mediaFilenames.append(saved) }
                        }
                    }
                    await MainActor.run { pickerItems = [] }
                }
            }
        }
    }

    private func dateStrip(accent: Color, strings s: DaylaoStrings) -> some View {
        let cal = Calendar.current
        let today = cal.startOfDay(for: Date())
        let dates = (0..<14).compactMap { cal.date(byAdding: .day, value: -$0, to: today) }.reversed()

        return ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(Array(dates), id: \.self) { day in
                    let isSel = cal.isDate(day, inSameDayAs: selectedDate)
                    let key = DailyEntry.makeDateKey(day)
                    let entry = allEntries.first(where: { $0.dateKey == key })

                    Button {
                        selectedDate = day
                        loadDate(day, applyOverrides: false)
                        hapticTick += 1
                    } label: {
                        VStack(spacing: 4) {
                            Text(shortWeekday(day, locale: s.locale))
                                .font(.caption2.weight(.semibold))
                                .foregroundStyle(isSel ? .white.opacity(0.8) : .secondary)
                            Text("\(cal.component(.day, from: day))")
                                .font(.headline)
                                .foregroundStyle(isSel ? .white : .primary)
                            Circle()
                                .fill(entry != nil ? (isSel ? .white : entry!.mood.color) : .clear)
                                .frame(width: 6, height: 6)
                        }
                        .frame(width: 52, height: 70)
                        .background(isSel ? accent : Color(.secondarySystemGroupedBackground))
                        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private func loadDate(_ date: Date, applyOverrides: Bool) {
        let key = DailyEntry.makeDateKey(date)
        if let entry = allEntries.first(where: { $0.dateKey == key }) {
            selectedMood = (applyOverrides ? preselectedMood : nil) ?? entry.mood
            selectedSleep = entry.sleepQuality.flatMap { SleepQuality(rawValue: $0) }
            selectedWeather = entry.weather.flatMap { DaylaoWeather(rawValue: $0) }
            selectedActivities = Set(entry.activityIDs)
            storyText = entry.effectiveStory ?? ""
            noteText = entry.note ?? ""
            mediaFilenames = entry.mediaFilenames
            promptQuestion = entry.promptQuestion ?? (applyOverrides ? initialPrompt : nil)
        } else {
            selectedMood = (applyOverrides ? preselectedMood : nil) ?? .peaceful
            selectedSleep = nil
            selectedWeather = nil
            selectedActivities = []
            storyText = ""
            noteText = ""
            mediaFilenames = []
            promptQuestion = applyOverrides ? initialPrompt : nil
        }
    }

    private func saveEntry() {
        let cleanNote = noteText.trimmingCharacters(in: .whitespacesAndNewlines)
        let cleanStory = storyText.trimmingCharacters(in: .whitespacesAndNewlines)
        let generated = cleanStory.isEmpty
            ? StoryService.shared.generate(
                mood: selectedMood,
                sleep: selectedSleep,
                weather: selectedWeather,
                activityIDs: Array(selectedActivities),
                locale: state.languageCode
            )
            : cleanStory

        if let existing = existingEntry {
            existing.moodCode = selectedMood.rawValue
            existing.sleepQuality = selectedSleep?.rawValue
            existing.weather = selectedWeather?.rawValue
            existing.activityIDs = Array(selectedActivities)
            existing.note = cleanNote.isEmpty ? nil : cleanNote
            existing.savedStory = generated
            existing.customStory = cleanStory.isEmpty ? nil : cleanStory
            existing.mediaFilenames = mediaFilenames
            existing.promptQuestion = promptQuestion
        } else {
            let entry = DailyEntry(
                date: selectedDate,
                moodCode: selectedMood.rawValue,
                note: cleanNote.isEmpty ? nil : cleanNote,
                customStory: cleanStory.isEmpty ? nil : cleanStory,
                savedStory: generated,
                sleepQuality: selectedSleep?.rawValue,
                weather: selectedWeather?.rawValue,
                activityIDs: Array(selectedActivities),
                mediaFilenames: mediaFilenames,
                promptQuestion: promptQuestion
            )
            context.insert(entry)
        }
        try? context.save()
        dismiss()
    }

    private func formattedDateTitle(_ date: Date, locale: Locale) -> String {
        let f = DateFormatter()
        f.locale = locale
        f.dateFormat = "d MMMM"
        return f.string(from: date)
    }

    private func shortWeekday(_ date: Date, locale: Locale) -> String {
        let f = DateFormatter()
        f.locale = locale
        f.dateFormat = "EE"
        return f.string(from: date).uppercased()
    }
}
