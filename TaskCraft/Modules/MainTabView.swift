import SwiftUI

struct MainTabView: View {
    @StateObject private var storageService = StorageService.shared
    @EnvironmentObject private var coordinator: AppCoordinator

    var body: some View {
        TabView {
            TodayView()
                .tabItem { Label("Today", systemImage: "calendar") }
            
            ProjectsView()
                .tabItem { Label("Projects", systemImage: "folder") }
            
            PlannerView()
                .tabItem { Label("Planner", systemImage: "calendar.badge.clock") }
            
            StatsView()
                .tabItem { Label("Stats", systemImage: "chart.bar") }
            
            ProfileView()
                .tabItem { Label("Profile", systemImage: "person.circle") }
        }
        .task {
            await loadData()
        }
    }
    
    private func loadData() async {
        await storageService.loadData()
    }
}

