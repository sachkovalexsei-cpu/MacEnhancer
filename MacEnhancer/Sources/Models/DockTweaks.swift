//
//  DockTweaks.swift
//  MacEnhancer
//
//  Implementation of Dock and Mission Control tweaks
//

import Foundation

// MARK: - Auto-Hide Dock

final class AutoHideDockTweak: BaseTweak {
    init() {
        super.init(
            id: "dock.autoHide",
            title: "Auto-Hide Dock",
            subtitle: "Automatically hide and show the Dock",
            description: "The Dock will automatically hide when not in use and appear when you move your cursor to the edge of the screen. Provides more screen space.",
            category: .dock,
            riskLevel: .safe,
            requiresFinderRelaunch: false,
            testedOnVersions: ["12", "13", "14", "15"],
            commands: TweakCommands(
                read: "defaults read com.apple.dock autohide",
                apply: "defaults write com.apple.dock autohide -bool true",
                revert: "defaults write com.apple.dock autohide -bool false",
                default: "false"
            )
        )
    }
    
    override func currentState() async throws -> TweakState {
        let result = try await CommandRunner.shared.executeCommand(
            "defaults read com.apple.dock autohide",
            timeout: 5
        )
        
        if result.contains("1") || result.lowercased().contains("true") {
            return .enabled
        } else if result.contains("0") || result.lowercased().contains("false") {
            return .disabled
        }
        return .unknown
    }
    
    override func apply() async throws {
        try await CommandRunner.shared.executeCommand(
            "defaults write com.apple.dock autohide -bool true",
            timeout: 5
        )
        try await restartDock()
    }
    
    override func revert() async throws {
        try await CommandRunner.shared.executeCommand(
            "defaults write com.apple.dock autohide -bool false",
            timeout: 5
        )
        try await restartDock()
    }
    
    private func restartDock() async throws {
        try await CommandRunner.shared.executeCommand("killall Dock", timeout: 5)
    }
    
    required init(from decoder: Decoder) throws {
        try super.init(from: decoder)
    }
}

// MARK: - Reduce Dock Auto-Hide Delay

final class ReduceDockDelayTweak: BaseTweak {
    init() {
        super.init(
            id: "dock.reduceDelay",
            title: "Reduce Dock Auto-Hide Delay",
            subtitle: "Make Dock appear faster when hovering",
            description: "Reduces the delay before the Dock appears when auto-hide is enabled. Makes the Dock feel more responsive. Requires auto-hide to be enabled.",
            category: .dock,
            riskLevel: .low,
            requiresFinderRelaunch: false,
            testedOnVersions: ["12", "13", "14", "15"],
            sideEffects: ["May cause Dock to appear unintentionally"],
            commands: TweakCommands(
                read: "defaults read com.apple.dock autohide-delay",
                apply: "defaults write com.apple.dock autohide-delay -float 0.1",
                revert: "defaults delete com.apple.dock autohide-delay",
                default: "0.5"
            )
        )
    }
    
    override func currentState() async throws -> TweakState {
        let result = try await CommandRunner.shared.executeCommand(
            "defaults read com.apple.dock autohide-delay",
            timeout: 5
        )
        
        if let value = Double(result.trimmingCharacters(in: .whitespacesAndNewlines)) {
            if value < 0.3 {
                return .enabled
            } else if value > 0.4 {
                return .disabled
            }
        }
        return .unknown
    }
    
    override func apply() async throws {
        try await CommandRunner.shared.executeCommand(
            "defaults write com.apple.dock autohide-delay -float 0.1",
            timeout: 5
        )
        try await restartDock()
    }
    
    override func revert() async throws {
        try await CommandRunner.shared.executeCommand(
            "defaults delete com.apple.dock autohide-delay",
            timeout: 5
        )
        try await restartDock()
    }
    
    private func restartDock() async throws {
        try await CommandRunner.shared.executeCommand("killall Dock", timeout: 5)
    }
    
    required init(from decoder: Decoder) throws {
        try super.init(from: decoder)
    }
}

// MARK: - Enable Dock Magnification

