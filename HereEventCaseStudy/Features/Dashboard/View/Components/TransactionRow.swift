//
//  TransactionRow.swift
//  HereEventCaseStudy
//
//  Created by Fatih Tufan on 31.03.2026.
//

import SwiftUI

struct TransactionRow: View {
    // MARK: - Properties

    let transaction: WalletTransaction

    // MARK: - Styling

    private var amountColor: Color {
        transaction.displayType == .income ? Color.semanticSuccess : Color.semanticError
    }

    private var iconName: String {
        transaction.displayType == .income ? "arrow.down.circle.fill" : "arrow.up.circle.fill"
    }

    // MARK: - Body

    var body: some View {
        HStack(spacing: Dimens.Spacing.md) {
            Image(systemName: iconName)
                .font(.system(size: Dimens.Icon.transaction))
                .foregroundStyle(amountColor)
                .frame(width: Dimens.Icon.transactionFrame)

            VStack(alignment: .leading, spacing: Dimens.Spacing.xs) {
                Text(transaction.displayDescription)
                    .font(.bodyEmphasis)
                    .lineLimit(1)

                Text(transaction.displayDate.asTransactionDate())
                    .font(.bodySecondary)
                    .foregroundStyle(Color.textSecondary)
            }

            Spacer()

            Text(transaction.displayAmount.asSignedCurrency(code: transaction.displayCurrency))
                .font(.bodyEmphasis)
                .foregroundStyle(amountColor)
        }
        .padding(Dimens.Insets.card)
        .frame(maxWidth: .infinity)
        .background(Color.surfaceElevated)
        .clipShape(RoundedRectangle(cornerRadius: Dimens.Radius.card, style: .continuous))
    }
}
