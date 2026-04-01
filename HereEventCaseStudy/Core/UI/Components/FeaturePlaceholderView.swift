//
//  FeaturePlaceholderView.swift
//  HereEventCaseStudy
//
//  Created by Fatih Tufan on 31.03.2026.
//

import SwiftUI

struct FeaturePlaceholderView: View {
    let title: String
    let subtitle: String

    var body: some View {
        NavigationStack {
            VStack(spacing: Dimens.Spacing.md) {
                Image(systemName: "hammer")
                    .font(.system(size: Dimens.Icon.state))
                    .foregroundStyle(Color.textSecondary)

                Text(title)
                    .font(.title3.weight(.semibold))

                Text(subtitle)
                    .font(.subheadline)
                    .foregroundStyle(Color.textSecondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Color.surfaceBackground)
            .navigationTitle(title)
        }
    }
}

// NOTE:
// This is a temporary shared placeholder used for non-functional tabs in the case study.
// Replace each usage with real feature screens as they are implemented.
