//
//  MacEnhancerApp.swift
//  MacEnhancer
//
//  A safe, transparent, and reversible macOS utility for advanced preferences
//  Compatible with macOS 12 (Monterey) through macOS 27+
//

import SwiftUI

@main
struct MacEnhancerApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    @StateObject private var appState = AppState.shared
    @StateObject private var tweakManager = TweakManager.shared
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(appState)
                .environmentObject(tweakManager)
                .onAppear {
                    Task {
                        await tweakManager.refreshAllTweaks()
                    }
                }
        }
        .windowStyle(.hiddenTitleBar)
        .commands {
            CommandGroup(replacing: .appInfo) {
                Button("About MacEnhancer") {
                    NSApplication.shared.orderFrontStandardAboutPanel(
                        options: [
                            .applicationName: "MacEnhancer",
                            .applicationVersion: "1.0.0",
                            .credits: NSAttributedString(string: "A safe macOS utility for advanced preferences")
                        ]
                    )
                }
            }
        }
        
        Settings {
            SettingsView()
                .environmentObject(appState)
                .environmentObject(tweakManager)
        }
    }
}

// MARK: - App Delegate

class AppDelegate: NSObject, NSApplicationDelegate {
    func applicationDidFinishLaunching(_ notification: Notification) {
        // Configure app appearance
        NSApp.activationPolicy = .regular
        
        // Check for first launch
        if !UserDefaults.standard.bool(forKey: "HasLaunchedBefore") {
            UserDefaults.standard.set(true, forKey: "HasLaunchedBefore")
            NotificationCenter.default.post(name: .showOnboarding, object: nil)
        }
    }
    
    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        return true
    }
}

// MARK: - Notifications

extension Notification.Name {
    static let showOnboarding = Notification.Name("showOnboarding")
    static let tweakApplied = Notification.Name("tweakApplied")
    static let tweakReverted = Notification.Name("tweakReverted")
    static let showError = Notification.Name("showError")
}
