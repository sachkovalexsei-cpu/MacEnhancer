//
//  LogsView.swift
//  MacEnhancer
//
//  View for displaying activity logs
//

import SwiftUI

struct LogsView: View {
    @EnvironmentObject var appState: AppState
    @StateObject private var logManager = LogManager.shared
    
    @State private var selectedLevel: LogEntry.LogLevel? = nil
    
    var filteredEntries: [LogEntry] {
        if let level = selectedLevel {
            return logManager.entries.filter { $0.level == level }
        }
        return logManager.entries
    }
    
    var body: some View {
        VStack(spacing: 16) {
            // Header
            headerSection
            
            // Filter Buttons
            filterSection
            
            // Logs List
            logsList
            
            // Actions
            actionSection
        }
        .padding()
        .navigationTitle("Activity Logs")
    }
    
    // MARK: - Header Section
    
    private var headerSection: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text("Activity Logs")
                    .font(.title2)
                    .fontWeight(.bold)
                
                Text("View all actions performed by MacEnhancer")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            HStack(spacing: 16) {
                LogStatBadge(
                    count: logManager.entries.count,
                    label: "Total",
                    color: .blue
                )
                
                LogStatBadge(
                    count: logManager.errorsCount,
                    label: "Errors",
                    color: .red
                )
                
                LogStatBadge(
                    count: logManager.warningsCount,
                    label: "Warnings",
                    color: .orange
                )
            }
        }
        .padding()
        .background(Color.gray.opacity(0.1))
        .cornerRadius(12)
    }
    
    // MARK: - Filter Section
    
    private var filterSection: some View {
        HStack {
            Text("Filter:")
                .font(.subheadline)
                .foregroundColor(.secondary)
            
            FilterButton(title: "All", isSelected: selectedLevel == nil) {
                selectedLevel = nil
            }
            
            ForEach(LogEntry.LogLevel.allCases, id: \.self) { level in
                FilterButton(
                    title: level.rawValue,
                    isSelected: selectedLevel == level
                ) {
                    selectedLevel = level
                }
            }
            
            Spacer()
        }
        .padding(.horizontal)
    }
    
    // MARK: - Logs List
    
    private var logsList: some View {
        Group {
            if filteredEntries.isEmpty {
                VStack(spacing: 16) {
                    Image(systemName: "doc.text.magnifyingglass")
                        .font(.system(size: 48))
                        .foregroundColor(.gray)
                    
                    Text("No Log Entries")
                        .font(.headline)
                    
                    Text("Log entries will appear here as you use the app.")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                ScrollView {
                    VStack(alignment: .leading, spacing: 8) {
                        ForEach(filteredEntries.reversed()) { entry in
                            LogRowView(entry: entry)
                        }
                    }
                    .padding()
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.gray.opacity(0.1))
        .cornerRadius(12)
    }
    
    // MARK: - Action Section
    
    private var actionSection: some View {
        HStack {
            Spacer()
            
            Button(action: exportLogs) {
                Label("Export Logs", systemImage: "square.and.arrow.up")
            }
            .buttonStyle(.bordered)
            
            Button(action: clearLogs) {
                Label("Clear Logs", systemImage: "trash")
            }
            .buttonStyle(.bordered)
            .foregroundColor(.red)
        }
        .padding(.horizontal)
    }
    
    // MARK: - Actions
    
    private func exportLogs() {
        guard let url = logManager.exportLogsToFile() else {
            appState.showError("Failed to export logs")
            return
        }
        
        NSWorkspace.shared.selectFile(url.path, inFileViewerRootedAtPath: url.deletingLastPathComponent().path)
    }
    
    private func clearLogs() {
        appState.showConfirmation(
            title: "Clear Logs",
            message: "This will delete all log entries. This action cannot be undone."
        ) {
            logManager.clearLogs()
        }
    }
}

// MARK: - Supporting Views

struct LogStatBadge: View {
    let count: Int
    let label: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 2) {
            Text("\(count)")
                .font(.headline)
                .foregroundColor(color)
            
            Text(label)
                .font(.caption2)
                .foregroundColor(.secondary)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(color.opacity(0.1))
        .cornerRadius(8)
    }
}

struct FilterButton: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.caption)
                .fontWeight(isSelected ? .semibold : .regular)
        }
        .buttonStyle(.bordered)
        .tint(isSelected ? .blue : .secondary)
    }
}

struct LogRowView: View {
    let entry: LogEntry
    
    var body: some View {
        HStack(spacing: 12) {
            // Level Indicator
            Circle()
                .fill(colorForLevel)
                .frame(width: 10, height: 10)
            
            // Timestamp
            Text(formattedTimestamp)
                .font(.caption)
                .monospacedDigit()
                .foregroundColor(.secondary)
                .frame(width: 150, alignment: .leading)
            
            // Level Badge
            Text(entry.level.rawValue)
                .font(.caption2)
                .fontWeight(.medium)
                .padding(.horizontal, 6)
                .padding(.vertical, 2)
                .background(colorForLevel.opacity(0.2))
                .foregroundColor(colorForLevel)
                .cornerRadius(4)
                .frame(width: 70)
            
            // Action
            Text(entry.action)
                .font(.subheadline)
                .fontWeight(.medium)
                .frame(width: 120)
            
            // Message
            Text(entry.message)
                .font(.subheadline)
                .foregroundColor(.secondary)
            
            Spacer()
            
            // Tweak ID if present
            if let tweakID = entry.tweakID {
                Text(tweakID)
                    .font(.caption)
                    .foregroundColor(.blue)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Color.blue.opacity(0.1))
                    .cornerRadius(4)
            }
        }
        .padding()
        .background(Color.white.opacity(0.5))
        .cornerRadius(8)
    }
    
    private var formattedTimestamp: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MM/dd HH:mm:ss"
        return formatter.string(from: entry.timestamp)
    }
    
    private var colorForLevel: Color {
        switch entry.level {
        case .info: return .blue
        case .warning: return .orange
        case .error: return .red
        case .debug: return .gray
        }
    }
}

#Preview {
    LogsView()
        .environmentObject(AppState.shared)
        .frame(width: 800, height: 600)
}
