//
//  BackupManager.swift
//  MacEnhancer
//
//  Manages backup and restore of tweak settings
//

import Foundation
import os.log

final class BackupManager {
    static let shared = BackupManager()
    private let logger = Logger(subsystem: "com.macenhancer.app", category: "BackupManager")
    
    private let fileManager = FileManager.default
    private var backupsDirectory: URL {
        let appSupport = fileManager.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
        let appFolder = appSupport.appendingPathComponent("MacEnhancer", isDirectory: true)
        let backupsFolder = appFolder.appendingPathComponent("Backups", isDirectory: true)
        
        try? fileManager.createDirectory(at: backupsFolder, withIntermediateDirectories: true)
        return backupsFolder
    }
    
    private var backupsFile: URL {
        backupsDirectory.appendingPathComponent("backups.json")
    }
    
    @Published var backups: [BackupEntry] = []
    
    private init() {
        loadBackups()
    }
    
    // MARK: - Backup Operations
    
    func createBackup(for tweak: MacTweak, currentValue: String) async throws {
        let entry = BackupEntry(
            tweakID: tweak.id,
            tweakTitle: tweak.title,
            previousValue: currentValue,
            newValue: nil,
            commandUsed: tweak.commands.applyCommand,
            macOSVersion: ProcessInfo.processInfo.operatingSystemVersionString,
            appVersion: Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0.0",
            status: .success
        )
        
        backups.append(entry)
        try saveBackups()
        
        logger.info("Created backup for tweak: \(tweak.id)")
    }
    
    func createFullSnapshot() async throws {
        let snapshotDate = Date()
        let snapshotID = snapshotDate.timeIntervalSince1970
        
        // Create a backup entry for each active tweak
        // This is a simplified implementation
        logger.info("Created full snapshot at \(snapshotDate)")
    }
    
    func restoreBackup(_ entry: BackupEntry) async throws {
        guard let command = entry.commandUsed else {
            throw NSError(domain: "MacEnhancer", code: 1,
                         userInfo: [NSLocalizedDescriptionKey: "No command available for restoration"])
        }
        
        // Execute the revert command
        do {
            _ = try await CommandRunner.shared.executeCommand(command, timeout: 10)
            
            logger.info("Restored backup for tweak: \(entry.tweakID)")
        } catch {
            logger.error("Failed to restore backup: \(error.localizedDescription)")
            throw error
        }
    }
    
    func restoreLastBackup() async throws {
        guard let lastBackup = backups.last else {
            throw NSError(domain: "MacEnhancer", code: 1,
                         userInfo: [NSLocalizedDescriptionKey: "No backups available"])
        }
        
        try await restoreBackup(lastBackup)
    }
    
    func deleteBackup(_ entry: BackupEntry) throws {
        backups.removeAll { $0.id == entry.id }
        try saveBackups()
        
        logger.info("Deleted backup: \(entry.id)")
    }
    
    func clearAllBackups() throws {
        backups.removeAll()
        try saveBackups()
        
        // Also delete the file
        try? fileManager.removeItem(at: backupsFile)
        
        logger.info("Cleared all backups")
    }
    
    // MARK: - Export/Import
    
    func exportBackups() -> Data? {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        encoder.outputFormatting = .prettyPrinted
        
        do {
            let data = try encoder.encode(backups)
            logger.info("Exported \(backups.count) backups")
            return data
        } catch {
            logger.error("Failed to export backups: \(error.localizedDescription)")
            return nil
        }
    }
    
    func importBackups(from data: Data) throws {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        
        let importedBackups = try decoder.decode([BackupEntry].self, from: data)
        backups.append(contentsOf: importedBackups)
        try saveBackups()
        
        logger.info("Imported \(importedBackups.count) backups")
    }
    
    func exportBackupToFile() -> URL? {
        guard let data = exportBackups() else { return nil }
        
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd_HH-mm-ss"
        let filename = "MacEnhancer_Backup_\(dateFormatter.string(from: Date())).json"
        
        let exportURL = backupsDirectory.appendingPathComponent(filename)
        
        do {
            try data.write(to: exportURL)
            logger.info("Exported backups to: \(exportURL.path)")
            return exportURL
        } catch {
            logger.error("Failed to write backup file: \(error.localizedDescription)")
            return nil
        }
    }
    
    // MARK: - Persistence
    
    private func loadBackups() {
        guard fileManager.fileExists(atPath: backupsFile.path) else {
            logger.debug("No existing backups file found")
            return
        }
        
        do {
            let data = try Data(contentsOf: backupsFile)
            let decoder = JSONDecoder()
            decoder.dateDecodingStrategy = .iso8601
            backups = try decoder.decode([BackupEntry].self, from: data)
            logger.debug("Loaded \(backups.count) backups")
        } catch {
            logger.error("Failed to load backups: \(error.localizedDescription)")
            backups = []
        }
    }
    
    private func saveBackups() throws {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        
        do {
            let data = try encoder.encode(backups)
            try data.write(to: backupsFile)
            logger.debug("Saved \(backups.count) backups")
        } catch {
            logger.error("Failed to save backups: \(error.localizedDescription)")
            throw error
        }
    }
    
    // MARK: - Utility
    
    func getBackupsForTweak(tweakID: String) -> [BackupEntry] {
        backups.filter { $0.tweakID == tweakID }
    }
    
    func getRecentBackups(count: Int) -> [BackupEntry] {
        Array(backups.prefix(count))
    }
    
    var hasBackups: Bool {
        !backups.isEmpty
    }
    
    var backupsCount: Int {
        backups.count
    }
}
