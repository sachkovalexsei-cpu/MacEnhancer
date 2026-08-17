//
//  Models.swift
//  MacEnhancer
//
//  Core data models for tweaks, categories, and states
//

import Foundation

// MARK: - Risk Level

enum RiskLevel: String, CaseIterable, Codable {
    case safe = "Safe"
    case low = "Low Risk"
    case moderate = "Moderate"
    case advanced = "Advanced"
    
    var color: String {
        switch self {
        case .safe: return "green"
        case .low: return "blue"
        case .moderate: return "orange"
        case .advanced: return "red"
        }
    }
    
    var icon: String {
        switch self {
        case .safe: return "checkmark.shield.fill"
        case .low: return "info.circle.fill"
        case .moderate: return "exclamationmark.triangle.fill"
        case .advanced: return "xmark.octagon.fill"
        }
    }
    
    var description: String {
        switch self {
        case .safe:
            return "Completely safe. No risk of system issues. Reversible."
        case .low:
            return "Low risk. Minor changes that are easily reversible."
        case .moderate:
            return "Moderate risk. May require restart or logout. Test carefully."
        case .advanced:
            return "Advanced users only. Requires explicit confirmation. Backup recommended."
        }
    }
}

// MARK: - Tweak State

enum TweakState: Equatable, Codable {
    case enabled
    case disabled
    case unknown
    case unsupported(String) // Reason why unsupported
    
    var isActive: Bool {
        if case .enabled = self { return true }
        return false
    }
}

// MARK: - Tweak Category

enum TweakCategory: String, CaseIterable, Identifiable, Codable {
    case dashboard = "Dashboard"
    case finder = "Finder"
    case dock = "Dock & Mission Control"
    case screenshots = "Screenshots"
    case keyboard = "Keyboard"
    case trackpad = "Trackpad & Mouse"
    case accessibility = "Accessibility"
    case windows = "Window Management"
    case battery = "Battery & Energy"
    case storage = "Storage"
    case spotlight = "Spotlight"
    case network = "Network"
    case advanced = "Advanced Preferences"
    case backup = "Backup & Restore"
    case logs = "Logs"
    case troubleshooting = "Troubleshooting"
    case settings = "Settings"
    
    var id: String { rawValue }
    
    var icon: String {
        switch self {
        case .dashboard: return "gauge"
        case .finder: return "folder"
        case .dock: return "dock.rectangle"
        case .screenshots: return "camera"
        case .keyboard: return "keyboard"
        case .trackpad: return "trackpad.2"
        case .accessibility: return "accessibility"
        case .windows: return "macwindow"
        case .battery: return "battery.100"
        case .storage: return "externaldrive"
        case .spotlight: return "magnifyingglass"
        case .network: return "wifi"
        case .advanced: return "gearshape.2"
        case .backup: return "clock.arrow.circlepath"
        case .logs: return "list.bullet.rectangle"
        case .troubleshooting: return "wrench.and.screwdriver"
        case .settings: return "gear"
        }
    }
}

// MARK: - Tweak Protocol

protocol MacTweak: Identifiable, ObservableObject, Codable {
    var id: String { get }
    var title: String { get }
    var subtitle: String { get }
    var description: String { get }
    var category: TweakCategory { get }
    var riskLevel: RiskLevel { get }
    var requiresAdmin: Bool { get }
    var requiresLogout: Bool { get }
    var requiresRestart: Bool { get }
    var requiresFinderRelaunch: Bool { get }
    var isReversible: Bool { get }
    var supportedOnCurrentSystem: Bool { get }
    var unsupportedReason: String? { get }
    var macOSVersionRange: ClosedRange<Int>? { get }
    var testedOnVersions: [String] { get }
    var sideEffects: [String] { get }
    var commands: TweakCommands { get }
    
    func currentState() async throws -> TweakState
    func apply() async throws
    func revert() async throws
    func showCommandPreview() -> String
}

// MARK: - Tweak Commands

struct TweakCommands: Codable {
    let readCommand: String?
    let applyCommand: String?
    let revertCommand: String?
    let defaultValue: String?
    
