//
//  ScreenshotTweaks.swift
//  MacEnhancer
//
//  Implementation of screenshot and screen capture tweaks
//

import Foundation
import AppKit

// MARK: - Change Screenshot Save Location

final class ScreenshotLocationTweak: BaseTweak {
    private let customLocation: String?
    
    init(customLocation: String? = nil) {
        self.customLocation = customLocation
        let locationDesc = customLocation != nil ? "Custom folder" : "Desktop (Default)"
        
        super.init(
            id: "screenshot.location",
            title: "Screenshot Save Location",
            subtitle: "Change where screenshots are saved",
            description: "Choose a custom folder for saving screenshots instead of the default Desktop location. Helps keep Desktop organized.",
            category: .screenshots,
            riskLevel: .safe,
            requiresFinderRelaunch: false,
            testedOnVersions: ["12", "13", "14", "15"],
            commands: TweakCommands(
                read: "defaults read com.apple.screencapture location",
                apply: customLocation != nil ? "defaults write com.apple.screencapture location \"\(customLocation!)\"" : nil,
                revert: "defaults write com.apple.screencapture location ~/Desktop",
                default: "~/Desktop"
            )
        )
    }
    
    override func currentState() async throws -> TweakState {
        let result = try await CommandRunner.shared.executeCommand(
            "defaults read com.apple.screencapture location",
            timeout: 5
        )
        
        let trimmed = result.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty || trimmed.hasSuffix("Desktop") {
            return .disabled
        } else {
            return .enabled
        }
    }
    
    override func apply() async throws {
        guard let location = customLocation else {
            throw NSError(domain: "MacEnhancer", code: 1, 
                         userInfo: [NSLocalizedDescriptionKey: "No custom location specified"])
        }
        
        try await CommandRunner.shared.executeCommand(
            "defaults write com.apple.screencapture location \"\(location)\"",
            timeout: 5
        )
        try await restartSystemUIServer()
    }
    
    override func revert() async throws {
        try await CommandRunner.shared.executeCommand(
            "defaults write com.apple.screencapture location ~/Desktop",
            timeout: 5
        )
        try await restartSystemUIServer()
    }
    
    private func restartSystemUIServer() async throws {
        try await CommandRunner.shared.executeCommand("killall SystemUIServer", timeout: 5)
    }
    
    required init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        customLocation = try container.decodeIfPresent(String.self, forKey: .customLocation)
        try super.init(from: decoder)
    }
    
    enum AdditionalCodingKeys: CodingKey {
        case customLocation
    }
}

// MARK: - Change Screenshot Format

final class ScreenshotFormatTweak: BaseTweak {
    let format: ScreenshotFormat
    
    enum ScreenshotFormat: String, Codable, CaseIterable {
        case png = "png"
        case jpg = "jpg"
        case pdf = "pdf"
        case tiff = "tiff"
        case bmp = "bmp"
        
        var displayName: String {
            rawValue.uppercased()
        }
    }
    
    init(format: ScreenshotFormat = .png) {
        self.format = format
        
        super.init(
            id: "screenshot.format.\(format.rawValue)",
            title: "Screenshot Format: \(format.displayName)",
            subtitle: "Save screenshots as \(format.rawValue.uppercased()) files",
            description: "Changes the default file format for screenshots. PNG is recommended for quality and compatibility. JPG creates smaller files but with compression artifacts.",
            category: .screenshots,
            riskLevel: .safe,
            requiresFinderRelaunch: false,
            testedOnVersions: ["12", "13", "14", "15"],
            sideEffects: format == .jpg ? ["JPG compression may reduce image quality"] : [],
            commands: TweakCommands(
                read: "defaults read com.apple.screencapture type",
                apply: "defaults write com.apple.screencapture type \(format.rawValue)",
                revert: "defaults write com.apple.screencapture type png",
                default: "png"
            )
        )
    }
    
    override func currentState() async throws -> TweakState {
        let result = try await CommandRunner.shared.executeCommand(
            "defaults read com.apple.screencapture type",
            timeout: 5
        )
        
        let trimmed = result.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        if trimmed == format.rawValue.lowercased() {
            return .enabled
        } else if trimmed == "png" {
            return .disabled
        }
        return .unknown
    }
    
