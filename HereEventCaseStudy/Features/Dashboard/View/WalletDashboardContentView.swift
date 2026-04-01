//
//  WalletDashboardContentView.swift
//  HereEventCaseStudy
//
//  Created by Fatih Tufan on 31.03.2026.
//

import SwiftUI

struct WalletDashboardContentView: View {
    // MARK: - Properties

    let dashboard: WalletDashboard
    let onRefresh: () async -> Void
    let onTopUpTapped: () -> Void
    let onSeeAllTransactions: () -> Void
    let onChildTapped: (ChildProfile) -> Void
    let onTransactionTapped: (WalletTransaction) -> Void

    // MARK: - Derived Values

    private var wallet: Wallet { dashboard.wallet }
    private var children: [ChildProfile] { dashboard.children }
    private var transactions: [WalletTransaction] { dashboard.recentTransactions }
    private var currency: String { wallet.displayCurrency }

    // MARK: - Body

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Dimens.Spacing.xl) {
                balanceSection
                childrenSection
                transactionsSection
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
            currency: currency,
            onTopUpTapped: onTopUpTapped
        )
    }

    private var childrenSection: some View {
        VStack(alignment: .leading, spacing: Dimens.Spacing.md) {
            Text(UIStrings.Dashboard.linkedChildren)
                .font(.sectionTitle)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: Dimens.Spacing.md) {
                    ForEach(children, id: \.stableID) { child in
                        Button {
                            onChildTapped(child)
                        } label: {
                            ChildCard(child: child, currency: currency)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.vertical, Dimens.Spacing.xs)
            }
        }
    }

    private var transactionsSection: some View {
        VStack(alignment: .leading, spacing: Dimens.Spacing.md) {
            HStack {
                Text(UIStrings.Dashboard.recentTransactions)
                    .font(.sectionTitle)

                Spacer()

                seeAllButton
            }

            VStack(spacing: Dimens.Spacing.compact) {
                ForEach(transactions, id: \.stableID) { transaction in
                    Button {
                        onTransactionTapped(transaction)
                    } label: {
                        TransactionRow(transaction: transaction)
                    }
                    .buttonStyle(.plain)
                }
            }

            seeAllFooterButton
        }
    }

    // MARK: - Actions

    private var seeAllButton: some View {
        Button(action: onSeeAllTransactions) {
            HStack(spacing: Dimens.Spacing.xs) {
                Text(UIStrings.Dashboard.seeAll)
                    .font(.action)
                Image(systemName: "chevron.right")
                    .font(.actionSmall)
            }
            .foregroundStyle(Color.brandPrimary)
        }
    }

    private var seeAllFooterButton: some View {
        Button(action: onSeeAllTransactions) {
            HStack {
                Spacer()
                Text(UIStrings.Dashboard.seeAll)
                    .font(.action)
                    .foregroundStyle(Color.brandPrimary)
                Spacer()
            }
            .frame(minHeight: 44)
            .padding(.vertical, Dimens.Size.seeAllVerticalPadding)
        }
    }
}
