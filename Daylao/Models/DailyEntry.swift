import Foundation
import SwiftData
import SwiftUI

@Model
final class DailyEntry {
    @Attribute(.unique) var dateKey: String
    var date: Date
    var moodCode: String
    var note: String?
    var customStory: String?
    var savedStory: String?
    var sleepQuality: String? // "good", "medium", "bad"
    var weather: String?      // "sunny", "cloudy", "rainy", "snowy", "windy", "foggy", "hail"
    var activityIDs: [String]
    var mediaFilenames: [String]
    var promptQuestion: String?

    init(
        date: Date,
        moodCode: String = "peaceful",
        note: String? = nil,
        customStory: String? = nil,
        savedStory: String? = nil,
        sleepQuality: String? = nil,
        weather: String? = nil,
        activityIDs: [String] = [],
        mediaFilenames: [String] = [],
        promptQuestion: String? = nil
    ) {
        let normalized = Calendar.current.startOfDay(for: date)
        self.date = normalized
        self.dateKey = DailyEntry.makeDateKey(normalized)
        self.moodCode = moodCode
        self.note = note
        self.customStory = customStory
        self.savedStory = savedStory
        self.sleepQuality = sleepQuality
        self.weather = weather
        self.activityIDs = activityIDs
        self.mediaFilenames = mediaFilenames
        self.promptQuestion = promptQuestion
    }

    var effectiveStory: String? {
        if let custom = customStory, !custom.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            return custom
        }
        return savedStory
    }

    var mood: DaylaoMood {
        DaylaoMood.from(code: moodCode)
    }

    static func makeDateKey(_ date: Date) -> String {
        let comps = Calendar.current.dateComponents([.year, .month, .day], from: date)
        let y = comps.year ?? 2026
        let m = comps.month ?? 1
        let d = comps.day ?? 1
        return String(format: "%04d-%02d-%02d", y, m, d)
    }
}

// MARK: - Moods

enum DaylaoMood: String, CaseIterable, Identifiable, Codable {
    case happy
    case calm
    case excited
    case inLove
    case surprised
    case tired
    case sad
    case angry

    var id: String { rawValue }

    static func from(code: String) -> DaylaoMood {
        switch code {
        case "peaceful": return .calm
        case "hopeful": return .excited
        case "romantic": return .inLove
        case "nostalgic": return .surprised
        default: return DaylaoMood(rawValue: code) ?? .calm
        }
    }

    var emoji: String {
        switch self {
        case .happy: return "☁️"
        case .calm: return "🌿"
        case .excited: return "⭐️"
        case .inLove: return "💗"
        case .surprised: return "🍑"
        case .tired: return "🌙"
        case .sad: return "💧"
        case .angry: return "🔥"
        }
    }

    var sfSymbol: String {
        switch self {
        case .happy: return "cloud.sun.fill"
        case .calm: return "leaf.fill"
        case .excited: return "star.fill"
        case .inLove: return "heart.fill"
        case .surprised: return "sparkles"
        case .tired: return "moon.zzz.fill"
        case .sad: return "drop.fill"
        case .angry: return "flame.fill"
        }
    }

    var color: Color {
        switch self {
        case .happy: return Color(red: 0.94, green: 0.72, blue: 0.34)
        case .calm: return Color(red: 0.42, green: 0.76, blue: 0.62)
        case .excited: return Color(red: 0.96, green: 0.68, blue: 0.22)
        case .inLove: return Color(red: 0.93, green: 0.47, blue: 0.62)
        case .surprised: return Color(red: 0.94, green: 0.64, blue: 0.50)
        case .tired: return Color(red: 0.64, green: 0.56, blue: 0.84)
        case .sad: return Color(red: 0.46, green: 0.69, blue: 0.92)
        case .angry: return Color(red: 0.88, green: 0.38, blue: 0.33)
        }
    }

    var score: Double {
        switch self {
        case .happy: return 5.0
        case .excited: return 4.8
        case .inLove: return 4.7
        case .calm: return 4.4
        case .surprised: return 3.6
        case .tired: return 2.6
        case .sad: return 2.0
        case .angry: return 1.5
        }
    }
}

