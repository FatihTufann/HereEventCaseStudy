//
//  WalletBalanceCard.swift
//  HereEventCaseStudy
//
//  Created by Fatih Tufan on 31.03.2026.
//

import SwiftUI

struct WalletBalanceCard: View {
    // MARK: - Properties

    let balance: Decimal
    let currency: String
    let onTopUpTapped: () -> Void

    // MARK: - Body

    var body: some View {
        VStack(alignment: .leading, spacing: Dimens.Spacing.lg) {
            Text(UIStrings.Dashboard.currentBalance)
                .font(.bodyEmphasis)
                .foregroundStyle(Color.textInverse.opacity(0.9))

            Text(balance.asCurrency(code: currency))
                .font(.amountLarge)
                .foregroundStyle(Color.textInverse)

            Button(UIStrings.Dashboard.topUp, action: onTopUpTapped)
                .font(.action)
                .buttonStyle(.borderedProminent)
                .tint(Color.textInverse)
                .foregroundStyle(Color.brandPrimary)
        }
        .padding(Dimens.Insets.balanceCard)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            LinearGradient(
                colors: [Color.brandPrimary, Color.brandPrimaryDark],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .clipShape(RoundedRectangle(cornerRadius: Dimens.Radius.balanceCard, style: .continuous))
        .shadow(color: Color.shadowColor, radius: Dimens.Shadow.radius, x: 0, y: Dimens.Shadow.yOffset)
    }
}
