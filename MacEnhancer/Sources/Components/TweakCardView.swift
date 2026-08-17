//
//  TweakCardView.swift
//  MacEnhancer
//
//  Reusable card component for displaying individual tweaks
//

import SwiftUI

struct TweakCardView: View {
    @ObservedObject var tweak: BaseTweak
    @EnvironmentObject var appState: AppState
    @EnvironmentObject var tweakManager: TweakManager
    
    @State private var isExpanded: Bool = false
    @State private var showCommandPreview: Bool = false
    @State private var isLoading: Bool = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Header Row
            HStack(alignment: .top, spacing: 12) {
                // Status Indicator
                statusIndicator
                
                // Content
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text(tweak.title)
                            .font(.headline)
                        
                        RiskBadge(riskLevel: tweak.riskLevel)
                        
                        if tweak.requiresRestart {
                            RequirementBadge(text: "Restart Required", icon: "power")
                        } else if tweak.requiresFinderRelaunch {
                            RequirementBadge(text: "Finder Relaunch", icon: "finder")
                        } else if tweak.requiresLogout {
                            RequirementBadge(text: "Logout Required", icon: "person.crop.circle")
                        }
                        
                        Spacer()
                    }
                    
                    Text(tweak.subtitle)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    
                    if let reason = tweak.unsupportedReason {
                        Text(reason)
                            .font(.caption)
                            .foregroundColor(.red)
                    }
                }
                
                // Toggle
                Toggle("", isOn: $tweak.state.isActive)
                    .labelsHidden()
                    .disabled(!tweak.supportedOnCurrentSystem || isLoading)
                    .toggleStyle(.switch)
                    .onChange(of: tweak.state.isActive) { _, newValue in
                        Task {
                            await toggleTweak(newValue)
                        }
                    }
            }
            
            // Expanded Content
            if isExpanded {
                expandedContent
            }
            
            // Expand/Collapse Button
            Button(action: { isExpanded.toggle() }) {
                HStack {
                    Text(isExpanded ? "Show Less" : "Learn More")
                        .font(.caption)
                        .foregroundColor(.blue)
                    
                    Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                        .font(.caption)
                        .foregroundColor(.blue)
                }
            }
            .buttonStyle(.plain)
        }
        .padding()
        .background(Color.gray.opacity(0.1))
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(tweak.state.isActive ? Color.green : Color.clear, lineWidth: 2)
        )
    }
    
    // MARK: - Status Indicator
    
    private var statusIndicator: some View {
        Group {
            switch tweak.state {
            case .enabled:
                Image(systemName: "checkmark.circle.fill")
                    .foregroundColor(.green)
            case .disabled:
                Image(systemName: "circle")
                    .foregroundColor(.gray)
            case .unknown:
                Image(systemName: "questionmark.circle")
                    .foregroundColor(.orange)
            case .unsupported:
                Image(systemName: "exclamationmark.circle")
                    .foregroundColor(.red)
            }
        }
        .font(.title2)
    }
    
    // MARK: - Expanded Content
    
    private var expandedContent: some View {
        VStack(alignment: .leading, spacing: 12) {
            Divider()
            
            // Description
            Text(tweak.description)
                .font(.body)
                .foregroundColor(.secondary)
            
            // Side Effects
            if !tweak.sideEffects.isEmpty {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Side Effects:")
                        .font(.caption)
                        .fontWeight(.semibold)
                        .foregroundColor(.orange)
                    
                    ForEach(tweak.sideEffects, id: \.self) { effect in
                        HStack {
                            Image(systemName: "triangle.fill")
                                .font(.caption2)
                                .foregroundColor(.orange)
                            Text(effect)
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                }
            }
            
            // Tested Versions
            if !tweak.testedOnVersions.isEmpty {
                Text("Tested on macOS: \(tweak.testedOnVersions.joined(separator: ", "))")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            // Command Preview Button
            Button(action: { showCommandPreview.toggle() }) {
                Label(showCommandPreview ? "Hide Command" : "Show Command",
                      systemImage: showCommandPreview ? "chevron.up" : "terminal")
                    .font(.caption)
            }
            .buttonStyle(.borderless)
            
            if showCommandPreview {
                CommandPreviewView(command: tweak.showCommandPreview())
            }
            
            // Action Buttons
            HStack {
                if tweak.state.isActive && tweak.isReversible {
                    Button(action: revertTweak) {
                        Label("Revert", systemImage: "arrow.uturn.backward")
                    }
                    .buttonStyle(.bordered)
                    .disabled(isLoading)
                }
                
                Spacer()
                
                Text("Risk: \(tweak.riskLevel.rawValue)")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
    }
    
    // MARK: - Actions
    
    private func toggleTweak(_ enabled: Bool) async {
        isLoading = true
        
        do {
            if enabled {
                try await tweakManager.applyTweak(tweak)
            } else {
                try await tweakManager.revertTweak(tweak)
            }
        } catch {
            appState.showError(error.localizedDescription)
            // Revert toggle state
            await MainActor.run {
                tweak.state = enabled ? .disabled : .enabled
            }
        }
        
        isLoading = false
    }
    
    private func revertTweak() {
        appState.showConfirmation(
            title: "Revert Tweak",
            message: "This will restore the default setting for \"\(tweak.title)\"."
        ) {
            Task {
                do {
                    try await tweakManager.revertTweak(tweak)
                } catch {
                    appState.showError(error.localizedDescription)
                }
            }
        }
    }
}

// MARK: - Risk Badge

struct RiskBadge: View {
    let riskLevel: RiskLevel
    
    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: riskLevel.icon)
                .font(.caption2)
            
            Text(riskLevel.rawValue)
                .font(.caption2)
                .fontWeight(.medium)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(colorForRisk(riskLevel).opacity(0.2))
        .foregroundColor(colorForRisk(riskLevel))
        .cornerRadius(4)
    }
    
    private func colorForRisk(_ risk: RiskLevel) -> Color {
        switch risk {
        case .safe: return .green
        case .low: return .blue
        case .moderate: return .orange
        case .advanced: return .red
        }
    }
}

// MARK: - Requirement Badge

struct RequirementBadge: View {
    let text: String
    let icon: String
    
    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: icon)
                .font(.caption2)
            Text(text)
                .font(.caption2)
        }
        .padding(.horizontal, 6)
        .padding(.vertical, 2)
        .background(Color.orange.opacity(0.2))
        .foregroundColor(.orange)
        .cornerRadius(4)
    }
}

// MARK: - Command Preview View

struct CommandPreviewView: View {
    let command: String
    
    var body: some View {
        Text(command)
            .font(.system(.caption, design: .monospaced))
            .padding()
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.black.opacity(0.1))
            .cornerRadius(8)
    }
}

#Preview {
    TweakCardView(tweak: ShowHiddenFilesTweak())
        .environmentObject(AppState.shared)
        .environmentObject(TweakManager.shared)
        .padding()
}
