//
//  LogManager.swift
//  MacEnhancer
//
//  Centralized logging system for the app
//

import Foundation
import os.log

@MainActor
final class LogManager: ObservableObject {
    static let shared = LogManager()
    private let logger = Logger(subsystem: "com.macenhancer.app", category: "LogManager")
    
    @Published var entries: [LogEntry] = []
    @Published var maxEntries: Int = 1000
    
    private let fileManager = FileManager.default
    private var logsDirectory: URL {
        let appSupport = fileManager.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
        let appFolder = appSupport.appendingPathComponent("MacEnhancer", isDirectory: true)
        let logsFolder = appFolder.appendingPathComponent("Logs", isDirectory: true)
        
        try? fileManager.createDirectory(at: logsFolder, withIntermediateDirectories: true)
        return logsFolder
    }
    
    private var logsFile: URL {
        logsDirectory.appendingPathComponent("activity.log")
    }
    
    private init() {
        loadLogs()
    }
    
    // MARK: - Logging
    
    func log(
        level: LogEntry.LogLevel = .info,
        tweakID: String? = nil,
        action: String,
        message: String,
        error: String? = nil
    ) {
        let entry = LogEntry(
            level: level,
            tweakID: tweakID,
            action: action,
            message: message,
            error: error
        )
        
        entries.append(entry)
        
        // Trim if exceeds max
        if entries.count > maxEntries {
            entries.removeFirst(entries.count - maxEntries)
        }
        
        // Log to system logger
        switch level {
        case .info:
            logger.info("\(message)")
        case .warning:
            logger.warning("\(message)")
        case .error:
            logger.error("\(message)")
        case .debug:
            logger.debug("\(message)")
        }
        
        // Persist to file asynchronously
        Task.detached {
            try? self.saveLogs()
        }
    }
    
    func clearLogs() {
        entries.removeAll()
        try? fileManager.removeItem(at: logsFile)
        logger.info("Logs cleared")
    }
    
    func getLogsForTweak(tweakID: String) -> [LogEntry] {
        entries.filter { $0.tweakID == tweakID }
    }
    
    func getErrors() -> [LogEntry] {
        entries.filter { $0.level == .error }
    }
    
    func getWarnings() -> [LogEntry] {
        entries.filter { $0.level == .warning }
    }
    
    // MARK: - Export
    
    func exportLogs() -> String {
        var output = "MacEnhancer Activity Log\n"
        output += "Generated: \(ISO8601DateFormatter().string(from: Date()))\n"
        output += String(repeating: "=", count: 50) + "\n\n"
        
        for entry in entries {
            let timestamp = ISO8601DateFormatter().string(from: entry.timestamp)
            output += "[\(timestamp)] [\(entry.level.rawValue)]"
            if let tweakID = entry.tweakID {
                output += " [\(tweakID)]"
            }
            output += " \(entry.action): \(entry.message)"
            if let error = entry.error {
                output += " (Error: \(error))"
            }
            output += "\n"
        }
        
        return output
    }
    
    func exportLogsToFile() -> URL? {
        let content = exportLogs()
        
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd_HH-mm-ss"
        let filename = "MacEnhancer_Log_\(dateFormatter.string(from: Date())).txt"
        
        let exportURL = logsDirectory.appendingPathComponent(filename)
        
        do {
            try content.write(to: exportURL, atomically: true, encoding: .utf8)
            logger.info("Exported logs to: \(exportURL.path)")
            return exportURL
        } catch {
            logger.error("Failed to export logs: \(error.localizedDescription)")
            return nil
        }
    }
    
    // MARK: - Persistence
    
    private func loadLogs() {
        guard fileManager.fileExists(atPath: logsFile.path) else {
            return
        }
        
        do {
            let data = try Data(contentsOf: logsFile)
            let decoder = JSONDecoder()
            decoder.dateDecodingStrategy = .iso8601
            entries = try decoder.decode([LogEntry].self, from: data)
        } catch {
            logger.error("Failed to load logs: \(error.localizedDescription)")
            entries = []
        }
    }
    
    private func saveLogs() throws {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        encoder.outputFormatting = .prettyPrinted
        
        do {
            let data = try encoder.encode(entries)
            try data.write(to: logsFile)
        } catch {
            logger.error("Failed to save logs: \(error.localizedDescription)")
            throw error
        }
    }
    
    // MARK: - Utility
    
    var hasErrors: Bool {
        entries.contains { $0.level == .error }
    }
    
    var errorsCount: Int {
        entries.filter { $0.level == .error }.count
    }
    
    var warningsCount: Int {
        entries.filter { $0.level == .warning }.count
    }
}
