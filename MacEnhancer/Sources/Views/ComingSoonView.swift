//
//  ComingSoonView.swift
//  MacEnhancer
//
//  Placeholder view for upcoming features
//

import SwiftUI

struct ComingSoonView: View {
    var body: some View {
        VStack(spacing: 24) {
            Image(systemName: "construction")
                .font(.system(size: 64))
                .foregroundColor(.orange)
            
            Text("Coming Soon")
                .font(.title)
                .fontWeight(.bold)
            
            Text("This feature is under development and will be available in a future update.")
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
            
            Text("Stay tuned for more macOS enhancements!")
                .font(.subheadline)
                .foregroundColor(.blue)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

#Preview {
    ComingSoonView()
}
