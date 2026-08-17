//
//  TweakManager.swift
//  MacEnhancer
//
//  Central manager for all tweaks, state management, and operations
//

import Foundation
import os.log
import SwiftUI

@MainActor
final class TweakManager: ObservableObject {
    static let shared = TweakManager()
    private let logger = Logger(subsystem: "com.macenhancer.app", category: "TweakManager")
    
    @Published var allTweaks: [MacTweak] = []
    @Published var filteredTweaks: [MacTweak] = []
    @Published var selectedCategory: TweakCategory = .dashboard
    @Published var searchText: String = ""
    @Published var isAdvancedMode: Bool = false
    @Published var isLoading: Bool = false
    @Published var appliedTweaksCount: Int = 0
    
    private var backupManager: BackupManager { BackupManager.shared }
    private var logManager: LogManager { LogManager.shared }
    
    private init() {
        registerAllTweaks()
    }
    
    // MARK: - Tweak Registration
    
    func registerAllTweaks() {
        var tweaks: [MacTweak] = []
        
        // Finder Tweaks
        tweaks.append(ShowHiddenFilesTweak())
        tweaks.append(ShowPathBarTweak())
        tweaks.append(ShowStatusBarTweak())
        tweaks.append(ShowFilenameExtensionsTweak())
        tweaks.append(DisableExtensionChangeWarningTweak())
        tweaks.append(OpenFoldersInTabsTweak())
        tweaks.append(ShowLibraryFolderTweak())
        
        // Dock Tweaks
        tweaks.append(AutoHideDockTweak())
        tweaks.append(ReduceDockDelayTweak())
        tweaks.append(DockMagnificationTweak())
        tweaks.append(MinimizeIntoIconTweak())
        tweaks.append(ShowRecentAppsTweak())
        tweaks.append(AutoRearrangeSpacesTweak())
        tweaks.append(GroupWindowsByAppTweak())
        
        // Screenshot Tweaks
        tweaks.append(DisableScreenshotThumbnailTweak())
        tweaks.append(DisableScreenshotShadowTweak())
        tweaks.append(ScreenshotFormatTweak(format: .png))
        tweaks.append(ScreenshotFormatTweak(format: .jpg))
        tweaks.append(ScreenshotFormatTweak(format: .pdf))
        
        // Add more categories as implemented
        
        self.allTweaks = tweaks
        filterTweaks()
        
        logger.info("Registered \(tweaks.count) tweaks")
    }
    
    // MARK: - Filtering
    
    func filterTweaks() {
        var result = allTweaks
        
        // Filter by category
        if selectedCategory != .dashboard {
            result = result.filter { $0.category == selectedCategory }
        }
        
        // Filter by search text
        if !searchText.isEmpty {
            let query = searchText.lowercased()
            result = result.filter { tweak in
                tweak.title.lowercased().contains(query) ||
                tweak.subtitle.lowercased().contains(query) ||
                tweak.description.lowercased().contains(query)
            }
        }
        
        // Filter by advanced mode
        if !isAdvancedMode {
            result = result.filter { $0.riskLevel != .advanced }
        }
        
        // Filter by system compatibility
        result = result.filter { $0.supportedOnCurrentSystem }
        
        self.filteredTweaks = result
    }
    
    // MARK: - State Refresh
    
    func refreshAllTweaks() async {
        isLoading = true
        
        await withTaskGroup(of: Void.self) { group in
            for tweak in allTweaks {
                group.addTask { [weak tweak] in
                    guard let tweak = tweak else { return }
                    do {
                        let state = try await tweak.currentState()
                        await MainActor.run {
                            tweak.objectWillSend.send()
                        }
                    } catch {
                        self.logger.warning("Failed to get state for \(tweak.id): \(error.localizedDescription)")
                    }
                }
            }
        }
        
        updateAppliedCount()
        isLoading = false
    }
    
    func refreshTweak(_ tweak: MacTweak) async {
        do {
            let state = try await tweak.currentState()
            await MainActor.run {
                tweak.objectWillSend.send()
            }
            updateAppliedCount()
        } catch {
            logger.error("Failed to refresh tweak \(tweak.id): \(error.localizedDescription)")
            throw error
        }
    }
    
    // MARK: - Apply/Revert Operations
    
