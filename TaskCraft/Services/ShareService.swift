import Combine
import SwiftUI

@MainActor
final class ShareService: ObservableObject {
    static let shared = ShareService()
    
    @Published var isPresentingShareSheet = false
    @Published var shareItems: [Any] = []
    @Published var currentShareItems: [Any] = []
    
    private var shareTask: Task<Void, Never>?
    private var shareRequestId: UUID?
    
    private init() {}
    
    func shareTask(_ task: TodoTask) {
        let shareText = formatTaskForSharing(task)
        let items: [Any] = [shareText]
        
        shareItems(items)
    }
    
    func shareItems(_ items: [Any]) {
        shareTask?.cancel()
        
        let requestId = UUID()
        shareRequestId = requestId
        
        self.shareItems = items
        self.currentShareItems = items
        
        if isPresentingShareSheet {
            isPresentingShareSheet = false
        }
        
        shareTask = Task { @MainActor in
            try? await Task.sleep(nanoseconds: 50_000_000)
            
            guard self.shareRequestId == requestId else { return }
            
            guard !self.currentShareItems.isEmpty else { return }
            
            self.isPresentingShareSheet = true
        }
    }
    
    private func formatTaskForSharing(_ task: TodoTask) -> String {
        var text = "📋 \(task.title)\n\n"
        
        if !task.notes.isEmpty {
            text += "📝 \(task.notes)\n\n"
        }
        
        text += "⚡ Priority: \(task.priority.displayName)\n"
        text += "✅ Status: \(task.isCompleted ? "Completed" : "In Progress")\n"
        
        if let dueDate = task.dueDate {
            let formatter = DateFormatter()
            formatter.dateStyle = .medium
            formatter.timeStyle = .short
            text += "📅 Due Date: \(formatter.string(from: dueDate))\n"
        }
        
        if let scheduledDate = task.scheduledDate {
            let formatter = DateFormatter()
            formatter.dateStyle = .medium
            formatter.timeStyle = .short
            text += "⏰ Scheduled: \(formatter.string(from: scheduledDate))\n"
        }
        
        if task.pomodoroMinutes > 0 {
            text += "🍅 Pomodoro: \(task.pomodoroMinutes) minutes\n"
            if task.pomodoroCompleted > 0 {
                text += "✅ Completed: \(task.pomodoroCompleted) pomodoros\n"
            }
        }
        
        return text
    }
}

struct TaskShareSheet: UIViewControllerRepresentable {
    let items: [Any]
    @Binding var isPresented: Bool
    
    func makeUIViewController(context: Context) -> UIActivityViewController {
        let activityViewController = UIActivityViewController(
            activityItems: items,
            applicationActivities: nil
        )
        
        activityViewController.completionWithItemsHandler = { _, _, _, _ in
            DispatchQueue.main.async {
                isPresented = false
            }
        }
        
        if let popover = activityViewController.popoverPresentationController {
            if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
               let window = windowScene.windows.first {
                popover.sourceView = window.rootViewController?.view
                popover.sourceRect = CGRect(x: window.bounds.midX, y: window.bounds.midY, width: 0, height: 0)
                popover.permittedArrowDirections = []
            }
        }
        
        return activityViewController
    }
    
    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {
        if let popover = uiViewController.popoverPresentationController {
            if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
               let window = windowScene.windows.first {
                popover.sourceView = window.rootViewController?.view
                popover.sourceRect = CGRect(x: window.bounds.midX, y: window.bounds.midY, width: 0, height: 0)
                popover.permittedArrowDirections = []
            }
        }
    }
}

