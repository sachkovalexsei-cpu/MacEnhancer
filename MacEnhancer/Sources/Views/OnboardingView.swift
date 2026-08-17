//
//  OnboardingView.swift
//  MacEnhancer
//
//  Onboarding flow for first-time users
//

import SwiftUI

struct OnboardingView: View {
    @EnvironmentObject var appState: AppState
    @EnvironmentObject var tweakManager: TweakManager
    
    @State private var selectedMode: AppState.UserMode = .simple
    
    var body: some View {
        VStack(spacing: 0) {
            // Progress Indicator
            progressIndicator
            
            // Content
            TabView(selection: $appState.onboardingStep) {
                WelcomeStep()
                    .tag(0)
                
                SafetyStep()
                    .tag(1)
                
                ModeSelectionStep(selectedMode: $selectedMode)
                    .tag(2)
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            
            // Navigation Buttons
            navigationButtons
        }
        .padding()
        .frame(width: 500, height: 400)
    }
    
    // MARK: - Progress Indicator
    
    private var progressIndicator: some View {
        HStack(spacing: 8) {
            ForEach(0..<3, id: \.self) { index in
                Circle()
                    .fill(index <= appState.onboardingStep ? Color.blue : Color.gray.opacity(0.3))
                    .frame(width: 8, height: 8)
            }
        }
        .padding(.top)
    }
    
    // MARK: - Navigation Buttons
    
    private var navigationButtons: some View {
        HStack {
            if appState.onboardingStep > 0 {
                Button("Back") {
                    appState.previousOnboardingStep()
                }
                .buttonStyle(.bordered)
            }
            
            Spacer()
            
            Button(appState.onboardingStep < 2 ? "Continue" : "Get Started") {
                if appState.onboardingStep < 2 {
                    appState.nextOnboardingStep()
                } else {
                    appState.setUserMode(selectedMode)
                    appState.completeOnboarding()
                }
            }
            .buttonStyle(.borderedProminent)
            .keyboardShortcut(.defaultAction)
        }
        .padding(.top)
    }
}

// MARK: - Welcome Step

struct WelcomeStep: View {
    var body: some View {
        VStack(spacing: 24) {
            Image(systemName: "sparkles")
                .font(.system(size: 64))
                .foregroundColor(.blue)
            
            Text("Welcome to MacEnhancer")
                .font(.title)
                .fontWeight(.bold)
            
            VStack(spacing: 12) {
                FeatureRow(icon: "checkmark.shield.fill", text: "Safe, reversible macOS tweaks")
                FeatureRow(icon: "eye", text: "Transparent - see every command")
                FeatureRow(icon: "clock.arrow.circlepath", text: "Automatic backups before changes")
                FeatureRow(icon: "arrow.uturn.backward", text: "One-click undo for all changes")
            }
            
            Text("MacEnhancer helps you customize macOS with safe, documented tweaks.\nNothing is hidden - you can always see what changes are being made.")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding()
    }
}

// MARK: - Safety Step

struct SafetyStep: View {
    var body: some View {
        VStack(spacing: 24) {
            Image(systemName: "shield.lefthalf.filled")
                .font(.system(size: 64))
                .foregroundColor(.green)
            
            Text("Your Safety is Our Priority")
                .font(.title)
                .fontWeight(.bold)
            
            VStack(alignment: .leading, spacing: 12) {
                SafetyPoint(
                    icon: "lock.fill",
                    title: "No Security Bypasses",
                    description: "We never disable SIP, Gatekeeper, FileVault, or any security features."
                )
                
                SafetyPoint(
                    icon: "doc.text.fill",
                    title: "Full Transparency",
                    description: "Every tweak shows the exact command that will be executed."
                )
                
                SafetyPoint(
                    icon: "clock.fill",
                    title: "Automatic Backups",
                    description: "Changes are backed up before applying, allowing easy restoration."
                )
                
                SafetyPoint(
                    icon: "exclamationmark.triangle.fill",
                    title: "Risk Levels",
                    description: "Clear warnings for tweaks that require extra caution."
                )
            }
            
            Text("MacEnhancer works within macOS security boundaries.\nWe don't modify system files or bypass protections.")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding()
    }
}

// MARK: - Mode Selection Step

struct ModeSelectionStep: View {
    @Binding var selectedMode: AppState.UserMode
    
    var body: some View {
        VStack(spacing: 24) {
            Image(systemName: "slider.horizontal.3")
                .font(.system(size: 64))
                .foregroundColor(.purple)
            
            Text("Choose Your Experience")
                .font(.title)
                .fontWeight(.bold)
            
            VStack(spacing: 16) {
                ModeOption(
                    mode: .simple,
                    isSelected: selectedMode == .simple,
                    action: { selectedMode = .simple }
                )
                
                ModeOption(
                    mode: .advanced,
                    isSelected: selectedMode == .advanced,
                    action: { selectedMode = .advanced }
                )
            }
            
            Text("You can change this setting anytime in the toolbar.")
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding()
    }
}

// MARK: - Supporting Views

struct FeatureRow: View {
    let icon: String
    let text: String
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .foregroundColor(.blue)
                .frame(width: 24)
            
            Text(text)
                .font(.body)
        }
    }
}

struct SafetyPoint: View {
    let icon: String
    let title: String
    let description: String
    
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: icon)
                .foregroundColor(.green)
                .frame(width: 24)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.subheadline)
                    .fontWeight(.semibold)
                
                Text(description)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
    }
}

struct ModeOption: View {
    let mode: AppState.UserMode
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(mode.rawValue)
                        .font(.headline)
                    
                    Text(mode.description)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                if isSelected {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(.blue)
                }
            }
            .padding()
            .frame(maxWidth: .infinity)
            .background(isSelected ? Color.blue.opacity(0.1) : Color.gray.opacity(0.1))
            .cornerRadius(8)
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(isSelected ? Color.blue : Color.clear, lineWidth: 2)
            )
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    OnboardingView()
        .environmentObject(AppState.shared)
        .environmentObject(TweakManager.shared)
}
