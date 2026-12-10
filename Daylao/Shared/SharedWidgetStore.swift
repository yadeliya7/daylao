import Foundation

struct WidgetHabitSnapshot: Codable, Identifiable, Hashable {
    let id: String
    let name: String
    let sfSymbol: String
    let colorHex: String
    var isDoneToday: Bool
    var streak: Int
}

struct DaylaoWidgetSnapshot: Codable {
    var dateKey: String
    var journalStreak: Int
    var todayMoodEmoji: String?
    var pendingTodosCount: Int
    var completedTodosCount: Int
    var habits: [WidgetHabitSnapshot]
    var updatedAt: Date
}

enum SharedWidgetStore {
    static let appGroupID = "group.com.lyciastudios.daylao"
    private static let snapshotKey = "daylao_widget_snapshot_v1"
    private static let toggledIDsKey = "daylao_widget_toggled_ids_v1"

    private static var defaults: UserDefaults {
        UserDefaults(suiteName: appGroupID) ?? UserDefaults.standard
    }

    static func saveSnapshot(_ snapshot: DaylaoWidgetSnapshot) {
        if let data = try? JSONEncoder().encode(snapshot) {
            defaults.set(data, forKey: snapshotKey)
        }
    }

    static func loadSnapshot() -> DaylaoWidgetSnapshot {
        if let data = defaults.data(forKey: snapshotKey),
           let decoded = try? JSONDecoder().decode(DaylaoWidgetSnapshot.self, from: data) {
            return decoded
        }
        return DaylaoWidgetSnapshot(
            dateKey: todayKey(),
            journalStreak: 0,
            todayMoodEmoji: nil,
            pendingTodosCount: 0,
            completedTodosCount: 0,
            habits: [
                WidgetHabitSnapshot(id: "sample-1", name: "Spor", sfSymbol: "figure.run", colorHex: "#D1603D", isDoneToday: false, streak: 3),
                WidgetHabitSnapshot(id: "sample-2", name: "Su İç", sfSymbol: "drop.fill", colorHex: "#2E7DD1", isDoneToday: true, streak: 5),
                WidgetHabitSnapshot(id: "sample-3", name: "Okuma", sfSymbol: "book.fill", colorHex: "#2E9E7B", isDoneToday: false, streak: 2),
                WidgetHabitSnapshot(id: "sample-4", name: "Yürüyüş", sfSymbol: "figure.walk", colorHex: "#E08E45", isDoneToday: true, streak: 4)
            ],
            updatedAt: Date()
        )
    }

    /// Called by the interactive widget AppIntent when the user taps a habit on the Home Screen
    static func toggleHabitFromWidget(habitID: String) {
        var snapshot = loadSnapshot()
        if let idx = snapshot.habits.firstIndex(where: { $0.id == habitID }) {
            snapshot.habits[idx].isDoneToday.toggle()
            if snapshot.habits[idx].isDoneToday {
                snapshot.habits[idx].streak += 1
            } else {
                snapshot.habits[idx].streak = max(0, snapshot.habits[idx].streak - 1)
            }
            snapshot.updatedAt = Date()
            saveSnapshot(snapshot)

            var pending = defaults.stringArray(forKey: toggledIDsKey) ?? []
            if let existing = pending.firstIndex(of: habitID) {
                pending.remove(at: existing)
            } else {
                pending.append(habitID)
            }
            defaults.set(pending, forKey: toggledIDsKey)
        }
    }

    /// Consumed by the main app when it returns to foreground so SwiftData stays in sync
    static func consumePendingWidgetToggles() -> [String] {
        let pending = defaults.stringArray(forKey: toggledIDsKey) ?? []
        if !pending.isEmpty {
            defaults.removeObject(forKey: toggledIDsKey)
        }
        return pending
    }

    static func todayKey() -> String {
        let comps = Calendar.current.dateComponents([.year, .month, .day], from: Date())
        return String(format: "%04d-%02d-%02d", comps.year ?? 2026, comps.month ?? 1, comps.day ?? 1)
    }
}