final class DockMagnificationTweak: BaseTweak {
    init() {
        super.init(
            id: "dock.magnification",
            title: "Enable Dock Magnification",
            subtitle: "Enlarge icons when hovering over the Dock",
            description: "Icons in the Dock will enlarge when you hover over them, making it easier to see and click smaller icons.",
            category: .dock,
            riskLevel: .safe,
            requiresFinderRelaunch: false,
            testedOnVersions: ["12", "13", "14", "15"],
            commands: TweakCommands(
                read: "defaults read com.apple.dock magnification",
                apply: "defaults write com.apple.dock magnification -bool true",
                revert: "defaults write com.apple.dock magnification -bool false",
                default: "false"
            )
        )
    }
    
    override func currentState() async throws -> TweakState {
        let result = try await CommandRunner.shared.executeCommand(
            "defaults read com.apple.dock magnification",
            timeout: 5
        )
        
        if result.contains("1") || result.lowercased().contains("true") {
            return .enabled
        } else if result.contains("0") || result.lowercased().contains("false") {
            return .disabled
        }
        return .unknown
    }
    
    override func apply() async throws {
        try await CommandRunner.shared.executeCommand(
            "defaults write com.apple.dock magnification -bool true",
            timeout: 5
        )
        try await restartDock()
    }
    
    override func revert() async throws {
        try await CommandRunner.shared.executeCommand(
            "defaults write com.apple.dock magnification -bool false",
            timeout: 5
        )
        try await restartDock()
    }
    
    private func restartDock() async throws {
        try await CommandRunner.shared.executeCommand("killall Dock", timeout: 5)
    }
    
    required init(from decoder: Decoder) throws {
        try super.init(from: decoder)
    }
}

// MARK: - Minimize Windows into Application Icon

final class MinimizeIntoIconTweak: BaseTweak {
    init() {
        super.init(
            id: "dock.minimizeIntoIcon",
            title: "Minimize into Application Icon",
            subtitle: "Windows minimize into their app icon instead of Dock tile",
            description: "When minimizing windows, they will animate into the application's icon instead of its position in the Dock. This is the 'Genie' effect alternative.",
            category: .dock,
            riskLevel: .safe,
            requiresFinderRelaunch: false,
            testedOnVersions: ["12", "13", "14", "15"],
            commands: TweakCommands(
                read: "defaults read com.apple.dock mineffect",
                apply: "defaults write com.apple.dock mineffect -string \"scale\"",
                revert: "defaults write com.apple.dock mineffect -string \"genie\"",
                default: "genie"
            )
        )
    }
    
    override func currentState() async throws -> TweakState {
        let result = try await CommandRunner.shared.executeCommand(
            "defaults read com.apple.dock mineffect",
            timeout: 5
        )
        
        if result.lowercased().contains("scale") {
            return .enabled
        } else if result.lowercased().contains("genie") {
            return .disabled
        }
        return .unknown
    }
    
    override func apply() async throws {
        try await CommandRunner.shared.executeCommand(
            "defaults write com.apple.dock mineffect -string \"scale\"",
            timeout: 5
        )
        try await restartDock()
    }
    
    override func revert() async throws {
        try await CommandRunner.shared.executeCommand(
            "defaults write com.apple.dock mineffect -string \"genie\"",
            timeout: 5
        )
        try await restartDock()
    }
    
    private func restartDock() async throws {
        try await CommandRunner.shared.executeCommand("killall Dock", timeout: 5)
    }
    
    required init(from decoder: Decoder) throws {
        try super.init(from: decoder)
    }
}

// MARK: - Show Recent Applications in Dock

final class ShowRecentAppsTweak: BaseTweak {
    init() {
        super.init(
            id: "dock.showRecentApps",
            title: "Show Recent Applications",
            subtitle: "Display recently used apps in the Dock",
            description: "Shows recently opened applications on the right side of the Dock, separated from pinned apps. Helps quickly access frequently used applications.",
            category: .dock,
            riskLevel: .safe,
            requiresFinderRelaunch: false,
            testedOnVersions: ["12", "13", "14", "15"],
            commands: TweakCommands(
                read: "defaults read com.apple.dock show-recents",
                apply: "defaults write com.apple.dock show-recents -bool true",
                revert: "defaults write com.apple.dock show-recents -bool false",
                default: "true"
            )
        )
    }
    
    override func currentState() async throws -> TweakState {
        let result = try await CommandRunner.shared.executeCommand(
            "defaults read com.apple.dock show-recents",
            timeout: 5
        )
        
        if result.contains("1") || result.lowercased().contains("true") {
            return .enabled
        } else if result.contains("0") || result.lowercased().contains("false") {
            return .disabled
        }
        return .unknown
    }
    
