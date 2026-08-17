//
//  FinderTweaks.swift
//  MacEnhancer
//
//  Implementation of Finder-related tweaks
//

import Foundation
import os.log

// MARK: - Show Hidden Files in Finder

final class ShowHiddenFilesTweak: BaseTweak {
    init() {
        super.init(
            id: "finder.showHiddenFiles",
            title: "Show Hidden Files",
            subtitle: "Display files and folders that start with a dot (.)",
            description: "Enables visibility of hidden files in Finder. These files are typically system files or configuration files. Be careful not to modify or delete system files.",
            category: .finder,
            riskLevel: .low,
            requiresFinderRelaunch: true,
            testedOnVersions: ["12", "13", "14", "15"],
            sideEffects: ["May clutter Finder view with system files", "Be careful not to modify system files"],
            commands: TweakCommands(
                read: "defaults read com.apple.finder AppleShowAllFiles",
                apply: "defaults write com.apple.finder AppleShowAllFiles -bool true",
                revert: "defaults write com.apple.finder AppleShowAllFiles -bool false",
                default: "false"
            )
        )
    }
    
    override func currentState() async throws -> TweakState {
        let result = try await CommandRunner.shared.executeCommand(
            "defaults read com.apple.finder AppleShowAllFiles",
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
            "defaults write com.apple.finder AppleShowAllFiles -bool true",
            timeout: 5
        )
        try await restartFinder()
    }
    
    override func revert() async throws {
        try await CommandRunner.shared.executeCommand(
            "defaults write com.apple.finder AppleShowAllFiles -bool false",
            timeout: 5
        )
        try await restartFinder()
    }
    
    private func restartFinder() async throws {
        try await CommandRunner.shared.executeCommand(
            "killall Finder",
            timeout: 5
        )
    }
    
    required init(from decoder: Decoder) throws {
        try super.init(from: decoder)
    }
}

// MARK: - Show Path Bar in Finder

final class ShowPathBarTweak: BaseTweak {
    init() {
        super.init(
            id: "finder.showPathBar",
            title: "Show Path Bar",
            subtitle: "Display the full path at the bottom of Finder windows",
            description: "Shows a breadcrumb-style path bar at the bottom of Finder windows, making it easier to navigate folder hierarchies and copy paths.",
            category: .finder,
            riskLevel: .safe,
            requiresFinderRelaunch: true,
            testedOnVersions: ["12", "13", "14", "15"],
            commands: TweakCommands(
                read: "defaults read com.apple.finder ShowPathbar",
                apply: "defaults write com.apple.finder ShowPathbar -bool true",
                revert: "defaults write com.apple.finder ShowPathbar -bool false",
                default: "false"
            )
        )
    }
    
    override func currentState() async throws -> TweakState {
        let result = try await CommandRunner.shared.executeCommand(
            "defaults read com.apple.finder ShowPathbar",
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
            "defaults write com.apple.finder ShowPathbar -bool true",
            timeout: 5
        )
        try await restartFinder()
    }
    
    override func revert() async throws {
        try await CommandRunner.shared.executeCommand(
            "defaults write com.apple.finder ShowPathbar -bool false",
            timeout: 5
        )
        try await restartFinder()
    }
    
    private func restartFinder() async throws {
        try await CommandRunner.shared.executeCommand("killall Finder", timeout: 5)
    }
    
    required init(from decoder: Decoder) throws {
        try super.init(from: decoder)
    }
}

// MARK: - Show Status Bar in Finder

final class ShowStatusBarTweak: BaseTweak {
    init() {
        super.init(
            id: "finder.showStatusBar",
            title: "Show Status Bar",
            subtitle: "Display item count and disk space at bottom of Finder windows",
            description: "Shows the status bar at the bottom of Finder windows, displaying the number of items in the current folder and available disk space.",
            category: .finder,
            riskLevel: .safe,
            requiresFinderRelaunch: true,
            testedOnVersions: ["12", "13", "14", "15"],
            commands: TweakCommands(
                read: "defaults read com.apple.finder ShowStatusBar",
                apply: "defaults write com.apple.finder ShowStatusBar -bool true",
                revert: "defaults write com.apple.finder ShowStatusBar -bool false",
                default: "false"
            )
        )
    }
    
