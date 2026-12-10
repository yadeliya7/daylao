import Foundation
import Observation
import SwiftData
import SwiftUI
import UIKit

@Observable
final class AppState {
    private let defaults = UserDefaults.standard

    var userName: String {
        didSet { defaults.set(userName, forKey: "daylao_user_name") }
    }
    var userBio: String {
        didSet { defaults.set(userBio, forKey: "daylao_user_bio") }
    }
    var avatarFilename: String? {
        didSet { defaults.set(avatarFilename, forKey: "daylao_avatar_file") }
    }
    var isSetupDone: Bool {
        didSet { defaults.set(isSetupDone, forKey: "daylao_setup_done") }
    }
    var languageCode: String {
        didSet { defaults.set(languageCode, forKey: "daylao_lang") }
    }
    var palette: DaylaoPalette {
        didSet { defaults.set(palette.rawValue, forKey: "daylao_palette") }
    }
    var appearance: DaylaoAppearance {
        didSet { defaults.set(appearance.rawValue, forKey: "daylao_appearance") }
    }
    var goalDuration: Int {
        didSet { defaults.set(goalDuration, forKey: "daylao_goal_duration") }
    }

    // Reminder
    var reminderEnabled: Bool {
        didSet { defaults.set(reminderEnabled, forKey: "daylao_reminder_enabled") }
    }
    var reminderDate: Date {
        didSet { defaults.set(reminderDate.timeIntervalSince1970, forKey: "daylao_reminder_ts") }
    }

    // Security (PIN + Face ID + Recovery)
    var isLockEnabled: Bool {
        didSet { defaults.set(isLockEnabled, forKey: "daylao_lock_enabled") }
    }
    var pinCode: String? {
        didSet { defaults.set(pinCode, forKey: "daylao_pin_code") }
    }
    var recoveryQuestion: String {
        didSet { defaults.set(recoveryQuestion, forKey: "daylao_recovery_q") }
    }
    var recoveryAnswer: String {
        didSet { defaults.set(recoveryAnswer, forKey: "daylao_recovery_a") }
    }

    // Runtime lock state
    var isUnlocked: Bool = false
    var lastUnlockDate: Date?

    var strings: DaylaoStrings { DaylaoStrings(lang: languageCode) }
    var hasPin: Bool { (pinCode?.count ?? 0) == 4 }

    init() {
        let d = UserDefaults.standard
        self.userName = d.string(forKey: "daylao_user_name") ?? ""
        self.userBio = d.string(forKey: "daylao_user_bio") ?? ""
        self.avatarFilename = d.string(forKey: "daylao_avatar_file")
        self.isSetupDone = d.bool(forKey: "daylao_setup_done")
        self.languageCode = d.string(forKey: "daylao_lang") ?? "tr"
        self.palette = DaylaoPalette(rawValue: d.string(forKey: "daylao_palette") ?? "") ?? .terracotta
        self.appearance = DaylaoAppearance(rawValue: d.string(forKey: "daylao_appearance") ?? "") ?? .system
        let storedGoal = d.integer(forKey: "daylao_goal_duration")
        self.goalDuration = storedGoal > 0 ? storedGoal : 7
        self.reminderEnabled = d.bool(forKey: "daylao_reminder_enabled")
        let ts = d.double(forKey: "daylao_reminder_ts")
        if ts > 0 {
            self.reminderDate = Date(timeIntervalSince1970: ts)
        } else {
            self.reminderDate = Calendar.current.date(bySettingHour: 21, minute: 0, second: 0, of: Date()) ?? Date()
        }
        self.isLockEnabled = d.bool(forKey: "daylao_lock_enabled")
        self.pinCode = d.string(forKey: "daylao_pin_code")
        self.recoveryQuestion = d.string(forKey: "daylao_recovery_q") ?? ""
        self.recoveryAnswer = d.string(forKey: "daylao_recovery_a") ?? ""
        self.isUnlocked = !(isLockEnabled && hasPin)
    }

    // MARK: - Lock Helpers

    func markUnlocked() {
        isUnlocked = true
        lastUnlockDate = Date()
    }

    func lockIfNeededOnResume() {
        guard isLockEnabled, hasPin else { return }
        if let last = lastUnlockDate, Date().timeIntervalSince(last) < 10 {
            return
        }
        isUnlocked = false
    }

    func verifyPin(_ input: String) -> Bool {
        pinCode != nil && input == pinCode
    }