    func applyTweak(_ tweak: MacTweak) async throws {
        // Create backup before applying
        let currentState = try await tweak.currentState()
        try await backupManager.createBackup(for: tweak, currentValue: String(describing: currentState))
        
        do {
            try await tweak.apply()
            
            // Log the action
            logManager.log(
                level: .info,
                tweakID: tweak.id,
                action: "Applied",
                message: "Successfully applied tweak: \(tweak.title)"
            )
            
            // Refresh state
            await refreshTweak(tweak)
            
            NotificationCenter.default.post(name: .tweakApplied, object: tweak)
        } catch {
            logManager.log(
                level: .error,
                tweakID: tweak.id,
                action: "Apply Failed",
                message: "Failed to apply tweak: \(tweak.title)",
                error: error.localizedDescription
            )
            throw error
        }
    }
    
    func revertTweak(_ tweak: MacTweak) async throws {
        do {
            try await tweak.revert()
            
            // Log the action
            logManager.log(
                level: .info,
                tweakID: tweak.id,
                action: "Reverted",
                message: "Successfully reverted tweak: \(tweak.title)"
            )
            
            // Refresh state
            await refreshTweak(tweak)
            
            NotificationCenter.default.post(name: .tweakReverted, object: tweak)
        } catch {
            logManager.log(
                level: .error,
                tweakID: tweak.id,
                action: "Revert Failed",
                message: "Failed to revert tweak: \(tweak.title)",
                error: error.localizedDescription
            )
            throw error
        }
    }
    
    func toggleTweak(_ tweak: MacTweak) async throws {
        let state = try await tweak.currentState()
        
        if state.isActive {
            try await revertTweak(tweak)
        } else {
            try await applyTweak(tweak)
        }
    }
    
    // MARK: - Bulk Operations
    
    func undoAllChanges() async throws {
        var errors: [Error] = []
        
        for tweak in allTweaks {
            do {
                let state = try await tweak.currentState()
                if state.isActive {
                    try await revertTweak(tweak)
                }
            } catch {
                errors.append(error)
                logger.error("Failed to revert tweak \(tweak.id): \(error.localizedDescription)")
            }
        }
        
        if !errors.isEmpty {
            throw NSError(domain: "MacEnhancer", code: 1,
                         userInfo: [NSLocalizedDescriptionKey: "Some tweaks could not be reverted. Check logs for details."])
        }
    }
    
    func applyProfile(_ profile: UserProfile) async throws {
        // Create full backup before applying profile
        try await backupManager.createFullSnapshot()
        
        var successCount = 0
        var failureCount = 0
        
        for tweakID in profile.includedTweakIDs {
            guard let tweak = allTweaks.first(where: { $0.id == tweakID }) else {
                continue
            }
            
            do {
                try await applyTweak(tweak)
                successCount += 1
            } catch {
                failureCount += 1
                logger.error("Failed to apply tweak \(tweakID) from profile: \(error.localizedDescription)")
            }
        }
        
        logManager.log(
            level: .info,
            tweakID: nil,
            action: "Profile Applied",
            message: "Profile '\(profile.name)' applied: \(successCount) successful, \(failureCount) failed"
        )
    }
    
    // MARK: - Count Updates
    
    private func updateAppliedCount() {
        var count = 0
        for tweak in allTweaks {
            // We can't easily check state here without async, so we estimate
            // In a real implementation, we'd track this differently
            count += 1
        }
        appliedTweaksCount = count
    }
    
    // MARK: - Safe Mode
    
    func enableSafeMode() {
        isAdvancedMode = false
        filterTweaks()
    }
    
    func enableAdvancedMode() {
        isAdvancedMode = true
        filterTweaks()
    }
    
    // MARK: - Export/Import
    
    func exportSettings() -> Data? {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        
        // Create a snapshot of current settings
        let snapshot: [String: Any] = [:] // Would contain actual state
        
        do {
            let data = try encoder.encode(snapshot)
            return data
        } catch {
            logger.error("Failed to export settings: \(error.localizedDescription)")
            return nil
        }
    }
    
    func importSettings(from data: Data) throws {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        
        // Parse and apply imported settings
        // This would need careful validation
    }
}

// MARK: - Published Protocol Extension

extension MacTweak where Self: ObservableObject {
    var objectWillSend: ObservableObjectPublisher {
        self.objectWillChange
    }
}
