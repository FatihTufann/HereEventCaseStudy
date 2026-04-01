//
//  WalletDashboardEmptyView.swift
//  HereEventCaseStudy
//
//  Created by Fatih Tufan on 31.03.2026.
//

import SwiftUI

struct WalletDashboardEmptyView: View {
    // MARK: - Properties

    let dashboard: WalletDashboard
    let onRefresh: () async -> Void
    let onTopUpTapped: () -> Void

    // MARK: - Derived Values

    private var wallet: Wallet { dashboard.wallet }

    // MARK: - Body

    var body: some View {
        ScrollView {
            VStack(spacing: Dimens.Spacing.xl) {
                balanceSection
                emptyStateCard
            }
            .padding(Dimens.Insets.screen)
        }
        .refreshable {
            await onRefresh()
        }
    }

    // MARK: - Sections

    private var balanceSection: some View {
        WalletBalanceCard(
            balance: wallet.displayBalance,
            currency: wallet.displayCurrency,
            onTopUpTapped: onTopUpTapped
        )
    }

    private var emptyStateCard: some View {
        VStack(spacing: Dimens.Spacing.md) {
            Image(systemName: "tray")
                .font(.system(size: Dimens.Icon.state, weight: .semibold))
                .foregroundStyle(Color.textSecondary)

            Text(UIStrings.Dashboard.noTransactionsTitle)
                .font(.sectionTitle)

            Text(UIStrings.Dashboard.noTransactionsMessage)
                .font(.bodyRegular)
                .foregroundStyle(Color.textSecondary)
                .multilineTextAlignment(.center)
        }
        .padding(Dimens.Insets.section)
        .frame(maxWidth: .infinity)
        .background(Color.surfaceElevated)
        .clipShape(RoundedRectangle(cornerRadius: Dimens.Radius.section, style: .continuous))
    }
}
