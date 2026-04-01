//
//  ChildCard.swift
//  HereEventCaseStudy
//
//  Created by Fatih Tufan on 31.03.2026.
//

import SwiftUI

struct ChildCard: View {
    // MARK: - Properties

    let child: ChildProfile
    let currency: String

    // MARK: - Body

    var body: some View {
        VStack(alignment: .leading, spacing: Dimens.Spacing.md) {
            HStack(spacing: Dimens.Spacing.compact) {
                Circle()
                    .fill(Color.brandPrimary.opacity(0.14))
                    .frame(width: Dimens.Icon.avatar, height: Dimens.Icon.avatar)
                    .overlay {
                        Text(initials)
                            .font(.bodySecondary.weight(.semibold))
                            .foregroundStyle(Color.brandPrimary)
                    }

                Text(child.fullName)
                    .font(.bodyEmphasis)
                    .lineLimit(1)
            }

            Text(child.displayWalletBalance.asCurrency(code: currency))
                .font(.sectionTitle)
        }
        .padding(Dimens.Insets.card)
        .frame(width: Dimens.Size.childCardWidth, alignment: .leading)
        .background(Color.surfaceElevated)
        .clipShape(RoundedRectangle(cornerRadius: Dimens.Radius.childCard, style: .continuous))
    }

    // MARK: - Helpers

    private var initials: String {
        let first = child.displayFirstName.first.map(String.init) ?? "?"
        let last = child.displayLastName.first.map(String.init) ?? ""
        return first + last
    }
}
