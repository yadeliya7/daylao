import Foundation
import SwiftUI

enum InsightsService {
    static func generate(entries: [DailyEntry], strings s: DaylaoStrings) -> [InsightItem] {
        guard entries.count >= 3 else { return [] }
        var items: [InsightItem] = []

        let scores = entries.map { $0.mood.score }
        let globalAvg = scores.reduce(0, +) / Double(scores.count)

        // 1. Activity correlations (Super Power & Energy Drain)
        var activityScores: [String: [Double]] = [:]
        for entry in entries {
            let score = entry.mood.score
            for id in entry.activityIDs {
                activityScores[id, default: []].append(score)
            }
        }

        var bestAct: String?
        var bestDelta = 0.35
        var worstAct: String?
        var worstDelta = -0.35

        for (id, list) in activityScores where list.count >= 2 {
            let avg = list.reduce(0, +) / Double(list.count)
            let delta = avg - globalAvg
            if delta > bestDelta {
                bestDelta = delta
                bestAct = id
            }
            if delta < worstDelta {
                worstDelta = delta
                worstAct = id
            }
        }

        if let bestAct {
            let name = s.activityName(bestAct)
            let pct = min(max(Int((bestDelta / 5.0 * 100).rounded()), 5), 95)
            items.append(InsightItem(
                title: s.t("Süper Gücün: \(name)", "Super Power: \(name)"),
                description: s.t(
                    "\(name) yaptığın günlerde ruh halin ortalamanın yaklaşık %\(pct) üzerinde seyrediyor.",
                    "On days with \(name), your mood trends about \(pct)% above your average."
                ),
                sfSymbol: "bolt.fill",
                colors: [Color(red: 0.18, green: 0.62, blue: 0.48), Color(red: 0.11, green: 0.42, blue: 0.33)]
            ))
        }

        if let worstAct {
            let name = s.activityName(worstAct)
            items.append(InsightItem(
                title: s.t("Enerji Düşüren: \(name)", "Energy Drain: \(name)"),
                description: s.t(
                    "\(name) günlerinde ruh halin biraz daha düşük. Küçük molalar eklemeyi dene.",
                    "Your mood tends to dip on \(name) days. Try pairing it with a quiet break."
                ),
                sfSymbol: "battery.25percent",
                colors: [Color(red: 0.82, green: 0.38, blue: 0.24), Color(red: 0.63, green: 0.24, blue: 0.14)]
            ))
        }

        // 2. Sleep Impact
        let goodSleep = entries.filter { $0.sleepQuality == SleepQuality.good.rawValue }.map(\.mood.score)
        let badSleep = entries.filter { $0.sleepQuality == SleepQuality.bad.rawValue }.map(\.mood.score)
        if !goodSleep.isEmpty && !badSleep.isEmpty {
            let gAvg = goodSleep.reduce(0, +) / Double(goodSleep.count)
            let bAvg = badSleep.reduce(0, +) / Double(badSleep.count)
            if gAvg > bAvg + 0.3 {
                let diff = Int(((gAvg - bAvg) / 5.0 * 100).rounded())
                items.append(InsightItem(
                    title: s.t("Uyku Etkisi", "Sleep Impact"),
                    description: s.t(
                        "İyi uyuduğun günlerde ruh halin kötü uyku günlerine göre %\(diff) daha yüksek.",
                        "Well-rested days lift your mood by ~\(diff)% compared to poor sleep days."
                    ),
                    sfSymbol: "moon.stars.fill",
                    colors: [Color(red: 0.28, green: 0.34, blue: 0.72), Color(red: 0.18, green: 0.22, blue: 0.52)]
                ))
            }
        }

        // 3. Weekend vs Weekday
        let cal = Calendar.current
        let weekend = entries.filter { cal.isDateInWeekend($0.date) }.map(\.mood.score)
        let weekday = entries.filter { !cal.isDateInWeekend($0.date) }.map(\.mood.score)
        if weekend.count >= 2 && weekday.count >= 2 {
            let weAvg = weekend.reduce(0, +) / Double(weekend.count)
            let wdAvg = weekday.reduce(0, +) / Double(weekday.count)
            if abs(weAvg - wdAvg) >= 0.3 {
                let betterWeekend = weAvg > wdAvg
                items.append(InsightItem(
                    title: betterWeekend ? s.t("Hafta Sonu Etkisi", "Weekend Glow") : s.t("Hafta İçi Ritmi", "Weekday Rhythm"),
                    description: betterWeekend
                        ? s.t("Hafta sonları çok daha huzurlu ve enerjik hissediyorsun.", "You feel noticeably brighter and more relaxed on weekends.")
                        : s.t("Hafta içi rutinlerin seni daha dengeli ve üretken hissettiriyor.", "Your weekday routines keep your mood steadier and uplifted."),
                    sfSymbol: "calendar",
                    colors: [Color(red: 0.55, green: 0.32, blue: 0.88), Color(red: 0.35, green: 0.18, blue: 0.68)]
                ))
            }
        }

        // 4. Magic Duo
        var pairScores: [String: [Double]] = [:]
        for entry in entries {
            let sortedActs = entry.activityIDs.sorted()
            guard sortedActs.count >= 2 else { continue }
            for i in 0..<sortedActs.count {
                for j in (i + 1)..<sortedActs.count {
                    let key = "\(sortedActs[i])|\(sortedActs[j])"
                    pairScores[key, default: []].append(entry.mood.score)
                }
            }
        }
        var bestPair: String?
        var bestPairAvg = globalAvg + 0.4
        for (pair, list) in pairScores where list.count >= 2 {
            let avg = list.reduce(0, +) / Double(list.count)
            if avg > bestPairAvg {
                bestPairAvg = avg
                bestPair = pair
            }
        }
        if let bestPair {
            let parts = bestPair.split(separator: "|").map(String.init)
            if parts.count == 2 {
                let a1 = s.activityName(parts[0])
                let a2 = s.activityName(parts[1])
                items.append(InsightItem(
                    title: s.t("Sihirli İkili", "Magic Duo"),
                    description: s.t(
                        "\(a1) + \(a2) bir araya geldiğinde en yüksek ruh hali skorlarına ulaşıyorsun.",
                        "Pairing \(a1) and \(a2) consistently brings out your brightest days."
                    ),
                    sfSymbol: "sparkles",
                    colors: [Color(red: 0.88, green: 0.39, blue: 0.53), Color(red: 0.65, green: 0.21, blue: 0.36)]
                ))
            }
        }

        // 5. Emotional Balance
        let variance = scores.map { pow($0 - globalAvg, 2) }.reduce(0, +) / Double(scores.count)
        let stdDev = sqrt(variance)
        items.append(InsightItem(
            title: stdDev < 0.9 ? s.t("Dengeli Zihin", "Steady Balance") : s.t("Dinamik Duygular", "Dynamic Flow"),
            description: stdDev < 0.9
                ? s.t("Son kayıtlarında duygusal dengen oldukça istikrarlı görünüyor.", "Your recent entries show calm, steady emotional consistency.")
                : s.t("Duyguların gün içinde renkli değişimler gösteriyor; yazmak bu akışı dengelemene yardımcı olur.", "Your mood moves dynamically across days; journaling helps anchor that flow."),
            sfSymbol: "waveform.path.ecg",
            colors: [Color(red: 0.24, green: 0.49, blue: 0.69), Color(red: 0.14, green: 0.31, blue: 0.45)]
        ))

        return items
    }
}
