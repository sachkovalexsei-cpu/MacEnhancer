//
//  ContentView.swift
//  MacEnhancer
//
//  Main content view with sidebar navigation
//

import SwiftUI

struct ContentView: View {
    @EnvironmentObject var appState: AppState
    @EnvironmentObject var tweakManager: TweakManager
    
    var body: some View {
        NavigationSplitView {
            SidebarView()
                .navigationSplitViewColumnWidth(min: 200, ideal: 220, max: 280)
        } detail: {
            DetailView()
        }
        .toolbar {
            ToolbarItemGroup(placement: .automatic) {
                ToolbarView()
            }
        }
        .sheet(isPresented: $appState.showOnboarding) {
            OnboardingView()
        }
        .alert("Error", isPresented: $appState.showErrorAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(appState.errorMessage ?? "An unknown error occurred")
        }
        .confirmationDialog(
            appState.confirmTitle,
            isPresented: $appState.showConfirmDialog
        ) {
            Button("Cancel", role: .cancel) {}
            Button("Confirm", role: .destructive) {
                appState.confirmAction?()
            }
        } message: {
            Text(appState.confirmMessage)
        }
    }
}

// MARK: - Sidebar View

struct SidebarView: View {
    @EnvironmentObject var appState: AppState
    @EnvironmentObject var tweakManager: TweakManager
    
    var body: some View {
        List(selection: $appState.currentView) {
            Section {
                NavigationLink(value: AppView.dashboard) {
                    Label("Dashboard", systemImage: "gauge")
                }
            }
            
            Section("Categories") {
                NavigationLink(value: AppView.finder) {
                    Label("Finder", systemImage: "folder")
                }
                NavigationLink(value: AppView.dock) {
                    Label("Dock", systemImage: "dock.rectangle")
                }
                NavigationLink(value: AppView.screenshots) {
                    Label("Screenshots", systemImage: "camera")
                }
                NavigationLink(value: AppView.keyboard) {
                    Label("Keyboard", systemImage: "keyboard")
                }
                NavigationLink(value: AppView.accessibility) {
                    Label("Accessibility", systemImage: "accessibility")
                }
                NavigationLink(value: AppView.windows) {
                    Label("Windows", systemImage: "macwindow")
                }
                NavigationLink(value: AppView.battery) {
                    Label("Battery", systemImage: "battery.100")
                }
            }
            
            Section("Advanced") {
                NavigationLink(value: AppView.backup) {
                    Label("Backup", systemImage: "clock.arrow.circlepath")
                }
                NavigationLink(value: AppView.logs) {
                    Label("Logs", systemImage: "list.bullet.rectangle")
                }
                NavigationLink(value: AppView.troubleshooting) {
                    Label("Troubleshooting", systemImage: "wrench.and.screwdriver")
                }
            }
        }
        .listStyle(.sidebar)
        .navigationTitle("MacEnhancer")
    }
}

// MARK: - Detail View

struct DetailView: View {
    @EnvironmentObject var appState: AppState
    @EnvironmentObject var tweakManager: TweakManager
    
    var body: some View {
        Group {
            switch appState.currentView {
            case .dashboard:
                DashboardView()
            case .finder:
                CategoryView(category: .finder)
            case .dock:
                CategoryView(category: .dock)
            case .screenshots:
                CategoryView(category: .screenshots)
            case .keyboard:
                CategoryView(category: .keyboard)
            case .accessibility:
                CategoryView(category: .accessibility)
            case .windows:
                CategoryView(category: .windows)
            case .battery:
                CategoryView(category: .battery)
            case .backup:
                BackupView()
            case .logs:
                LogsView()
            case .troubleshooting:
                TroubleshootingView()
            default:
                ComingSoonView()
            }
        }
    }
}

// MARK: - Toolbar View

struct ToolbarView: View {
    @EnvironmentObject var appState: AppState
    @EnvironmentObject var tweakManager: TweakManager
    
    var body: some View {
        HStack {
            // Search field
            TextField("Search tweaks...", text: $tweakManager.searchText)
                .textFieldStyle(.roundedBorder)
                .frame(width: 200)
            
            Spacer()
            
            // Safe/Advanced mode toggle
            Picker("Mode", selection: $appState.userMode) {
                Text("Simple").tag(AppState.UserMode.simple)
                Text("Advanced").tag(AppState.UserMode.advanced)
            }
            .pickerStyle(.segmented)
            .frame(width: 150)
            
            // Undo all button
            Button(action: undoAllChanges) {
                Image(systemName: "arrow.uturn.backward")
                Text("Undo All")
            }
            .disabled(tweakManager.appliedTweaksCount == 0)
            .help("Revert all applied tweaks")
            
            // Refresh button
            Button(action: refreshState) {
                Image(systemName: "arrow.clockwise")
                    .rotationEffect(.degrees(tweakManager.isLoading ? 360 : 0))
                    .animation(tweakManager.isLoading ? .linear(duration: 1).repeatForever(autoreverses: false) : .default, value: tweakManager.isLoading)
            }
            .disabled(tweakManager.isLoading)
            .help("Refresh tweak states")
            
            // Help button
            Button(action: { appState.showHelp = true }) {
                Image(systemName: "questionmark.circle")
            }
            .help("Help")
        }
        .padding(.horizontal)
    }
    
    private func undoAllChanges() {
        appState.showConfirmation(
            title: "Undo All Changes",
            message: "This will revert all applied tweaks to their default state. This action may require restarting some apps. Continue?"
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
    
    private func refreshState() {
        Task {
            await tweakManager.refreshAllTweaks()
        }
    }
}

#Preview {
    ContentView()
        .environmentObject(AppState.shared)
        .environmentObject(TweakManager.shared)
}