    override func apply() async throws {
        try await CommandRunner.shared.executeCommand(
            "defaults write com.apple.dock show-recents -bool true",
            timeout: 5
        )
        try await restartDock()
    }
    
    override func revert() async throws {
        try await CommandRunner.shared.executeCommand(
            "defaults write com.apple.dock show-recents -bool false",
            timeout: 5
        )
        try await restartDock()
    }
    
    private func restartDock() async throws {
        try await CommandRunner.shared.executeCommand("killall Dock", timeout: 5)
    }
    
    required init(from decoder: Decoder) throws {
        try super.init(from: decoder)
    }
}

// MARK: - Automatically Rearrange Spaces

final class AutoRearrangeSpacesTweak: BaseTweak {
    init() {
        super.init(
            id: "missioncontrol.autoRearrange",
            title: "Automatically Rearrange Spaces",
            subtitle: "Let macOS reorder Spaces based on recent use",
            description: "When enabled, macOS will automatically rearrange Spaces in Mission Control based on which ones you use most recently. Disable for a fixed Space order.",
            category: .dock,
            riskLevel: .safe,
            requiresFinderRelaunch: false,
            testedOnVersions: ["12", "13", "14", "15"],
            commands: TweakCommands(
                read: "defaults read com.apple.dock mru-spaces",
                apply: "defaults write com.apple.dock mru-spaces -bool true",
                revert: "defaults write com.apple.dock mru-spaces -bool false",
                default: "true"
            )
        )
    }
    
    override func currentState() async throws -> TweakState {
        let result = try await CommandRunner.shared.executeCommand(
            "defaults read com.apple.dock mru-spaces",
            timeout: 5
        )
        
        if result.contains("1") || result.lowercased().contains("true") {
            return .enabled
        } else if result.contains("0") || result.lowercased().contains("false") {
            return .disabled
        }
        return .unknown
    }
    
    override func apply() async throws {
        try await CommandRunner.shared.executeCommand(
            "defaults write com.apple.dock mru-spaces -bool true",
            timeout: 5
        )
        try await restartDock()
    }
    
    override func revert() async throws {
        try await CommandRunner.shared.executeCommand(
            "defaults write com.apple.dock mru-spaces -bool false",
            timeout: 5
        )
        try await restartDock()
    }
    
    private func restartDock() async throws {
        try await CommandRunner.shared.executeCommand("killall Dock", timeout: 5)
    }
    
    required init(from decoder: Decoder) throws {
        try super.init(from: decoder)
    }
}

// MARK: - Group Windows by Application in Mission Control

final class GroupWindowsByAppTweak: BaseTweak {
    init() {
        super.init(
            id: "missioncontrol.groupByApp",
            title: "Group Windows by Application",
            subtitle: "Show windows grouped by app in Mission Control",
            description: "In Mission Control, windows from the same application will be grouped together. Disable to see all windows individually.",
            category: .dock,
            riskLevel: .safe,
            requiresFinderRelaunch: false,
            testedOnVersions: ["12", "13", "14", "15"],
            commands: TweakCommands(
                read: "defaults read com.apple.dock expose-group-apps",
                apply: "defaults write com.apple.dock expose-group-apps -bool true",
                revert: "defaults write com.apple.dock expose-group-apps -bool false",
                default: "true"
            )
        )
    }
    
    override func currentState() async throws -> TweakState {
        let result = try await CommandRunner.shared.executeCommand(
            "defaults read com.apple.dock expose-group-apps",
            timeout: 5
        )
        
        if result.contains("1") || result.lowercased().contains("true") {
            return .enabled
        } else if result.contains("0") || result.lowercased().contains("false") {
            return .disabled
        }
        return .unknown
    }
    
    override func apply() async throws {
        try await CommandRunner.shared.executeCommand(
            "defaults write com.apple.dock expose-group-apps -bool true",
            timeout: 5
        )
        try await restartDock()
    }
    
    override func revert() async throws {
        try await CommandRunner.shared.executeCommand(
            "defaults write com.apple.dock expose-group-apps -bool false",
            timeout: 5
        )
        try await restartDock()
    }
    
    private func restartDock() async throws {
        try await CommandRunner.shared.executeCommand("killall Dock", timeout: 5)
    }
    
    required init(from decoder: Decoder) throws {
        try super.init(from: decoder)
    }
}
