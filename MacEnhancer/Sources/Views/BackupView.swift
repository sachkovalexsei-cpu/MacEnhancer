//
//  BackupView.swift
//  MacEnhancer
//
//  View for backup and restore management
//

import SwiftUI

struct BackupView: View {
    @EnvironmentObject var appState: AppState
    @EnvironmentObject var tweakManager: TweakManager
    @StateObject private var backupManager = BackupManager.shared
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                // Header
                headerSection
                
                // Create Backup Button
                createBackupSection
                
                // Backups List
                backupsListSection
                
                // Export/Import
                exportImportSection
            }
            .padding()
        }
        .navigationTitle("Backup & Restore")
    }
    
    // MARK: - Header Section
    
    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Backup & Restore")
                .font(.title2)
                .fontWeight(.bold)
            
            Text("Manage backups of your applied tweaks. Backups are created automatically before changes.")
                .font(.body)
                .foregroundColor(.secondary)
            
            HStack {
                StatCard(
                    title: "Total Backups",
                    value: "\(backupManager.backups.count)",
                    icon: "clock.arrow.circlepath"
                )
                
                StatCard(
                    title: "Last Backup",
                    value: lastBackupDate,
                    icon: "calendar"
                )
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Color.gray.opacity(0.1))
        .cornerRadius(12)
    }
    
    private var lastBackupDate: String {
        guard let last = backupManager.backups.last else {
            return "No backups yet"
        }
        let formatter = DateFormatter()
        formatter.dateStyle = .short
        formatter.timeStyle = .short
        return formatter.string(from: last.timestamp)
    }
    
    // MARK: - Create Backup Section
    
    private var createBackupSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Create Full Snapshot")
                .font(.headline)
            
            Text("Create a complete backup of all current settings. Recommended before applying profiles or multiple tweaks.")
                .font(.subheadline)
                .foregroundColor(.secondary)
            
            Button(action: createFullSnapshot) {
                Label("Create Full Snapshot", systemImage: "plus.circle.fill")
            }
            .buttonStyle(.borderedProminent)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.blue.opacity(0.1))
        .cornerRadius(12)
    }
    
    // MARK: - Backups List Section
    
    private var backupsListSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Recent Backups")
                .font(.headline)
            
            if backupManager.backups.isEmpty {
                Text("No backups yet. Backups are created automatically when you apply tweaks.")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(Color.gray.opacity(0.1))
                    .cornerRadius(8)
            } else {
                ForEach(backupManager.backups.reversed()) { backup in
                    BackupRowView(backup: backup)
                }
            }
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.gray.opacity(0.1))
        .cornerRadius(12)
    }
    
    // MARK: - Export/Import Section
    
    private var exportImportSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Export & Import")
                .font(.headline)
            
            HStack(spacing: 16) {
                Button(action: exportBackups) {
                    Label("Export Backups", systemImage: "square.and.arrow.up")
                }
                .buttonStyle(.bordered)
                
                Button(action: importBackups) {
                    Label("Import Backups", systemImage: "square.and.arrow.down")
                }
                .buttonStyle(.bordered)
                
                Spacer()
                
                Button(action: clearAllBackups) {
                    Label("Clear All", systemImage: "trash")
                }
                .buttonStyle(.bordered)
                .foregroundColor(.red)
            }
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.gray.opacity(0.1))
        .cornerRadius(12)
    }
    
    // MARK: - Actions
    
    private func createFullSnapshot() {
        Task {
            do {
                try await backupManager.createFullSnapshot()
            } catch {
                appState.showError(error.localizedDescription)
            }
        }
    }
    
    private func exportBackups() {
        guard let url = backupManager.exportBackupToFile() else {
            appState.showError("Failed to export backups")
            return
        }
        
        NSWorkspace.shared.selectFile(url.path, inFileViewerRootedAtPath: url.deletingLastPathComponent().path)
    }
    
    private func importBackups() {
        let panel = NSOpenPanel()
        panel.allowedContentTypes = [.json]
        panel.allowsMultipleSelection = false
        
        panel.begin { response in
            guard response == .OK, let url = panel.url else { return }
            
            do {
                let data = try Data(contentsOf: url)
                try backupManager.importBackups(from: data)
            } catch {
                appState.showError("Failed to import backups: \(error.localizedDescription)")
            }
        }
    }
    
    private func clearAllBackups() {
        appState.showConfirmation(
            title: "Clear All Backups",
            message: "This will permanently delete all backup entries. This action cannot be undone."
        ) {
            do {
                try backupManager.clearAllBackups()
            } catch {
                appState.showError(error.localizedDescription)
            }
        }
    }
}

// MARK: - Supporting Views

struct StatCard: View {
    let title: String
    let value: String
    let icon: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Image(systemName: icon)
                    .foregroundColor(.blue)
                Text(value)
                    .font(.headline)
            }
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Color.white.opacity(0.5))
        .cornerRadius(8)
    }
}

struct BackupRowView: View {
    let backup: BackupEntry
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(backup.tweakTitle)
                    .font(.subheadline)
                
                Text(backup.tweakID)
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                Text(formattedDate)
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            StatusBadge(status: backup.status)
            
            Button(action: restoreBackup) {
                Image(systemName: "arrow.uturn.backward.circle")
                    .foregroundColor(.blue)
            }
            .help("Restore this backup")
        }
        .padding()
        .background(Color.white.opacity(0.5))
        .cornerRadius(8)
    }
    
    private var formattedDate: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter.string(from: backup.timestamp)
    }
    
    private func restoreBackup() {
        // Would trigger restore action
    }
}

struct StatusBadge: View {
    let status: BackupEntry.BackupStatus
    
    var body: some View {
        Text(status.rawValue.capitalized)
            .font(.caption2)
            .padding(.horizontal, 8)
            .padding(.vertical, 2)
            .background(colorForStatus.opacity(0.2))
            .foregroundColor(colorForStatus)
            .cornerRadius(4)
    }
    
    private var colorForStatus: Color {
        switch status {
        case .success: return .green
        case .failed: return .red
        case .pending: return .orange
        }
    }
}

#Preview {
    BackupView()
        .environmentObject(AppState.shared)
        .environmentObject(TweakManager.shared)
}
