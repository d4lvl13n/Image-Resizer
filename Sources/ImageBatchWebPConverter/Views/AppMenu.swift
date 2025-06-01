import SwiftUI
import Utils  // Add this import to access WindowManager

struct AppMenu: Commands {
    @ObservedObject private var windowManager = WindowManager.shared
    @AppStorage("hasSeenOnboarding") private var hasSeenOnboarding = false
    
    var body: some Commands {
        CommandGroup(after: .windowSize) {
            Button("Show Comparison Window") {
                windowManager.showComparisonWindow()
            }
            .keyboardShortcut("1", modifiers: [.command])
            
            Button("Restore Default Layout") {
                windowManager.restoreDefaultLayout()
            }
            .keyboardShortcut("r", modifiers: [.command, .shift])
            
            Divider()
            
            Button("Show Onboarding Again") {
                hasSeenOnboarding = false
                // This will trigger the app to show the onboarding
                if let window = NSApp.mainWindow {
                    window.close()
                }
            }
            .keyboardShortcut("o", modifiers: [.command, .shift])
        }
    }
}