import Foundation
import Combine

@MainActor
final class PomodoroTimer: ObservableObject {
    @Published var isRunning: Bool = false
    @Published var timeRemaining: TimeInterval = 0
    @Published var totalDuration: TimeInterval = 0
    @Published var currentTaskId: UUID?
    
    private var timer: Timer?
    private var startTime: Date?
    private var pausedTime: TimeInterval = 0
    
    private let storageService = StorageService.shared
    private let gamificationService = GamificationService.shared
    
    func start(task: TodoTask) {
        guard !isRunning else { return }
        
        currentTaskId = task.id
        totalDuration = TimeInterval(task.pomodoroMinutes * 60)
        timeRemaining = totalDuration
        startTime = Date()
        pausedTime = 0
        isRunning = true
        
        AppLogger.timerStarted(taskId: task.id, duration: task.pomodoroMinutes)
        
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            guard let self = self else { return }
            self.tick()
        }
    }
    
    func stop() async {
        guard isRunning, let taskId = currentTaskId else { return }
        
        timer?.invalidate()
        timer = nil
        
        let completed = timeRemaining <= 0
        AppLogger.timerStopped(taskId: taskId, completed: completed)
        
        if completed {
            if let task = storageService.appData.tasks.first(where: { $0.id == taskId }) {
                var updatedTask = task
                updatedTask.pomodoroCompleted += 1
                await storageService.updateTask(updatedTask)
                
                let minutes = Int(totalDuration / 60)
                await gamificationService.addFocusTime(minutes)
            }
        }
        
        isRunning = false
        timeRemaining = 0
        totalDuration = 0
        currentTaskId = nil
        startTime = nil
        pausedTime = 0
    }
    
    func pause() {
        guard isRunning else { return }
        timer?.invalidate()
        timer = nil
        pausedTime = timeRemaining
        isRunning = false
    }
    
    func resume() {
        guard !isRunning, pausedTime > 0, let taskId = currentTaskId else { return }
        timeRemaining = pausedTime
        startTime = Date().addingTimeInterval(-(totalDuration - pausedTime))
        isRunning = true
        
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            guard let self = self else { return }
            self.tick()
        }
    }
    
    private func tick() {
        guard let startTime = startTime else { return }
        
        let elapsed = Date().timeIntervalSince(startTime)
        timeRemaining = max(0, totalDuration - elapsed)
        
        if timeRemaining <= 0 {
            _Concurrency.Task { @MainActor in
                await stop()
            }
        }
    }
    
    var progress: Double {
        guard totalDuration > 0 else { return 0 }
        let calculatedProgress = 1.0 - (timeRemaining / totalDuration)
        return min(max(calculatedProgress, 0), 1)
    }
    
    var formattedTime: String {
        let minutes = Int(timeRemaining) / 60
        let seconds = Int(timeRemaining) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
}