    override func currentState() async throws -> TweakState {
        let result = try await CommandRunner.shared.executeCommand(
            "defaults read com.apple.finder ShowStatusBar",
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
            "defaults write com.apple.finder ShowStatusBar -bool true",
            timeout: 5
        )
        try await restartFinder()
    }
    
    override func revert() async throws {
        try await CommandRunner.shared.executeCommand(
            "defaults write com.apple.finder ShowStatusBar -bool false",
            timeout: 5
        )
        try await restartFinder()
    }
    
    private func restartFinder() async throws {
        try await CommandRunner.shared.executeCommand("killall Finder", timeout: 5)
    }
    
    required init(from decoder: Decoder) throws {
        try super.init(from: decoder)
    }
}

// MARK: - Show Filename Extensions

final class ShowFilenameExtensionsTweak: BaseTweak {
    init() {
        super.init(
            id: "finder.showFilenameExtensions",
            title: "Show Filename Extensions",
            subtitle: "Always display file extensions like .txt, .pdf, .jpg",
            description: "Makes Finder always show filename extensions, even for known file types. This helps identify file types more accurately.",
            category: .finder,
            riskLevel: .safe,
            requiresFinderRelaunch: false,
            testedOnVersions: ["12", "13", "14", "15"],
            commands: TweakCommands(
                read: "defaults read NSGlobalDomain AppleShowAllExtensions",
                apply: "defaults write NSGlobalDomain AppleShowAllExtensions -bool true",
                revert: "defaults write NSGlobalDomain AppleShowAllExtensions -bool false",
                default: "false"
            )
        )
    }
    
    override func currentState() async throws -> TweakState {
        let result = try await CommandRunner.shared.executeCommand(
            "defaults read NSGlobalDomain AppleShowAllExtensions",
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
            "defaults write NSGlobalDomain AppleShowAllExtensions -bool true",
            timeout: 5
        )
    }
    
    override func revert() async throws {
        try await CommandRunner.shared.executeCommand(
            "defaults write NSGlobalDomain AppleShowAllExtensions -bool false",
            timeout: 5
        )
    }
    
    required init(from decoder: Decoder) throws {
        try super.init(from: decoder)
    }
}

// MARK: - Disable Extension Change Warning

final class DisableExtensionChangeWarningTweak: BaseTweak {
    init() {
        super.init(
            id: "finder.disableExtensionWarning",
            title: "Disable Extension Change Warning",
            subtitle: "Don't warn when changing file extensions",
            description: "Disables the warning dialog that appears when you change a file's extension. Only enable this if you're confident about file extensions.",
            category: .finder,
            riskLevel: .low,
            requiresFinderRelaunch: false,
            testedOnVersions: ["12", "13", "14", "15"],
            sideEffects: ["May lead to accidentally breaking file associations"],
            commands: TweakCommands(
                read: "defaults read com.apple.finder FXEnableExtensionChangeWarning",
                apply: "defaults write com.apple.finder FXEnableExtensionChangeWarning -bool false",
                revert: "defaults write com.apple.finder FXEnableExtensionChangeWarning -bool true",
                default: "true"
            )
        )
    }
    
    override func currentState() async throws -> TweakState {
        let result = try await CommandRunner.shared.executeCommand(
            "defaults read com.apple.finder FXEnableExtensionChangeWarning",
            timeout: 5
        )
        
        // Note: This is inverted - false means warning is disabled (tweak enabled)
        if result.contains("0") || result.lowercased().contains("false") {
            return .enabled
        } else if result.contains("1") || result.lowercased().contains("true") {
            return .disabled
        }
        return .unknown
    }
    