// MARK: - Sleep & Weather

enum SleepQuality: String, CaseIterable, Identifiable {
    case good
    case medium
    case bad

    var id: String { rawValue }

    var sfSymbol: String {
        switch self {
        case .good: return "moon.stars.fill"
        case .medium: return "moon.fill"
        case .bad: return "bed.double.fill"
        }
    }

    var color: Color {
        switch self {
        case .good: return Color(red: 0.18, green: 0.62, blue: 0.48)
        case .medium: return Color(red: 0.96, green: 0.65, blue: 0.14)
        case .bad: return Color(red: 0.85, green: 0.31, blue: 0.31)
        }
    }
}

enum DaylaoWeather: String, CaseIterable, Identifiable {
    case sunny, cloudy, rainy, snowy, windy, foggy, hail

    var id: String { rawValue }

    var sfSymbol: String {
        switch self {
        case .sunny: return "sun.max.fill"
        case .cloudy: return "cloud.fill"
        case .rainy: return "cloud.rain.fill"
        case .snowy: return "snowflake"
        case .windy: return "wind"
        case .foggy: return "cloud.fog.fill"
        case .hail: return "cloud.hail.fill"
        }
    }
}

// MARK: - Activities & Habits

struct DaylaoActivity: Identifiable, Hashable {
    let id: String
    let sfSymbol: String
    let isHabit: Bool

    static let habits: [DaylaoActivity] = [
        .init(id: "sport", sfSymbol: "figure.run", isHabit: true),
        .init(id: "water", sfSymbol: "drop.fill", isHabit: true),
        .init(id: "reading", sfSymbol: "book.fill", isHabit: true),
        .init(id: "meditation", sfSymbol: "sparkles", isHabit: true),
        .init(id: "walk", sfSymbol: "figure.walk", isHabit: true),
        .init(id: "sleep_health", sfSymbol: "bed.double.fill", isHabit: true),
    ]

    static let lifestyle: [DaylaoActivity] = [
        .init(id: "coffee", sfSymbol: "cup.and.saucer.fill", isHabit: false),
        .init(id: "music", sfSymbol: "headphones", isHabit: false),
        .init(id: "movie", sfSymbol: "film.fill", isHabit: false),
        .init(id: "gaming", sfSymbol: "gamecontroller.fill", isHabit: false),
        .init(id: "cooking", sfSymbol: "fork.knife", isHabit: false),
        .init(id: "art", sfSymbol: "paintpalette.fill", isHabit: false),
        .init(id: "shopping", sfSymbol: "bag.fill", isHabit: false),
        .init(id: "travel", sfSymbol: "airplane", isHabit: false),
    ]

    static let socialAndWork: [DaylaoActivity] = [
        .init(id: "friends", sfSymbol: "person.2.fill", isHabit: false),
        .init(id: "family", sfSymbol: "house.fill", isHabit: false),
        .init(id: "partner", sfSymbol: "heart.fill", isHabit: false),
        .init(id: "work", sfSymbol: "briefcase.fill", isHabit: false),
        .init(id: "study", sfSymbol: "graduationcap.fill", isHabit: false),
        .init(id: "cleaning", sfSymbol: "bubbles.and.sparkles.fill", isHabit: false),
    ]

    static let all: [DaylaoActivity] = habits + lifestyle + socialAndWork

    static func symbol(for id: String) -> String {
        all.first(where: { $0.id == id })?.sfSymbol ?? "star.fill"
    }
}

// MARK: - Insights

struct InsightItem: Identifiable {
    let id = UUID()
    let title: String
    let description: String
    let sfSymbol: String
    let colors: [Color]
}

// MARK: - JSON Backup DTO

struct DaylaoBackupPayload: Codable {
    let app: String
    let version: Int
    let exportedAt: Date
    let entries: [DailyEntryDTO]
}

struct DailyEntryDTO: Codable {
    let date: Date
    let moodCode: String
    let note: String?
    let customStory: String?
    let savedStory: String?
    let sleepQuality: String?
    let weather: String?
    let activityIDs: [String]
    let promptQuestion: String?
}