    init(read: String? = nil, apply: String? = nil, revert: String? = nil, default: String? = nil) {
        self.readCommand = read
        self.applyCommand = apply
        self.revertCommand = revert
        self.defaultValue = `default`
    }
}

// MARK: - Base Tweak Implementation

class BaseTweak: MacTweak, ObservableObject {
    let id: String
    let title: String
    let subtitle: String
    let description: String
    let category: TweakCategory
    let riskLevel: RiskLevel
    let requiresAdmin: Bool
    let requiresLogout: Bool
    let requiresRestart: Bool
    let requiresFinderRelaunch: Bool
    let isReversible: Bool
    let macOSVersionRange: ClosedRange<Int>?
    let testedOnVersions: [String]
    let sideEffects: [String]
    let commands: TweakCommands
    
    @Published var state: TweakState = .unknown
    
    enum CodingKeys: CodingKey {
        case id, title, subtitle, description, category, riskLevel
        case requiresAdmin, requiresLogout, requiresRestart, requiresFinderRelaunch
        case isReversible, macOSVersionRange, testedOnVersions, sideEffects, commands
    }
    
    required init(
        id: String,
        title: String,
        subtitle: String = "",
        description: String = "",
        category: TweakCategory,
        riskLevel: RiskLevel = .safe,
        requiresAdmin: Bool = false,
        requiresLogout: Bool = false,
        requiresRestart: Bool = false,
        requiresFinderRelaunch: Bool = false,
        isReversible: Bool = true,
        macOSVersionRange: ClosedRange<Int>? = nil,
        testedOnVersions: [String] = [],
        sideEffects: [String] = [],
        commands: TweakCommands
    ) {
        self.id = id
        self.title = title
        self.subtitle = subtitle
        self.description = description
        self.category = category
        self.riskLevel = riskLevel
        self.requiresAdmin = requiresAdmin
        self.requiresLogout = requiresLogout
        self.requiresRestart = requiresRestart
        self.requiresFinderRelaunch = requiresFinderRelaunch
        self.isReversible = isReversible
        self.macOSVersionRange = macOSVersionRange
        self.testedOnVersions = testedOnVersions
        self.sideEffects = sideEffects
        self.commands = commands
    }
    
    var supportedOnCurrentSystem: Bool {
        guard let range = macOSVersionRange else { return true }
        let currentVersion = ProcessInfo.processInfo.operatingSystemVersion.majorVersion
        return range.contains(currentVersion)
    }
    
    var unsupportedReason: String? {
        if !supportedOnCurrentSystem {
            if let range = macOSVersionRange {
                return "Not supported on this macOS version. Requires macOS \(range.lowerBound)-\(range.upperBound)."
            }
        }
        return nil
    }
    
    func currentState() async throws -> TweakState {
        // Override in subclasses
        return .unknown
    }
    
    func apply() async throws {
        // Override in subclasses
    }
    
    func revert() async throws {
        // Override in subclasses
    }
    
    func showCommandPreview() -> String {
        var preview = ""
        if let apply = commands.applyCommand {
            preview += "Apply:\n\(apply)\n\n"
        }
        if let revert = commands.revertCommand {
            preview += "Revert:\n\(revert)"
        }
        return preview.isEmpty ? "No command preview available" : preview
    }
    
    // MARK: - Codable Conformance
    