    func verifyRecovery(_ input: String) -> Bool {
        if recoveryAnswer.isEmpty { return true }
        return input.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() == recoveryAnswer.lowercased()
    }

    func resetPin() {
        isLockEnabled = false
        pinCode = nil
        markUnlocked()
    }

    // MARK: - Media File Storage

    static var mediaDirectory: URL {
        let dir = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("DaylaoMedia", isDirectory: true)
        if !FileManager.default.fileExists(atPath: dir.path) {
            try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        }
        return dir
    }

    static func saveImageData(_ data: Data) -> String? {
        let name = "\(UUID().uuidString).jpg"
        let url = mediaDirectory.appendingPathComponent(name)
        do {
            try data.write(to: url, options: .atomic)
            return name
        } catch {
            return nil
        }
    }

    static func loadImage(filename: String) -> UIImage? {
        let url = mediaDirectory.appendingPathComponent(filename)
        return UIImage(contentsOfFile: url.path)
    }

    // MARK: - Streaks

    func journalStreak(entries: [DailyEntry]) -> Int {
        let keys = Set(entries.map(\.dateKey))
        guard !keys.isEmpty else { return 0 }
        let cal = Calendar.current
        var cursor = cal.startOfDay(for: Date())
        if !keys.contains(DailyEntry.makeDateKey(cursor)) {
            guard let yesterday = cal.date(byAdding: .day, value: -1, to: cursor),
                  keys.contains(DailyEntry.makeDateKey(yesterday)) else {
                return 0
            }
            cursor = yesterday
        }
        var count = 0
        while keys.contains(DailyEntry.makeDateKey(cursor)) {
            count += 1
            guard let prev = cal.date(byAdding: .day, value: -1, to: cursor) else { break }
            cursor = prev
        }
        return count
    }

    func habitStreak(habitID: String, entries: [DailyEntry], referenceDate: Date = Date()) -> Int {
        let map = Dictionary(uniqueKeysWithValues: entries.map { ($0.dateKey, $0) })
        let cal = Calendar.current
        var cursor = cal.startOfDay(for: referenceDate)

        if !(map[DailyEntry.makeDateKey(cursor)]?.activityIDs.contains(habitID) ?? false) {
            guard let yesterday = cal.date(byAdding: .day, value: -1, to: cursor) else { return 0 }
            cursor = yesterday
        }

        let limit = goalDuration == 30 ? 99999 : goalDuration
        var count = 0
        while count < limit {
            if let entry = map[DailyEntry.makeDateKey(cursor)], entry.activityIDs.contains(habitID) {
                count += 1
                guard let prev = cal.date(byAdding: .day, value: -1, to: cursor) else { break }
                cursor = prev
            } else {
                break
            }
        }
        return count
    }

    // MARK: - JSON Backup & Restore

    func exportBackupJSON(entries: [DailyEntry]) throws -> URL {
        let dtos = entries.sorted { $0.date < $1.date }.map {
            DailyEntryDTO(
                date: $0.date,
                moodCode: $0.moodCode,
                note: $0.note,
                customStory: $0.customStory,
                savedStory: $0.savedStory,
                sleepQuality: $0.sleepQuality,
                weather: $0.weather,
                activityIDs: $0.activityIDs,
                promptQuestion: $0.promptQuestion
            )
        }
        let payload = DaylaoBackupPayload(app: "Daylao", version: 1, exportedAt: Date(), entries: dtos)
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        encoder.dateEncodingStrategy = .iso8601
        let data = try encoder.encode(payload)
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("Daylao_Backup.json")
        try data.write(to: url, options: .atomic)
        return url
    }

    func importBackupJSON(_ rawString: String, context: ModelContext) throws -> Int {
        guard let data = rawString.data(using: .utf8) else { return 0 }
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        let payload = try decoder.decode(DaylaoBackupPayload.self, from: data)
        var imported = 0
        for dto in payload.entries {
            let entry = DailyEntry(
                date: dto.date,
                moodCode: dto.moodCode,
                note: dto.note,
                customStory: dto.customStory,
                savedStory: dto.savedStory,
                sleepQuality: dto.sleepQuality,
                weather: dto.weather,
                activityIDs: dto.activityIDs,
                promptQuestion: dto.promptQuestion
            )
            context.insert(entry)
            imported += 1
        }
        try context.save()
        return imported
    }
}
