import Charts
import SwiftData
import SwiftUI

struct InsightsView: View {
    @Environment(AppState.self) private var state
    @Query(sort: \DailyEntry.date, order: .forward) private var entries: [DailyEntry]

    var body: some View {
        let s = state.strings
        let accent = state.palette.accent

        NavigationStack {
            Group {
                if entries.count < 3 {
                    ContentUnavailableView(
                        s.tabInsights,
                        systemImage: "chart.xyaxis.line",
                        description: Text(s.notEnoughData)
                    )
                } else {
                    ScrollView {
                        VStack(alignment: .leading, spacing: 20) {
                            // 1. Smart Insights Carousel
                            let insights = InsightsService.generate(entries: entries, strings: s)
                            if !insights.isEmpty {
                                VStack(alignment: .leading, spacing: 12) {
                                    Text(s.smartInsights).font(.headline)
                                    ScrollView(.horizontal, showsIndicators: false) {
                                        HStack(spacing: 12) {
                                            ForEach(insights) { item in
                                                VStack(alignment: .leading, spacing: 10) {
                                                    Label(item.title, systemImage: item.sfSymbol)
                                                        .font(.subheadline.bold())
                                                        .foregroundStyle(.white)
                                                        .lineLimit(1)
                                                    Text(item.description)
                                                        .font(.footnote)
                                                        .foregroundStyle(.white.opacity(0.92))
                                                        .fixedSize(horizontal: false, vertical: true)
                                                    Spacer(minLength: 0)
                                                }
                                                .padding(18)
                                                .frame(width: 266, height: 148, alignment: .topLeading)
                                                .background(
                                                    LinearGradient(
                                                        colors: item.colors,
                                                        startPoint: .topLeading,
                                                        endPoint: .bottomTrailing
                                                    )
                                                )
                                                .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
                                            }
                                        }
                                    }
                                }
                            }

                            // 2. Mood Trend (Swift Charts)
                            let last14 = Array(entries.suffix(14))
                            VStack(alignment: .leading, spacing: 14) {
                                Text(s.moodTrend).font(.headline)
                                Chart(last14) { entry in
                                    AreaMark(
                                        x: .value("Date", entry.date),
                                        y: .value("Mood", entry.mood.score)
                                    )
                                    .interpolationMethod(.catmullRom)
                                    .foregroundStyle(
                                        LinearGradient(
                                            colors: [accent.opacity(0.28), accent.opacity(0.02)],
                                            startPoint: .top,
                                            endPoint: .bottom
                                        )
                                    )

                                    LineMark(
                                        x: .value("Date", entry.date),
                                        y: .value("Mood", entry.mood.score)
                                    )
                                    .interpolationMethod(.catmullRom)
                                    .foregroundStyle(accent)
                                    .lineStyle(StrokeStyle(lineWidth: 2.5))

                                    PointMark(
                                        x: .value("Date", entry.date),
                                        y: .value("Mood", entry.mood.score)
                                    )
                                    .foregroundStyle(entry.mood.color)
                                    .symbolSize(48)
                                }
                                .chartYScale(domain: 1...5.3)
                                .chartYAxis(.hidden)
                                .frame(height: 190)
                            }
                            .daylaoCard()

                            // 3. Sleep Quality Donut (Swift Charts SectorMark)
                            sleepChartCard(s: s)

                            // 4. Top Activities (Swift Charts BarMark)
                            topActivitiesCard(s: s, accent: accent)
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 16)
                        .padding(.bottom, 104)
                    }
                    .background(DaylaoAmbientBackground(palette: state.palette))
                }
            }
            .navigationTitle(s.tabInsights)
        }
    }

    @ViewBuilder
    private func sleepChartCard(s: DaylaoStrings) -> some View {
        let counts: [(SleepQuality, Int)] = SleepQuality.allCases.compactMap { q in
            let c = entries.filter { $0.sleepQuality == q.rawValue }.count
            return c > 0 ? (q, c) : nil
        }

        if !counts.isEmpty {
            VStack(alignment: .leading, spacing: 14) {
                Text(s.sleepAnalysis).font(.headline)
                HStack(spacing: 20) {
                    Chart(counts, id: \.0) { item in
                        SectorMark(
                            angle: .value("Count", item.1),
                            innerRadius: .ratio(0.58),
                            angularInset: 2
                        )
                        .cornerRadius(6)
                        .foregroundStyle(item.0.color)
                    }
                    .frame(width: 130, height: 130)

                    VStack(alignment: .leading, spacing: 10) {
                        ForEach(counts, id: \.0) { item in
                            HStack {
                                Circle().fill(item.0.color).frame(width: 10, height: 10)
                                Text(s.sleepName(item.0)).font(.subheadline)
                                Spacer()
                                Text("\(item.1)").font(.subheadline.bold())
                            }
                        }
                    }
                }
            }
            .daylaoCard()
        }
    }

    @ViewBuilder
    private func topActivitiesCard(s: DaylaoStrings, accent: Color) -> some View {
        let freq: [(String, Int)] = {
            var map: [String: Int] = [:]
            for e in entries {
                for id in e.activityIDs { map[id, default: 0] += 1 }
            }
            return map.sorted { $0.value > $1.value }.prefix(6).map { ($0.key, $0.value) }
        }()

        if !freq.isEmpty {
            VStack(alignment: .leading, spacing: 14) {
                Text(s.topActivities).font(.headline)
                Chart(freq, id: \.0) { item in
                    BarMark(
                        x: .value("Count", item.1),
                        y: .value("Activity", s.activityName(item.0))
                    )
                    .foregroundStyle(accent.gradient)
                    .cornerRadius(6)
                    .annotation(position: .trailing) {
                        Text("\(item.1)×")
                            .font(.caption2.bold())
                            .foregroundStyle(.secondary)
                    }
                }
                .chartXAxis(.hidden)
                .frame(height: CGFloat(freq.count * 38))
            }
            .daylaoCard()
        }
    }
}
