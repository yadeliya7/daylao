import Foundation
import SwiftData
import SwiftUI

@Model
final class CustomHabit {
    @Attribute(.unique) var id: String
    var name: String
    var sfSymbol: String
    var colorHex: String
    var completedDateKeys: [String]
    var createdAt: Date
    var sortOrder: Int

    init(
        id: String = UUID().uuidString,
        name: String,
        sfSymbol: String = "checkmark.circle.fill",
        colorHex: String = "#D1603D",
        completedDateKeys: [String] = [],
        createdAt: Date = Date(),
        sortOrder: Int = 0
    ) {
        self.id = id
        self.name = name
        self.sfSymbol = sfSymbol
        self.colorHex = colorHex
        self.completedDateKeys = completedDateKeys
        self.createdAt = createdAt
        self.sortOrder = sortOrder
    }

    var color: Color {
        Color(daylaoHex: colorHex)
    }

    func isCompleted(on date: Date = Date()) -> Bool {
        completedDateKeys.contains(DailyEntry.makeDateKey(date))
    }

    func toggle(on date: Date = Date()) {
        let key = DailyEntry.makeDateKey(date)
        if let idx = completedDateKeys.firstIndex(of: key) {
            completedDateKeys.remove(at: idx)
        } else {
            completedDateKeys.append(key)
        }
    }

    func currentStreak(referenceDate: Date = Date()) -> Int {
        let set = Set(completedDateKeys)
        let cal = Calendar.current
        var cursor = cal.startOfDay(for: referenceDate)

        if !set.contains(DailyEntry.makeDateKey(cursor)) {
            guard let yesterday = cal.date(byAdding: .day, value: -1, to: cursor),
                  set.contains(DailyEntry.makeDateKey(yesterday)) else {
                return 0
            }
            cursor = yesterday
        }

        var streak = 0
        while set.contains(DailyEntry.makeDateKey(cursor)) {
            streak += 1
            guard let prev = cal.date(byAdding: .day, value: -1, to: cursor) else { break }
            cursor = prev
        }
        return streak
    }

    static func seedDefaultsIfNeeded(context: ModelContext, isTr: Bool) {
        let descriptor = FetchDescriptor<CustomHabit>()
        let existingCount = (try? context.fetchCount(descriptor)) ?? 0
        guard existingCount == 0 else { return }

        let defaults: [(String, String, String)] = isTr ? [
            ("Spor", "figure.run", "#D1603D"),
            ("Su İç", "drop.fill", "#2E7DD1"),
            ("Okuma", "book.fill", "#2E9E7B"),
            ("Yürüyüş", "figure.walk", "#E08E45"),
            ("Meditasyon", "sparkles", "#7E57C2")
        ] : [
            ("Workout", "figure.run", "#D1603D"),
            ("Hydrate", "drop.fill", "#2E7DD1"),
            ("Reading", "book.fill", "#2E9E7B"),
            ("Walk", "figure.walk", "#E08E45"),
            ("Meditate", "sparkles", "#7E57C2")
        ]

        for (index, item) in defaults.enumerated() {
            context.insert(CustomHabit(
                name: item.0,
                sfSymbol: item.1,
                colorHex: item.2,
                sortOrder: index
            ))
        }
        try? context.save()
    }
}

@Model
final class TodoItem {
    @Attribute(.unique) var id: String
    var title: String
    var isCompleted: Bool
    var dateKey: String
    var createdAt: Date

    init(
        id: String = UUID().uuidString,
        title: String,
        isCompleted: Bool = false,
        date: Date = Date(),
        createdAt: Date = Date()
    ) {
        self.id = id
        self.title = title
        self.isCompleted = isCompleted
        self.dateKey = DailyEntry.makeDateKey(date)
        self.createdAt = createdAt
    }
}

// MARK: - Habit Icon & Color Catalog

enum HabitCatalog {
    static let symbols: [String] = [
        "figure.run", "drop.fill", "book.fill", "figure.walk",
        "sparkles", "bed.double.fill", "cup.and.saucer.fill", "heart.fill",
        "flame.fill", "leaf.fill", "brain.head.profile", "dumbbell.fill",
        "pencil.and.outline", "music.note", "sun.max.fill", "moon.stars.fill",
        "fork.knife", "bicycle", "graduationcap.fill", "checkmark.seal.fill"
    ]

    static let colorHexes: [String] = [
        "#D1603D", // Terracotta
        "#2E9E7B", // Sage
        "#2E7DD1", // Ocean
        "#7E57C2", // Lavender
        "#E06388", // Rose
        "#E08E45", // Amber
        "#4756B8", // Indigo
        "#6F4E37"  // Espresso
    ]
}

extension Color {
    init(daylaoHex hex: String) {
        let cleaned = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var value: UInt64 = 0
        Scanner(string: cleaned).scanHexInt64(&value)
        let r = Double((value >> 16) & 0xFF) / 255.0
        let g = Double((value >> 8) & 0xFF) / 255.0
        let b = Double(value & 0xFF) / 255.0
        self.init(red: r, green: g, blue: b)
    }
}
