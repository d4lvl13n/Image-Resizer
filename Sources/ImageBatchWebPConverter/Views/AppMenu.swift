import SwiftUI
import AppKit
import Utils  // Add this import to access WindowManager

struct AppMenu: Commands {
    @ObservedObject private var windowManager = WindowManager.shared
    @AppStorage("hasSeenOnboarding") private var hasSeenOnboarding = false
    @AppStorage("showLogs") private var showLogs = false
    @AppStorage("showLicenseSheet") private var showLicenseSheet = false
    @ObservedObject private var licenseManager = LicenseManager.shared
    private let purchaseURL = URL(string: "https://yourdomain.com/buy")!
    private let helpURL = URL(string: "https://yourdomain.com/help")!
    
    var body: some Commands {
        CommandMenu("License") {
            Button("Enter License...") {
                showLicenseSheet = true
            }
            .keyboardShortcut("k", modifiers: [.command])
            
            if licenseManager.isLicensed {
                Button("Deactivate License") {
                    licenseManager.deactivate()
                }
            } else {
                Button("Buy License...") {
                    NSWorkspace.shared.open(purchaseURL)
                }
            }
            
            Divider()
            
            if licenseManager.isLicensed {
                Button("Licensed") {}
                    .disabled(true)
            } else if licenseManager.isTrialExpired {
                Button("Trial expired") {}
                    .disabled(true)
            } else {
                Button("Trial: \(licenseManager.trialDaysRemaining) days left") {}
                    .disabled(true)
            }
        }
        
        CommandMenu("Help") {
            Button("Getting Started") {
                hasSeenOnboarding = false
                if let window = NSApp.mainWindow {
                    window.close()
                }
            }
            .keyboardShortcut("o", modifiers: [.command, .shift])
            
            Button("Help Center") {
                NSWorkspace.shared.open(helpURL)
            }
        }
        
        CommandGroup(after: .windowSize) {
            Toggle("Show Logs", isOn: $showLogs)
                .keyboardShortcut("l", modifiers: [.command, .shift])
            
            Divider()
            
            Button("Show Comparison Window") {
                windowManager.showComparisonWindow()
            }
            .keyboardShortcut("1", modifiers: [.command])
            
            Button("Restore Default Layout") {
                windowManager.restoreDefaultLayout()
            }
            .keyboardShortcut("r", modifiers: [.command, .shift])
            
        }
    }
}
