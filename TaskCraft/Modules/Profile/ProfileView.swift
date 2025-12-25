import SwiftUI

struct ProfileView: View {
    @StateObject private var viewModel = ProfileViewModel()
    @StateObject private var shareService = ShareService.shared
    @State private var showingResetAlert = false
    
    var body: some View {
        NavigationStack {
            Form {
                Section {
                    VStack(spacing: 16) {
                        VStack(spacing: 8) {
                            Text("Level \(viewModel.userProfile.level)")
                                .font(.largeTitle)
                                .fontWeight(.bold)
                            
                            Text("\(viewModel.userProfile.xp) XP")
                                .font(.title3)
                                .foregroundColor(.secondary)
                        }
                        
                        ProgressView(value: viewModel.userProfile.xpProgress)
                            .progressViewStyle(.linear)
                        
                        Text("\(viewModel.userProfile.xpForNextLevel - (viewModel.userProfile.xp % 100)) XP to next level")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    .padding(.vertical, 8)
                } header: {
                    Text("Progress")
                }
                
                Section {
                    HStack {
                        Text("Tasks Completed")
                        Spacer()
                        Text("\(viewModel.userProfile.totalTasksCompleted)")
                            .foregroundColor(.secondary)
                    }
                    
                    HStack {
                        Text("Current Streak")
                        Spacer()
                        Text("\(viewModel.userProfile.currentStreak) days")
                            .foregroundColor(.secondary)
                    }
                    
                    HStack {
                        Text("Longest Streak")
                        Spacer()
                        Text("\(viewModel.userProfile.longestStreak) days")
                            .foregroundColor(.secondary)
                    }
                    
                    HStack {
                        Text("Focus Time")
                        Spacer()
                        Text("\(viewModel.userProfile.totalFocusMinutes) min")
                            .foregroundColor(.secondary)
                    }
                } header: {
                    Text("Statistics")
                }
                
                Section {
                    ForEach(viewModel.achievements) { achievement in
                        AchievementRowView(
                            achievement: achievement,
                            isUnlocked: viewModel.isAchievementUnlocked(achievement)
                        )
                    }
                } header: {
                    Text("Achievements")
                } footer: {
                    Text("Complete tasks and maintain streaks to unlock achievements")
                }
                
                Section {
                    Picker("Theme", selection: Binding(
                        get: { viewModel.userProfile.theme },
                        set: { newTheme in
                            _Concurrency.Task {
                                await viewModel.updateTheme(newTheme)
                            }
                        }
                    )) {
                        ForEach(UserProfile.AppTheme.allCases, id: \.self) { theme in
                            Text(theme.displayName).tag(theme)
                        }
                    }
                    
                    Toggle("Focus Mode", isOn: Binding(
                        get: { viewModel.userProfile.focusModeEnabled },
                        set: { _ in
                            _Concurrency.Task {
                                await viewModel.toggleFocusMode()
                            }
                        }
                    ))
                } header: {
                    Text("Settings")
                }
                
                Section {
                    Button {
                        Task {
                            if let url = await viewModel.exportData() {
                                shareService.shareItems([url])
                            }
                        }
                    } label: {
                        Label("Export Data", systemImage: "square.and.arrow.up")
                    }
                    
                    Button(role: .destructive) {
                        showingResetAlert = true
                    } label: {
                        Label("Reset All Data", systemImage: "trash")
                    }
                } header: {
                    Text("Data Management")
                } footer: {
                    Text("Export your data as JSON or reset all data. This action cannot be undone.")
                }
            }
            .navigationTitle("Profile")
            .alert("Reset All Data", isPresented: $showingResetAlert) {
                Button("Cancel", role: .cancel) {}
                Button("Reset", role: .destructive) {
                    Task {
                        await viewModel.resetData()
                    }
                }
            } message: {
                Text("This will delete all your tasks, projects, and progress. This action cannot be undone.")
            }
            .sheet(isPresented: $shareService.isPresentingShareSheet) {
                TaskShareSheet(items: shareService.currentShareItems.isEmpty ? shareService.shareItems : shareService.currentShareItems, isPresented: $shareService.isPresentingShareSheet)
            }
            .task {
                await viewModel.loadProfile()
            }
        }
    }
}




