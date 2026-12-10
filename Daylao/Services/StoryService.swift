import Foundation

final class StoryService {
    static let shared = StoryService()
    private var data: [String: [String: [String]]] = [:]

    private init() {
        load()
    }

    private func load() {
        guard let url = Bundle.main.url(forResource: "stories", withExtension: "json"),
              let raw = try? Data(contentsOf: url),
              let decoded = try? JSONDecoder().decode([String: [String: [String]]].self, from: raw) else {
            return
        }
        data = decoded
    }

    private func pick(_ locale: String, _ key: String) -> String {
        let map = data[locale] ?? data["en"] ?? [:]
        guard let list = map[key], !list.isEmpty else { return "" }
        return list.randomElement() ?? ""
    }

    func generate(
        mood: DaylaoMood,
        sleep: SleepQuality?,
        weather: DaylaoWeather?,
        activityIDs: [String],
        note: String? = nil,
        locale: String,
        includeNote: Bool = false
    ) -> String {
        var parts: [String] = []

        let moodSentence = pick(locale, moodKey(for: mood))
        if !moodSentence.isEmpty { parts.append(moodSentence) }

        if sleep == .good {
            let s = pick(locale, "sleep_good")
            if !s.isEmpty { parts.append(s) }
        } else if sleep == .bad {
            let s = pick(locale, "sleep_bad")
            if !s.isEmpty { parts.append(s) }
        }

        if let weather {
            let w = pick(locale, "weather_sentence_\(weather.rawValue)")
            if !w.isEmpty { parts.append(w) }
        }

        for id in activityIDs {
            let a = pick(locale, "journal_\(id)")
            if !a.isEmpty { parts.append(a) }
        }

        if includeNote, let note, !note.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            let tpl = pick(locale, "dayNote")
            if !tpl.isEmpty {
                parts.append(tpl.replacingOccurrences(of: "{note}", with: note.trimmingCharacters(in: .whitespacesAndNewlines)))
            }
        }

        var result = parts.joined(separator: " ")
        if let weather, result.contains("{weather}") {
            let strings = DaylaoStrings(lang: locale)
            result = result.replacingOccurrences(of: "{weather}", with: strings.weatherName(weather))
        }
        return result
    }

    private func moodKey(for mood: DaylaoMood) -> String {
        switch mood {
        case .happy: return "mood_sentence_nese"
        case .sad: return "mood_sentence_huzun"
        case .romantic: return "mood_sentence_romantik"
        case .angry: return "mood_sentence_sinirli"
        case .tired: return "mood_sentence_yorgun"
        case .hopeful: return "mood_sentence_umut"
        case .peaceful: return "mood_sentence_huzur"
        case .nostalgic: return "mood_sentence_nostaljik"
        }
    }
}
