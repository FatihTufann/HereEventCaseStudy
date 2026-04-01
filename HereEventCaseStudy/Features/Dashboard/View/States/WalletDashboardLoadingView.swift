//
//  WalletDashboardLoadingView.swift
//  HereEventCaseStudy
//
//  Created by Fatih Tufan on 31.03.2026.
//

import SwiftUI

struct WalletDashboardLoadingView: View {
    // MARK: - Body

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Dimens.Spacing.xl) {
                balanceSkeleton
                linkedChildrenSkeleton
                transactionsSkeleton
            }
            .padding(Dimens.Insets.screen)
        }
    }

    // MARK: - Sections

    private var balanceSkeleton: some View {
        VStack(alignment: .leading, spacing: Dimens.Spacing.lg) {
            SkeletonRect(width: 120, height: 14)
            SkeletonRect(width: 170, height: 34)
            SkeletonRect(width: 84, height: 34)
        }
        .padding(Dimens.Insets.balanceCard)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.surfaceElevated)
        .clipShape(RoundedRectangle(cornerRadius: Dimens.Radius.balanceCard, style: .continuous))
        .shimmer()
    }

    private var linkedChildrenSkeleton: some View {
        VStack(alignment: .leading, spacing: Dimens.Spacing.md) {
            SkeletonRect(width: 140, height: 18)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: Dimens.Spacing.md) {
                    ForEach(0..<3, id: \.self) { _ in
                        childCardSkeleton
                    }
                }
                .padding(.vertical, Dimens.Spacing.xs)
            }
        }
    }

    private var childCardSkeleton: some View {
        VStack(alignment: .leading, spacing: Dimens.Spacing.md) {
            HStack(spacing: Dimens.Spacing.compact) {
                SkeletonCircle(size: Dimens.Icon.avatar)
                SkeletonRect(width: 100, height: 13)
            }

            SkeletonRect(width: 92, height: 18)
        }
        .padding(Dimens.Insets.card)
        .frame(width: Dimens.Size.childCardWidth, alignment: .leading)
        .background(Color.surfaceElevated)
        .clipShape(RoundedRectangle(cornerRadius: Dimens.Radius.childCard, style: .continuous))
        .shimmer()
    }

    private var transactionsSkeleton: some View {
        VStack(alignment: .leading, spacing: Dimens.Spacing.md) {
            HStack {
                SkeletonRect(width: 170, height: 18)
                Spacer()
                SkeletonRect(width: 70, height: 14)
            }

            VStack(spacing: Dimens.Spacing.compact) {
                ForEach(0..<5, id: \.self) { _ in
                    transactionRowSkeleton
                }
            }
        }
    }

    private var transactionRowSkeleton: some View {
        HStack(spacing: Dimens.Spacing.md) {
            SkeletonCircle(size: Dimens.Icon.transactionFrame)

            VStack(alignment: .leading, spacing: Dimens.Spacing.xs) {
                SkeletonRect(width: 160, height: 13)
                SkeletonRect(width: 96, height: 11)
            }

            Spacer()

            SkeletonRect(width: 74, height: 13)
        }
        .padding(Dimens.Insets.card)
        .frame(maxWidth: .infinity)
        .background(Color.surfaceElevated)
        .clipShape(RoundedRectangle(cornerRadius: Dimens.Radius.card, style: .continuous))
        .shimmer()
    }
}

// MARK: - Helpers

private struct SkeletonRect: View {
    let width: CGFloat
    let height: CGFloat

    var body: some View {
        RoundedRectangle(cornerRadius: Dimens.Radius.card, style: .continuous)
            .fill(Color.surfaceSecondary)
            .frame(width: width, height: height)
    }
}

private struct SkeletonCircle: View {
    let size: CGFloat

    var body: some View {
        Circle()
            .fill(Color.surfaceSecondary)
            .frame(width: size, height: size)
    }
}
