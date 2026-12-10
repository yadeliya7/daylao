import SwiftData
import SwiftUI

struct JournalView: View {
    @Environment(AppState.self) private var state
    @Query(sort: \DailyEntry.date, order: .reverse) private var entries: [DailyEntry]

    @State private var searchText = ""
    @State private var moodFilter: DaylaoMood?
    @State private var selectedEditorDate: EditorSheetConfig?

    private var filtered: [DailyEntry] {
        entries.filter { entry in
            if let moodFilter, entry.mood != moodFilter { return false }
            if !searchText.isEmpty {
                let q = searchText.lowercased()
                let inNote = (entry.note ?? "").lowercased().contains(q)
                let inStory = (entry.effectiveStory ?? "").lowercased().contains(q)
                if !inNote && !inStory { return false }
            }
            return true
        }
    }

    var body: some View {
        let s = state.strings
        let accent = state.palette.accent

        NavigationStack {
            VStack(spacing: 0) {
                // Mood Filter Chips
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        filterPill(title: s.allFilter, isSelected: moodFilter == nil, color: accent) {
                            moodFilter = nil
                        }
                        ForEach(DaylaoMood.allCases) { mood in
                            Button {
                                moodFilter = (moodFilter == mood) ? nil : mood
                            } label: {
                                HStack(spacing: 5) {
                                    MoodCharacterView(moodCode: mood.rawValue, size: 18)
                                    Text(s.moodName(mood))
                                        .font(.caption.weight(.semibold))
                                }
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .background(moodFilter == mood ? mood.color.opacity(0.2) : Color(.secondarySystemGroupedBackground))
                                .foregroundStyle(moodFilter == mood ? mood.color : .primary)
                                .clipShape(Capsule())
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.vertical, 10)
                }

                if filtered.isEmpty {
                    ContentUnavailableView(
                        entries.isEmpty ? s.tabJournal : s.t("Sonuç Yok", "No Results"),
                        systemImage: "book.pages",
                        description: Text(entries.isEmpty ? s.emptyHome : s.noMatches)
                    )
                } else {
                    ScrollView {
                        LazyVStack(spacing: 14) {
                            ForEach(Array(filtered.enumerated()), id: \.element.dateKey) { idx, entry in
                                HStack(alignment: .top, spacing: 12) {
                                    // Vertical Timeline Node
                                    VStack(spacing: 0) {
                                        Circle()
                                            .fill(entry.mood.color)
                                            .frame(width: 12, height: 12)
                                            .padding(.top, 20)
                                        if idx < filtered.count - 1 {
                                            Rectangle()
                                                .fill(Color.secondary.opacity(0.2))
                                                .frame(width: 2)
                                                .frame(maxHeight: .infinity)
                                        }
                                    }
                                    .frame(width: 16)

                                    EntryPreviewCard(entry: entry, strings: s) {
                                        selectedEditorDate = EditorSheetConfig(date: entry.date)
                                    }
                                }
                            }
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 10)
                        .padding(.bottom, 104)
                    }
                }
            }
            .background(DaylaoAmbientBackground(palette: state.palette))
            .navigationTitle(s.tabJournal)
            .searchable(text: $searchText, prompt: s.searchPlaceholder)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        selectedEditorDate = EditorSheetConfig(date: Date())
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.title3)
                            .foregroundStyle(accent)
                    }
                }
            }
            .sheet(item: $selectedEditorDate) { cfg in
                DailyEditorView(initialDate: cfg.date)
            }
        }
    }

    private func filterPill(title: String, isSelected: Bool, color: Color, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.caption.weight(.semibold))
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .background(isSelected ? color.opacity(0.2) : Color(.secondarySystemGroupedBackground))
                .foregroundStyle(isSelected ? color : .primary)
                .clipShape(Capsule())
        }
        .buttonStyle(.plain)
    }
}
