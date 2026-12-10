import SwiftData
import SwiftUI

struct HabitEditorSheet: View {
    @Environment(AppState.self) private var state
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss

    let habitToEdit: CustomHabit?
    let onChanged: () -> Void

    @State private var name: String = ""
    @State private var selectedSymbol: String = "figure.run"
    @State private var selectedColorHex: String = "#D1603D"
    @State private var showDeleteConfirm = false

    init(habitToEdit: CustomHabit? = nil, onChanged: @escaping () -> Void = {}) {
        self.habitToEdit = habitToEdit
        self.onChanged = onChanged
    }

    var body: some View {
        let s = state.strings
        let previewColor = Color(daylaoHex: selectedColorHex)

        NavigationStack {
            Form {
                // Live Preview
                Section {
                    HStack {
                        Spacer()
                        VStack(spacing: 8) {
                            ZStack {
                                Circle()
                                    .fill(previewColor.opacity(0.18))
                                    .frame(width: 58, height: 58)
                                Image(systemName: selectedSymbol)
                                    .font(.system(size: 24, weight: .semibold))
                                    .foregroundStyle(previewColor)
                            }
                            Text(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                                 ? s.t("Yeni Alışkanlık", "New Habit")
                                 : name)
                                .font(.headline)
                        }
                        .padding(.vertical, 8)
                        Spacer()
                    }
                }
                .listRowBackground(Color.clear)

                // Name
                Section(s.t("Alışkanlık Adı", "Habit Name")) {
                    TextField(s.t("ör. 20 dk kitap oku", "e.g. Read 20 mins"), text: $name)
                }

                // Colors
                Section(s.t("Renk", "Color")) {
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 8), spacing: 12) {
                        ForEach(HabitCatalog.colorHexes, id: \.self) { hex in
                            let c = Color(daylaoHex: hex)
                            let isSel = selectedColorHex == hex
                            Button {
                                selectedColorHex = hex
                            } label: {
                                Circle()
                                    .fill(c)
                                    .frame(width: 30, height: 30)
                                    .overlay {
                                        if isSel {
                                            Image(systemName: "checkmark")
                                                .font(.caption2.bold())
                                                .foregroundStyle(.white)
                                        }
                                    }
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.vertical, 4)
                }

                // SF Symbols
                Section(s.t("İkon", "Icon")) {
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 5), spacing: 12) {
                        ForEach(HabitCatalog.symbols, id: \.self) { sym in
                            let isSel = selectedSymbol == sym
                            Button {
                                selectedSymbol = sym
                            } label: {
                                Image(systemName: sym)
                                    .font(.system(size: 18, weight: .semibold))
                                    .foregroundStyle(isSel ? .white : .primary)
                                    .frame(width: 44, height: 44)
                                    .background(isSel ? previewColor : Color(.tertiarySystemGroupedBackground))
                                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.vertical, 4)
                }

                if habitToEdit != nil {
                    Section {
                        Button(role: .destructive) {
                            showDeleteConfirm = true
                        } label: {
                            HStack {
                                Spacer()
                                Text(s.t("Alışkanlığı Sil", "Delete Habit"))
                                Spacer()
                            }
                        }
                    }
                }
            }
            .navigationTitle(habitToEdit == nil
                             ? s.t("Yeni Alışkanlık", "New Habit")
                             : s.t("Alışkanlığı Düzenle", "Edit Habit"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(s.cancel) { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(s.save) {
                        saveHabit()
                    }
                    .fontWeight(.semibold)
                    .disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
            .confirmationDialog(
                s.t("Bu alışkanlığı silmek istiyor musun?", "Delete this habit?"),
                isPresented: $showDeleteConfirm,
                titleVisibility: .visible
            ) {
                Button(s.delete, role: .destructive) {
                    if let habitToEdit {
                        context.delete(habitToEdit)
                        try? context.save()
                        onChanged()
                    }
                    dismiss()
                }
                Button(s.cancel, role: .cancel) {}
            }
            .onAppear {
                if let h = habitToEdit {
                    name = h.name
                    selectedSymbol = h.sfSymbol
                    selectedColorHex = h.colorHex
                }
            }
        }
    }

    private func saveHabit() {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }

        if let existing = habitToEdit {
            existing.name = trimmed
            existing.sfSymbol = selectedSymbol
            existing.colorHex = selectedColorHex
        } else {
            let count = (try? context.fetchCount(FetchDescriptor<CustomHabit>())) ?? 0
            context.insert(CustomHabit(
                name: trimmed,
                sfSymbol: selectedSymbol,
                colorHex: selectedColorHex,
                sortOrder: count
            ))
        }
        try? context.save()
        onChanged()
        dismiss()
    }
}
