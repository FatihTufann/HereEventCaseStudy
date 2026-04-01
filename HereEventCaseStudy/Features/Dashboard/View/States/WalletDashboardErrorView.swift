//
//  WalletDashboardErrorView.swift
//  HereEventCaseStudy
//
//  Created by Fatih Tufan on 31.03.2026.
//

import SwiftUI

struct WalletDashboardErrorView: View {
    // MARK: - Properties

    let message: String
    let onRetry: () -> Void

    // MARK: - Body

    var body: some View {
        VStack(spacing: Dimens.Spacing.lg) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.system(size: Dimens.Icon.error))
                .foregroundStyle(Color.semanticWarning)

            Text(UIStrings.Dashboard.loadErrorTitle)
                .font(.sectionTitle)

            Text(message)
                .font(.bodyRegular)
                .foregroundStyle(Color.textSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, Dimens.Insets.section)

            Button(UIStrings.Dashboard.retry, action: onRetry)
                .font(.action)
                .buttonStyle(.borderedProminent)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
