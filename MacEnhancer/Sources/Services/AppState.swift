//
//  AppState.swift
//  MacEnhancer
//
//  Global application state management
//

import Foundation
import SwiftUI
import os.log

@MainActor
final class AppState: ObservableObject {
    static let shared = AppState()
    private let logger = Logger(subsystem: "com.macenhancer.app", category: "AppState")
    
    // MARK: - Published Properties
    
    @Published var currentView: AppView = .dashboard
    @Published var showOnboarding: Bool = false
    @Published var onboardingStep: Int = 0
    @Published var userMode: UserMode = .simple
    @Published var selectedProfile: UserProfile?
    @Published var showSettings: Bool = false
    @Published var showHelp: Bool = false
    @Published var showErrorAlert: Bool = false
    @Published var errorMessage: String?
    @Published var showConfirmDialog: Bool = false
    @Published var confirmAction: (() -> Void)?
    @Published var confirmTitle: String = ""
    @Published var confirmMessage: String = ""
    
    // MARK: - System Info
    
    @Published var macOSVersion: String = ""
    @Published var macModel: String = ""
    @Published var chipType: String = ""
    @Published var totalRAM: String = ""
    @Published var diskSpace: String = ""
    @Published var batteryInfo: String = ""
    
    private init() {
        loadUserMode()
        refreshSystemInfo()
    }
    
    // MARK: - User Mode
    
    enum UserMode: String, Codable, CaseIterable {
        case simple = "Simple"
        case advanced = "Advanced"
        
        var description: String {
            switch self {
            case .simple:
                return "Shows only safe, recommended tweaks with simplified explanations"
            case .advanced:
                return "Shows all available tweaks including advanced options with technical details"
            }
        }
    }
    
    enum AppView: String, CaseIterable {
        case dashboard
        case finder
        case dock
        case screenshots
        case keyboard
        case trackpad
        case accessibility
        case windows
        case battery
        case storage
        case spotlight
        case network
        case advanced
        case backup
        case logs
        case troubleshooting
        case settings
    }
    
    func setUserMode(_ mode: UserMode) {
        userMode = mode
        saveUserMode()
        
        if mode == .simple {
            TweakManager.shared.enableSafeMode()
        } else {
            TweakManager.shared.enableAdvancedMode()
        }
        
        logger.info("User mode set to: \(mode.rawValue)")
    }
    
    private func saveUserMode() {
        UserDefaults.standard.set(userMode.rawValue, forKey: "UserMode")
    }
    
    private func loadUserMode() {
        let savedMode = UserDefaults.standard.string(forKey: "UserMode") ?? UserMode.simple.rawValue
        userMode = UserMode(rawValue: savedMode) ?? .simple
        
        if userMode == .simple {
            TweakManager.shared.enableSafeMode()
        } else {
            TweakManager.shared.enableAdvancedMode()
        }
    }
    
    // MARK: - Onboarding
    
    func startOnboarding() {
        showOnboarding = true
        onboardingStep = 0
    }
    
    func nextOnboardingStep() {
        if onboardingStep < 2 {
            onboardingStep += 1
        } else {
            showOnboarding = false
        }
    }
    
    func previousOnboardingStep() {
        if onboardingStep > 0 {
            onboardingStep -= 1
        }
    }
    
    func completeOnboarding() {
        showOnboarding = false
        UserDefaults.standard.set(true, forKey: "HasCompletedOnboarding")
    }
    
    // MARK: - System Info Refresh
    
    func refreshSystemInfo() {
        // macOS Version
        let version = ProcessInfo.processInfo.operatingSystemVersion
        macOSVersion = "macOS \(version.majorVersion).\(version.minorVersion).\(version.patchVersion)"
        
        // Mac Model
        macModel = getMacModel()
        
        // Chip Type
        chipType = getChipType()
        
        // RAM
        totalRAM = formatRAM(ProcessInfo.processInfo.physicalMemory)
        
        // Disk Space
        diskSpace = getAvailableDiskSpace()
        
        // Battery Info
        batteryInfo = getBatteryInfo()
    }
    
    private func getMacModel() -> String {
        var size = 0
        sysctlbyname("hw.model", nil, &size, nil, 0)
        var model = [CChar](repeating: 0, count: size)
        sysctlbyname("hw.model", &model, &size, nil, 0)
        return String(cString: model)
    }
    
    private func getChipType() -> String {
        #if arch(arm64)
        return "Apple Silicon"
        #elseif arch(x86_64)
        return "Intel"
        #else
        return "Unknown"
        #endif
    }
    
    private func formatRAM(_ bytes: UInt64) -> String {
        let gb = Double(bytes) / 1_073_741_824
        if gb >= 1 {
            return String(format: "%.1f GB", gb)
        } else {
            let mb = Double(bytes) / 1_048_576
            return String(format: "%.0f MB", mb)
        }
    }
    
    private func getAvailableDiskSpace() -> String {
        do {
            let values = try FileManager.default.attributesOfFileSystem(forPath: "/")
            if let freeSpace = values[.systemFreeSize] as? UInt64 {
                let gb = Double(freeSpace) / 1_073_741_824
                return String(format: "%.1f GB available", gb)
            }
        } catch {
            logger.error("Failed to get disk space: \(error.localizedDescription)")
        }
        return "Unknown"
    }
    
    private func getBatteryInfo() -> String {
        // Simplified - would use IOKit in production
        return "Checking..."
    }
    
    // MARK: - Error Handling
    
    func showError(_ message: String) {
        errorMessage = message
        showErrorAlert = true
        logger.error("User-facing error: \(message)")
    }
    
    func showConfirmation(
        title: String,
        message: String,
        action: @escaping () -> Void
    ) {
        confirmTitle = title
        confirmMessage = message
        confirmAction = action
        showConfirmDialog = true
    }
    
    // MARK: - Navigation
    
    func navigateTo(_ view: AppView) {
        currentView = view
    }
    
    func goBackToDashboard() {
        currentView = .dashboard
    }
}

// MARK: - C String Extension for sysctl

extension String {
    static func from<CChar>(cString: [CChar]) -> String {
        return String(cString: cString)
    }
}

// Import sysctl for system info
#if os(macOS)
import Darwin
#endif
