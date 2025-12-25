import Combine
import SwiftUI

@MainActor
final class ProfileViewModel: ObservableObject {
    @Published var userProfile: UserProfile = UserProfile()
    @Published var achievements: [Achievement] = []
    
    private let storageService = StorageService.shared
    
    init() {
        Task {
            await loadProfile()
        }
    }
    
    func loadProfile() async {
        userProfile = storageService.appData.userProfile
        achievements = Achievement.allAchievements.sorted { achievement1, achievement2 in
            let unlocked1 = userProfile.unlockedAchievements.contains(achievement1.id)
            let unlocked2 = userProfile.unlockedAchievements.contains(achievement2.id)
            if unlocked1 != unlocked2 {
                return unlocked1
            }
            return achievement1.title < achievement2.title
        }
    }
    
    func updateTheme(_ theme: UserProfile.AppTheme) async {
        userProfile.theme = theme
        await storageService.updateUserProfile(userProfile)
    }
    
    func toggleFocusMode() async {
        userProfile.focusModeEnabled.toggle()
        await storageService.updateUserProfile(userProfile)
    }
    
    func exportData() async -> URL? {
        return await storageService.exportData()
    }
    
    func resetData() async {
        await storageService.resetData()
        await loadProfile()
    }
    
    func isAchievementUnlocked(_ achievement: Achievement) -> Bool {
        userProfile.unlockedAchievements.contains(achievement.id)
    }
}


