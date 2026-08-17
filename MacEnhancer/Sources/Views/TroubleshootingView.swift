//
//  TroubleshootingView.swift
//  MacEnhancer
//
//  View for troubleshooting and help
//

import SwiftUI

struct TroubleshootingView: View {
    @EnvironmentObject var appState: AppState
    @EnvironmentObject var tweakManager: TweakManager
    
    @State private var expandedSection: Int? = 0
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                // Header
                headerSection
                
                // Quick Fixes
                quickFixesSection
                
                // FAQ
                faqSection
                
                // System Diagnostics
                diagnosticsSection
                
                // Contact Support
                supportSection
            }
            .padding()
        }
        .navigationTitle("Troubleshooting")
    }
    
    // MARK: - Header Section
    
    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Troubleshooting & Help")
                .font(.title2)
                .fontWeight(.bold)
            
            Text("Find solutions to common issues and get help.")
                .font(.body)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Color.gray.opacity(0.1))
        .cornerRadius(12)
    }
    
    // MARK: - Quick Fixes Section
    
    private var quickFixesSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Quick Fixes")
                .font(.headline)
            
            VStack(spacing: 8) {
                QuickFixCard(
                    icon: "arrow.clockwise",
                    title: "Refresh All Tweaks",
                    description: "Re-check the status of all applied tweaks"
                ) {
                    Task {
                        await tweakManager.refreshAllTweaks()
                    }
                }
                
                QuickFixCard(
                    icon: "arrow.uturn.backward",
                    title: "Undo All Changes",
                    description: "Revert all tweaks to their default state"
                ) {
                    appState.showConfirmation(
                        title: "Undo All Changes",
                        message: "This will revert all applied tweaks."
                    ) {
                        Task {
                            try? await tweakManager.undoAllChanges()
                        }
                    }
                }
                
                QuickFixCard(
                    icon: "doc.text.magnifyingglass",
                    title: "View Logs",
                    description: "Check activity logs for errors"
                ) {
                    appState.navigateTo(.logs)
                }
            }
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.gray.opacity(0.1))
        .cornerRadius(12)
    }
    
    // MARK: - FAQ Section
    
    private var faqSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Frequently Asked Questions")
                .font(.headline)
            
            ForEach(0..<faqItems.count, id: \.self) { index in
                DisclosureGroup(isExpanded: Binding(
                    get: { expandedSection == index },
                    set: { $0 ? (expandedSection = index) : (expandedSection = nil) }
                )) {
                    Text(faqItems[index].answer)
                        .font(.body)
                        .foregroundColor(.secondary)
                        .padding(.vertical, 8)
                } label: {
                    HStack {
                        Image(systemName: "questionmark.circle.fill")
                            .foregroundColor(.blue)
                        Text(faqItems[index].question)
                            .font(.subheadline)
                            .fontWeight(.medium)
                    }
                }
                .padding()
                .background(Color.white.opacity(0.5))
                .cornerRadius(8)
            }
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.gray.opacity(0.1))
        .cornerRadius(12)
    }
    
    private var faqItems: [(question: String, answer: String)] {
        [
            ("Is this app safe to use?", 
             "Yes! MacEnhancer only uses documented macOS APIs and defaults commands. Every change is reversible, and backups are created automatically. We never modify system files or bypass security features."),
            
            ("Will this void my warranty?", 
             "No. MacEnhancer only changes user preferences through supported mechanisms. It does not jailbreak, hack, or modify protected system areas."),
            
            ("What if something goes wrong?", 
             "Use the 'Undo All' button to revert all changes instantly. You can also restore from backups or manually run the commands shown in each tweak's details."),
            
            ("Why isn't a tweak working?", 
             "Some tweaks require specific macOS versions. Check the compatibility note on each tweak. If a tweak fails, check the Logs section for error details."),
            
            ("Do I need to restart after applying tweaks?", 
             "Some tweaks require Finder relaunch (handled automatically), while others may need logout/restart. Each tweak clearly indicates its requirements."),
            
            ("Can I export my settings?", 
             "Yes! Go to the Backup section to export your configuration. This is useful for transferring settings to another Mac."),
            
            ("How do I contact support?", 
             "Use the 'Contact Support' button below or visit our website for documentation and updates.")
        ]
    }
    
    // MARK: - Diagnostics Section
    
    private var diagnosticsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("System Diagnostics")
                .font(.headline)
            
            VStack(spacing: 8) {
                DiagnosticRow(
                    label: "macOS Version",
                    value: appState.macOSVersion.isEmpty ? "Loading..." : appState.macOSVersion
                )
                
                DiagnosticRow(
                    label: "Mac Model",
                    value: appState.macModel.isEmpty ? "Loading..." : appState.macModel
                )
                
                DiagnosticRow(
                    label: "Processor",
                    value: appState.chipType
                )
                
                DiagnosticRow(
                    label: "Memory",
                    value: appState.totalRAM
                )
                
                DiagnosticRow(
                    label: "App Mode",
                    value: appState.userMode.rawValue
                )
                
                DiagnosticRow(
                    label: "Active Tweaks",
                    value: "\(tweakManager.appliedTweaksCount)"
                )
            }
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.gray.opacity(0.1))
        .cornerRadius(12)
    }
    
    // MARK: - Support Section
    
    private var supportSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Need More Help?")
                .font(.headline)
            
            Text("If you're still experiencing issues, our support team is here to help.")
                .font(.subheadline)
                .foregroundColor(.secondary)
            
            HStack(spacing: 16) {
                Button(action: openDocumentation) {
                    Label("Documentation", systemImage: "book")
                }
                .buttonStyle(.bordered)
                
                Button(action: contactSupport) {
                    Label("Contact Support", systemImage: "envelope")
                }
                .buttonStyle(.borderedProminent)
                
                Spacer()
                
                Button(action: checkForUpdates) {
                    Label("Check for Updates", systemImage: "arrow.triangle.2.circlepath")
                }
                .buttonStyle(.borderless)
            }
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.blue.opacity(0.1))
        .cornerRadius(12)
    }
    
    // MARK: - Actions
    
    private func openDocumentation() {
        if let url = URL(string: "https://macenhancer.example.com/docs") {
            NSWorkspace.shared.open(url)
        }
    }
    
    private func contactSupport() {
        if let url = URL(string: "mailto:support@macenhancer.example.com") {
            NSWorkspace.shared.open(url)
        }
    }
    
    private func checkForUpdates() {
        // Would integrate with Sparkle or similar update framework
        appState.showError("Update check not implemented in this version")
    }
}

// MARK: - Supporting Views

struct QuickFixCard: View {
    let icon: String
    let title: String
    let description: String
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                Image(systemName: icon)
                    .font(.title2)
                    .foregroundColor(.blue)
                    .frame(width: 32)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.subheadline)
                        .fontWeight(.medium)
                    
                    Text(description)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .foregroundColor(.secondary)
            }
            .padding()
            .frame(maxWidth: .infinity)
            .background(Color.white.opacity(0.5))
            .cornerRadius(8)
        }
        .buttonStyle(.plain)
    }
}

struct DiagnosticRow: View {
    let label: String
    let value: String
    
    var body: some View {
        HStack {
            Text(label)
                .font(.subheadline)
                .foregroundColor(.secondary)
            
            Spacer()
            
            Text(value)
                .font(.subheadline)
                .fontWeight(.medium)
        }
        .padding(.vertical, 4)
    }
}

#Preview {
    TroubleshootingView()
        .environmentObject(AppState.shared)
        .environmentObject(TweakManager.shared)
}