    override func apply() async throws {
        try await CommandRunner.shared.executeCommand(
            "defaults write com.apple.screencapture type \(format.rawValue)",
            timeout: 5
        )
        try await restartSystemUIServer()
    }
    
    override func revert() async throws {
        try await CommandRunner.shared.executeCommand(
            "defaults write com.apple.screencapture type png",
            timeout: 5
        )
        try await restartSystemUIServer()
    }
    
    private func restartSystemUIServer() async throws {
        try await CommandRunner.shared.executeCommand("killall SystemUIServer", timeout: 5)
    }
    
    required init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        format = try container.decode(ScreenshotFormat.self, forKey: .format)
        try super.init(from: decoder)
    }
    
    enum AdditionalCodingKeys: CodingKey {
        case format
    }
}

// MARK: - Disable Screenshot Thumbnail

final class DisableScreenshotThumbnailTweak: BaseTweak {
    init() {
        super.init(
            id: "screenshot.disableThumbnail",
            title: "Disable Screenshot Thumbnail",
            subtitle: "Skip the floating thumbnail preview",
            description: "Disables the floating thumbnail that appears after taking a screenshot. Screenshots will be saved directly without the preview popup.",
            category: .screenshots,
            riskLevel: .safe,
            requiresFinderRelaunch: false,
            macOSVersionRange: 12...99, // Introduced in macOS Mojave
            testedOnVersions: ["12", "13", "14", "15"],
            sideEffects: ["Won't see quick preview before saving"],
            commands: TweakCommands(
                read: "defaults read com.apple.screencapture show-thumbnail",
                apply: "defaults write com.apple.screencapture show-thumbnail -bool false",
                revert: "defaults write com.apple.screencapture show-thumbnail -bool true",
                default: "true"
            )
        )
    }
    
    override func currentState() async throws -> TweakState {
        let result = try await CommandRunner.shared.executeCommand(
            "defaults read com.apple.screencapture show-thumbnail",
            timeout: 5
        )
        
        if result.contains("0") || result.lowercased().contains("false") {
            return .enabled
        } else if result.contains("1") || result.lowercased().contains("true") {
            return .disabled
        }
        return .unknown
    }
    
    override func apply() async throws {
        try await CommandRunner.shared.executeCommand(
            "defaults write com.apple.screencapture show-thumbnail -bool false",
            timeout: 5
        )
        try await restartSystemUIServer()
    }
    
    override func revert() async throws {
        try await CommandRunner.shared.executeCommand(
            "defaults write com.apple.screencapture show-thumbnail -bool true",
            timeout: 5
        )
        try await restartSystemUIServer()
    }
    
    private func restartSystemUIServer() async throws {
        try await CommandRunner.shared.executeCommand("killall SystemUIServer", timeout: 5)
    }
    
    required init(from decoder: Decoder) throws {
        try super.init(from: decoder)
    }
}

// MARK: - Include Cursor in Screenshots

final class IncludeCursorInScreensshotsTweak: BaseTweak {
    init() {
        super.init(
            id: "screenshot.includeCursor",
            title: "Include Cursor in Screenshots",
            subtitle: "Show mouse pointer in captured images",
            description: "Includes the mouse cursor in screenshot captures. Useful for tutorials and documentation. May clutter screenshots for other uses.",
            category: .screenshots,
            riskLevel: .safe,
            requiresFinderRelaunch: false,
            testedOnVersions: ["12", "13", "14", "15"],
            commands: TweakCommands(
                read: "defaults read com.apple.screencapture disable-shadow",
                apply: "defaults write com.apple.screencapture disable-shadow -bool false",
                revert: "defaults write com.apple.screencapture disable-shadow -bool true",
                default: "true (cursor typically not included by default)"
            )
        )
    }
    
    // Note: macOS doesn't have a direct defaults key for cursor inclusion
    // This is controlled by the screenshot UI (Cmd+Shift+5)
    // We provide this as informational only
    
    override func currentState() async throws -> TweakState {
        return .unknown
    }
    
    override func apply() async throws {
        // This tweak is informational - actual setting is in screenshot UI
        throw NSError(domain: "MacEnhancer", code: 1,
                     userInfo: [NSLocalizedDescriptionKey: "This setting must be changed in the screenshot utility (Cmd+Shift+5)"])
    }
    