    required init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(String.self, forKey: .id)
        title = try container.decode(String.self, forKey: .title)
        subtitle = try container.decode(String.self, forKey: .subtitle)
        description = try container.decode(String.self, forKey: .description)
        category = try container.decode(TweakCategory.self, forKey: .category)
        riskLevel = try container.decode(RiskLevel.self, forKey: .riskLevel)
        requiresAdmin = try container.decode(Bool.self, forKey: .requiresAdmin)
        requiresLogout = try container.decode(Bool.self, forKey: .requiresLogout)
        requiresRestart = try container.decode(Bool.self, forKey: .requiresRestart)
        requiresFinderRelaunch = try container.decode(Bool.self, forKey: .requiresFinderRelaunch)
        isReversible = try container.decode(Bool.self, forKey: .isReversible)
        macOSVersionRange = try container.decodeIfPresent(ClosedRange<Int>.self, forKey: .macOSVersionRange)
        testedOnVersions = try container.decode([String].self, forKey: .testedOnVersions)
        sideEffects = try container.decode([String].self, forKey: .sideEffects)
        commands = try container.decode(TweakCommands.self, forKey: .commands)
        _state = Published(initialValue: .unknown)
    }
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encode(title, forKey: .title)
        try container.encode(subtitle, forKey: .subtitle)
        try container.encode(description, forKey: .description)
        try container.encode(category, forKey: .category)
        try container.encode(riskLevel, forKey: .riskLevel)
        try container.encode(requiresAdmin, forKey: .requiresAdmin)
        try container.encode(requiresLogout, forKey: .requiresLogout)
        try container.encode(requiresRestart, forKey: .requiresRestart)
        try container.encode(requiresFinderRelaunch, forKey: .requiresFinderRelaunch)
        try container.encode(isReversible, forKey: .isReversible)
        try container.encodeIfPresent(macOSVersionRange, forKey: .macOSVersionRange)
        try container.encode(testedOnVersions, forKey: .testedOnVersions)
        try container.encode(sideEffects, forKey: .sideEffects)
        try container.encode(commands, forKey: .commands)
    }
}

// MARK: - User Profile

struct UserProfile: Identifiable, Codable {
    let id: UUID
    let name: String
    let userType: UserType
    let includedTweakIDs: [String]
    let excludedTweakIDs: [String]
    let createdAt: Date
    
    enum UserType: String, Codable {
        case casual = "Casual User"
        case student = "Student"
        case designer = "Designer"
        case developer = "Developer"
        case powerUser = "Power User"
    }
    
    init(
        id: UUID = UUID(),
        name: String,
        userType: UserType,
        includedTweakIDs: [String] = [],
        excludedTweakIDs: [String] = []
    ) {
        self.id = id
        self.name = name
        self.userType = userType
        self.includedTweakIDs = includedTweakIDs
        self.excludedTweakIDs = excludedTweakIDs
        self.createdAt = Date()
    }
}

// MARK: - Backup Entry

struct BackupEntry: Identifiable, Codable {
    let id: UUID
    let tweakID: String
    let tweakTitle: String
    let previousValue: String?
    let newValue: String?
    let commandUsed: String?
    let timestamp: Date
    let macOSVersion: String
    let appVersion: String
    let status: BackupStatus
    
    enum BackupStatus: String, Codable {
        case success
        case failed
        case pending
    }
    
    init(
        id: UUID = UUID(),
        tweakID: String,
        tweakTitle: String,
        previousValue: String?,
        newValue: String?,
        commandUsed: String?,
        macOSVersion: String,
        appVersion: String,
        status: BackupStatus = .success
    ) {
        self.id = id
        self.tweakID = tweakID
        self.tweakTitle = tweakTitle
        self.previousValue = previousValue
        self.newValue = newValue
        self.commandUsed = commandUsed
        self.timestamp = Date()
        self.macOSVersion = macOSVersion
        self.appVersion = appVersion
        self.status = status
    }
}

// MARK: - Log Entry

struct LogEntry: Identifiable, Codable {
    let id: UUID
    let timestamp: Date
    let level: LogLevel
    let tweakID: String?
    let action: String
    let message: String
    let error: String?
    
    enum LogLevel: String, Codable, CaseIterable {
        case info = "Info"
        case warning = "Warning"
        case error = "Error"
        case debug = "Debug"
        
        var color: String {
            switch self {
            case .info: return "blue"
            case .warning: return "orange"
            case .error: return "red"
            case .debug: return "gray"
            }
        }
    }
    
    init(
        id: UUID = UUID(),
        level: LogLevel,
        tweakID: String? = nil,
        action: String,
        message: String,
        error: String? = nil
    ) {
        self.id = id
        self.timestamp = Date()
        self.level = level
        self.tweakID = tweakID
        self.action = action
        self.message = message
        self.error = error
    }
}