    override func apply() async throws {
        try await CommandRunner.shared.executeCommand(
            "defaults write com.apple.finder FXEnableExtensionChangeWarning -bool false",
            timeout: 5
        )
    }
    
    override func revert() async throws {
        try await CommandRunner.shared.executeCommand(
            "defaults write com.apple.finder FXEnableExtensionChangeWarning -bool true",
            timeout: 5
        )
    }
    
    required init(from decoder: Decoder) throws {
        try super.init(from: decoder)
    }
}

// MARK: - Open Folders in Tabs Instead of New Windows

final class OpenFoldersInTabsTweak: BaseTweak {
    init() {
        super.init(
            id: "finder.openFoldersInTabs",
            title: "Open Folders in Tabs",
            subtitle: "Open new folders in tabs instead of separate windows",
            description: "When opening folders, they will open in new tabs within the same Finder window instead of creating new windows. Helps keep desktop organized.",
            category: .finder,
            riskLevel: .safe,
            requiresFinderRelaunch: false,
            macOSVersionRange: 12...99,
            testedOnVersions: ["12", "13", "14", "15"],
            commands: TweakCommands(
                read: "defaults write com.apple.finder TabbedOrWindowed -int",
                apply: "defaults write com.apple.finder TabbedOrWindowed -int 1",
                revert: "defaults write com.apple.finder TabbedOrWindowed -int 0",
                default: "0"
            )
        )
    }
    
    override func currentState() async throws -> TweakState {
        let result = try await CommandRunner.shared.executeCommand(
            "defaults read com.apple.finder TabbedOrWindowed",
            timeout: 5
        )
        
        if result.contains("1") {
            return .enabled
        } else if result.contains("0") {
            return .disabled
        }
        return .unknown
    }
    
    override func apply() async throws {
        try await CommandRunner.shared.executeCommand(
            "defaults write com.apple.finder TabbedOrWindowed -int 1",
            timeout: 5
        )
    }
    
    override func revert() async throws {
        try await CommandRunner.shared.executeCommand(
            "defaults write com.apple.finder TabbedOrWindowed -int 0",
            timeout: 5
        )
    }
    
    required init(from decoder: Decoder) throws {
        try super.init(from: decoder)
    }
}

// MARK: - Show Library Folder in Home

final class ShowLibraryFolderTweak: BaseTweak {
    init() {
        super.init(
            id: "finder.showLibraryFolder",
            title: "Show Library Folder",
            subtitle: "Make ~/Library visible in Finder",
            description: "Unhides the user Library folder, which contains application support files, preferences, and caches. Useful for advanced troubleshooting.",
            category: .finder,
            riskLevel: .low,
            requiresFinderRelaunch: false,
            testedOnVersions: ["12", "13", "14", "15"],
            sideEffects: ["May expose sensitive configuration files"],
            commands: TweakCommands(
                read: "chflags nohidden ~/Library",
                apply: "chflags nohidden ~/Library",
                revert: "chflags hidden ~/Library",
                default: "hidden"
            )
        )
    }
    
    override func currentState() async throws -> TweakState {
        let result = try await CommandRunner.shared.executeCommand(
            "ls -la ~ | grep Library",
            timeout: 5
        )
        
        if result.contains("com.apple.FinderInfo") || !result.contains(".Library") {
            return .enabled
        }
        return .disabled
    }
    
    override func apply() async throws {
        try await CommandRunner.shared.executeCommand(
            "chflags nohidden ~/Library",
            timeout: 5
        )
    }
    
    override func revert() async throws {
        try await CommandRunner.shared.executeCommand(
            "chflags hidden ~/Library",
            timeout: 5
        )
    }
    
    required init(from decoder: Decoder) throws {
        try super.init(from: decoder)
    }
}