    override func revert() async throws {
        throw NSError(domain: "MacEnhancer", code: 1,
                     userInfo: [NSLocalizedDescriptionKey: "This setting must be changed in the screenshot utility (Cmd+Shift+5)"])
    }
    
    required init(from decoder: Decoder) throws {
        try super.init(from: decoder)
    }
}

// MARK: - Disable Screenshot Shadow

final class DisableScreenshotShadowTweak: BaseTweak {
    init() {
        super.init(
            id: "screenshot.disableShadow",
            title: "Disable Screenshot Shadow",
            subtitle: "Remove drop shadow from window screenshots",
            description: "Removes the drop shadow effect from window screenshots (taken with Cmd+Shift+4 then Space). Creates cleaner images for documentation.",
            category: .screenshots,
            riskLevel: .safe,
            requiresFinderRelaunch: false,
            testedOnVersions: ["12", "13", "14", "15"],
            commands: TweakCommands(
                read: "defaults read com.apple.screencapture disable-shadow",
                apply: "defaults write com.apple.screencapture disable-shadow -bool true",
                revert: "defaults write com.apple.screencapture disable-shadow -bool false",
                default: "false"
            )
        )
    }
    
    override func currentState() async throws -> TweakState {
        let result = try await CommandRunner.shared.executeCommand(
            "defaults read com.apple.screencapture disable-shadow",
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
            "defaults write com.apple.screencapture disable-shadow -bool true",
            timeout: 5
        )
        try await restartSystemUIServer()
    }
    
    override func revert() async throws {
        try await CommandRunner.shared.executeCommand(
            "defaults write com.apple.screencapture disable-shadow -bool false",
            timeout: 5
        )
        try await restartSystemUIServer()
    }
    
    private func restartSystemUIServer() async throws {
        try await CommandRunner.shared.executeCommand("killall SystemUIServer", timeout: 5)
    }
    
    required init(from decoder: Decoder) throws {
        try super.init(from: decoder)
    }
}

// MARK: - Set Screenshot Filename Prefix

final class ScreenshotPrefixTweak: BaseTweak {
    let prefix: String
    
    init(prefix: String = "Screen Shot") {
        self.prefix = prefix
        
        super.init(
            id: "screenshot.prefix",
            title: "Screenshot Filename Prefix",
            subtitle: "Custom prefix for screenshot filenames",
            description: "Changes the prefix used in screenshot filenames. Default is 'Screen Shot'. Useful for organizing screenshots from different projects or contexts.",
            category: .screenshots,
            riskLevel: .safe,
            requiresFinderRelaunch: false,
            testedOnVersions: ["12", "13", "14", "15"],
            commands: TweakCommands(
                read: "defaults read com.apple.screencapture name",
                apply: "defaults write com.apple.screencapture name \"\(prefix)\"",
                revert: "defaults write com.apple.screencapture name \"Screen Shot\"",
                default: "Screen Shot"
            )
        )
    }
    
    override func currentState() async throws -> TweakState {
        let result = try await CommandRunner.shared.executeCommand(
            "defaults read com.apple.screencapture name",
            timeout: 5
        )
        
        let trimmed = result.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed == prefix {
            return .enabled
        } else if trimmed == "Screen Shot" || trimmed.isEmpty {
            return .disabled
        }
        return .unknown
    }
    
    override func apply() async throws {
        try await CommandRunner.shared.executeCommand(
            "defaults write com.apple.screencapture name \"\(prefix)\"",
            timeout: 5
        )
        try await restartSystemUIServer()
    }
    
    override func revert() async throws {
        try await CommandRunner.shared.executeCommand(
            "defaults write com.apple.screencapture name \"Screen Shot\"",
            timeout: 5
        )
        try await restartSystemUIServer()
    }
    
    private func restartSystemUIServer() async throws {
        try await CommandRunner.shared.executeCommand("killall SystemUIServer", timeout: 5)
    }
    
    required init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        prefix = try container.decode(String.self, forKey: .prefix)
        try super.init(from: decoder)
    }
    
    enum AdditionalCodingKeys: CodingKey {
        case prefix
    }
}
