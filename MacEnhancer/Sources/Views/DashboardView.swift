//
//  DashboardView.swift
//  MacEnhancer
//
//  Main dashboard showing system overview and quick actions
//

import SwiftUI

struct DashboardView: View {
    @EnvironmentObject var appState: AppState
    @EnvironmentObject var tweakManager: TweakManager
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                // Welcome Header
                headerSection
                
                // System Info Cards
                systemInfoSection
                
                // Quick Actions
                quickActionsSection
                
                // Active Tweaks Summary
                activeTweaksSection
                
                // Recommended Profile
                recommendedProfileSection
            }
            .padding()
        }
        .navigationTitle("Dashboard")
    }
    
    // MARK: - Header Section
    
    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Welcome to MacEnhancer")
                .font(.largeTitle)
                .fontWeight(.bold)
            
            Text("Safe, reversible tweaks to improve your macOS experience")
                .font(.title3)
                .foregroundColor(.secondary)
            
            HStack {
                RiskBadge(riskLevel: .safe)
                Text("Simple Mode Active")
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                if appState.userMode == .advanced {
                    RiskBadge(riskLevel: .advanced)
                    Text("Advanced Mode - Extra caution advised")
                        .font(.caption)
                        .foregroundColor(.orange)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Color.blue.opacity(0.1))
        .cornerRadius(12)
    }
    
    // MARK: - System Info Section
    
    private var systemInfoSection: some View {
        Group {
            Text("System Overview")
                .font(.title2)
                .fontWeight(.semibold)
            
            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible()),
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: 16) {
                SystemInfoCard(
                    title: "macOS Version",
                    value: appState.macOSVersion.isEmpty ? "Loading..." : appState.macOSVersion,
                    icon: "applelogo"
                )
                
                SystemInfoCard(
                    title: "Mac Model",
                    value: appState.macModel.isEmpty ? "Loading..." : appState.macModel,
                    icon: "desktopcomputer"
                )
                
                SystemInfoCard(
                    title: "Processor",
                    value: appState.chipType,
                    icon: appState.chipType == "Apple Silicon" ? "cpu" : "intel"
                )
                
                SystemInfoCard(
                    title: "Memory",
                    value: appState.totalRAM,
                    icon: "memorychip"
                )
                
                SystemInfoCard(
                    title: "Storage",
                    value: appState.diskSpace,
                    icon: "internaldrive"
                )
                
                SystemInfoCard(
                    title: "Battery",
                    value: appState.batteryInfo,
                    icon: "battery.100"
                )
            }
        }
    }
    
    // MARK: - Quick Actions Section
    
    private var quickActionsSection: some View {
        Group {
            Text("Quick Actions")
                .font(.title2)
                .fontWeight(.semibold)
            
            HStack(spacing: 16) {
                QuickActionButton(
                    title: "Show Hidden Files",
                    icon: "eye",
                    color: .blue
                ) {
                    toggleTweak(id: "finder.showHiddenFiles")
                }
                
                QuickActionButton(
                    title: "Auto-Hide Dock",
                    icon: "dock.rectangle",
                    color: .purple
                ) {
                    toggleTweak(id: "dock.autoHide")
                }
                
                QuickActionButton(
                    title: "Show Path Bar",
                    icon: "sidebar.right",
                    color: .green
                ) {
                    toggleTweak(id: "finder.showPathBar")
                }
                
                QuickActionButton(
                    title: "Faster Key Repeat",
                    icon: "keyboard",
                    color: .orange
                ) {
                    // Would implement keyboard tweaks
                }
            }
        }
    }
    
    // MARK: - Active Tweaks Section
    
    private var activeTweaksSection: some View {
        Group {
            Text("Applied Tweaks")
                .font(.title2)
                .fontWeight(.semibold)
            
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("\(tweakManager.appliedTweaksCount)")
                        .font(.system(size: 36, weight: .bold, design: .rounded))
                        .foregroundColor(.blue)
                    
                    Text(tweakManager.appliedTweaksCount == 1 ? "tweak active" : "tweaks active")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                Button(action: undoAllChanges) {
                    Label("Undo All", systemImage: "arrow.uturn.backward")
                }
                .disabled(tweakManager.appliedTweaksCount == 0)
                .buttonStyle(.bordered)
            }
            .padding()
            .frame(maxWidth: .infinity)
            .background(Color.gray.opacity(0.1))
            .cornerRadius(12)
        }
    }
    
    // MARK: - Recommended Profile Section
    
    private var recommendedProfileSection: some View {
        Group {
            Text("Recommended Setup")
                .font(.title2)
                .fontWeight(.semibold)
            
            VStack(alignment: .leading, spacing: 12) {
                Text("Productivity Profile")
                    .font(.headline)
                
                Text("A balanced set of tweaks for improved workflow:")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                
                VStack(alignment: .leading, spacing: 4) {
                    ProfileFeatureRow(text: "Show filename extensions")
                    ProfileFeatureRow(text: "Show path bar in Finder")
                    ProfileFeatureRow(text: "Open folders in tabs")
                    ProfileFeatureRow(text: "Reduce Dock auto-hide delay")
                    ProfileFeatureRow(text: "Disable screenshot thumbnails")
                }
                
                HStack {
                    Button("Learn More") {
                        // Show details
                    }
                    .buttonStyle(.borderless)
                    
                    Spacer()
                    
                    Button("Apply Profile") {
                        applyRecommendedProfile()
                    }
                    .buttonStyle(.borderedProminent)
                }
            }
            .padding()
            .frame(maxWidth: .infinity)
            .background(Color.green.opacity(0.1))
            .cornerRadius(12)
        }
    }
    
    // MARK: - Actions
    
    private func toggleTweak(id: String) {
        guard let tweak = tweakManager.allTweaks.first(where: { $0.id == id }) else { return }
        
        Task {
            do {
                try await tweakManager.toggleTweak(tweak)
            } catch {
                appState.showError(error.localizedDescription)
            }
        }
    }
    
    private func undoAllChanges() {
        appState.showConfirmation(
            title: "Undo All Changes",
            message: "This will revert all applied tweaks."
        ) {
            Task {
                do {
                    try await tweakManager.undoAllChanges()
                } catch {
                    appState.showError(error.localizedDescription)
                }
            }
        }
    }
    
    private func applyRecommendedProfile() {
        let profile = UserProfile(
            name: "Productivity",
            userType: .casual,
            includedTweakIDs: [
                "finder.showFilenameExtensions",
                "finder.showPathBar",
                "finder.openFoldersInTabs",
                "dock.reduceDelay",
                "screenshot.disableThumbnail"
            ]
        )
        
        appState.showConfirmation(
            title: "Apply Productivity Profile",
            message: "This will apply 5 safe tweaks to improve your workflow. A backup will be created first."
        ) {
            Task {
                do {
                    try await tweakManager.applyProfile(profile)
                } catch {
                    appState.showError(error.localizedDescription)
                }
            }
        }
    }
}

// MARK: - Supporting Views

struct SystemInfoCard: View {
    let title: String
    let value: String
    let icon: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(.blue)
            
            Text(value)
                .font(.headline)
                .lineLimit(2)
            
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Color.gray.opacity(0.1))
        .cornerRadius(8)
    }
}

struct QuickActionButton: View {
    let title: String
    let icon: String
    let color: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.title2)
                    .foregroundColor(.white)
                
                Text(title)
                    .font(.caption)
                    .foregroundColor(.white)
            }
            .frame(width: 80, height: 80)
            .background(color)
            .cornerRadius(12)
        }
        .buttonStyle(.plain)
    }
}

struct ProfileFeatureRow: View {
    let text: String
    
    var body: some View {
        HStack {
            Image(systemName: "checkmark.circle.fill")
                .foregroundColor(.green)
            
            Text(text)
                .font(.subheadline)
        }
    }
}

#Preview {
    DashboardView()
        .environmentObject(AppState.shared)
        .environmentObject(TweakManager.shared)
}
