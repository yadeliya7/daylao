import SwiftUI

struct MainTabView: View {
    @Environment(AppState.self) private var state
    @Environment(\.colorScheme) private var scheme
    @Namespace private var glassLensNamespace
    @State private var selectedTab = 0
    @State private var hapticTick = 0

    var body: some View {
        let s = state.strings
        let accent = state.palette.accent

        let items: [(Int, String, String)] = [
            (0, s.tabHome, "sun.max.fill"),
            (1, s.tabJournal, "book.fill"),
            (2, s.tabCalendar, "calendar"),
            (3, s.tabInsights, "chart.xyaxis.line"),
            (4, s.tabProfile, "person.fill")
        ]

        ZStack(alignment: .bottom) {
            Group {
                switch selectedTab {
                case 0: HomeView(onProfileTap: { selectedTab = 4 })
                case 1: JournalView()
                case 2: CalendarView()
                case 3: InsightsView()
                default: ProfileView()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            // Floating iOS 26 Liquid Glass Capsule Tab Bar
            HStack(spacing: 4) {
                ForEach(items, id: \.0) { tabIndex, title, symbol in
                    let isSelected = selectedTab == tabIndex
                    Button {
                        withAnimation(.spring(response: 0.34, dampingFraction: 0.78)) {
                            selectedTab = tabIndex
                            hapticTick += 1
                        }
                    } label: {
                        VStack(spacing: 3) {
                            Image(systemName: symbol)
                                .font(.system(size: 18, weight: isSelected ? .semibold : .regular))
                                .symbolEffect(.bounce, value: isSelected)
                            Text(title)
                                .font(.system(size: 10, weight: isSelected ? .semibold : .medium))
                                .lineLimit(1)
                        }
                        .foregroundStyle(isSelected ? accent : .secondary)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 8)
                        .background {
                            if isSelected {
                                Capsule()
                                    .fill(accent.opacity(scheme == .dark ? 0.24 : 0.16))
                                    .overlay(
                                        Capsule().stroke(
                                            Color.white.opacity(scheme == .dark ? 0.25 : 0.75),
                                            lineWidth: 0.8
                                        )
                                    )
                                    .matchedGeometryEffect(id: "LiquidGlassLens", in: glassLensNamespace)
                            }
                        }
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(6)
            .daylaoLiquidCapsule()
            .padding(.horizontal, 18)
            .padding(.bottom, 6)
            .sensoryFeedback(.selection, trigger: hapticTick)
        }
        .tint(accent)
    }
}
