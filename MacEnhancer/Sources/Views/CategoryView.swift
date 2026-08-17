//
//  CategoryView.swift
//  MacEnhancer
//
//  View for displaying tweaks in a specific category
//

import SwiftUI

struct CategoryView: View {
    @EnvironmentObject var appState: AppState
    @EnvironmentObject var tweakManager: TweakManager
    let category: TweakCategory
    
    var filteredTweaks: [BaseTweak] {
        tweakManager.allTweaks
            .filter { $0.category == category }
            .compactMap { $0 as? BaseTweak }
    }
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                // Category Header
                categoryHeader
                
                // Tweaks List
                if filteredTweaks.isEmpty {
                    emptyStateView
                } else {
                    tweaksList
                }
            }
            .padding()
        }
        .navigationTitle(category.rawValue)
    }
    
    // MARK: - Category Header
    
    private var categoryHeader: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: category.icon)
                    .font(.title)
                    .foregroundColor(.blue)
                
                Text(category.rawValue)
                    .font(.title2)
                    .fontWeight(.bold)
            }
            
            Text(categoryDescription)
                .font(.body)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Color.gray.opacity(0.1))
        .cornerRadius(12)
    }
    
    private var categoryDescription: String {
        switch category {
        case .finder:
            return "Customize Finder behavior and appearance for improved file management."
        case .dock:
            return "Adjust Dock and Mission Control settings for better window management."
        case .screenshots:
            return "Configure screenshot options including format, location, and behavior."
        case .keyboard:
            return "Modify keyboard repeat rates and input preferences."
        case .accessibility:
            return "Visual and interaction adjustments for improved accessibility."
        case .windows:
            return "Window management shortcuts and behaviors."
        case .battery:
            return "Battery and energy saving options."
        default:
            return "Browse available tweaks for this category."
        }
    }
    
    // MARK: - Empty State
    
    private var emptyStateView: some View {
        VStack(spacing: 16) {
            Image(systemName: "questionmark.circle")
                .font(.system(size: 48))
                .foregroundColor(.gray)
            
            Text("No Tweaks Available")
                .font(.headline)
            
            Text("This category doesn't have any tweaks yet.\nCheck back in a future update.")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 48)
    }
    
    // MARK: - Tweaks List
    
    private var tweaksList: some View {
        ForEach(filteredTweaks) { tweak in
            TweakCardView(tweak: tweak)
        }
    }
}

#Preview {
    CategoryView(category: .finder)
        .environmentObject(AppState.shared)
        .environmentObject(TweakManager.shared)
}
