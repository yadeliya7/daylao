import SwiftUI

struct MainTabView: View {
    @Environment(AppState.self) private var state
    @State private var selectedTab = 0

    var body: some View {
        let s = state.strings

        TabView(selection: $selectedTab) {
            HomeView(onProfileTap: { selectedTab = 4 })
                .tabItem {
                    Label(s.tabHome, systemImage: "sun.max.fill")
                }
                .tag(0)

            JournalView()
                .tabItem {
                    Label(s.tabJournal, systemImage: "book.fill")
                }
                .tag(1)

            CalendarView()
                .tabItem {
                    Label(s.tabCalendar, systemImage: "calendar")
                }
                .tag(2)

            InsightsView()
                .tabItem {
                    Label(s.tabInsights, systemImage: "chart.xyaxis.line")
                }
                .tag(3)

            ProfileView()
                .tabItem {
                    Label(s.tabProfile, systemImage: "person.fill")
                }
                .tag(4)
        }
        .tint(state.palette.accent)
    }
}
