//
//  WalletDashboardView.swift
//  HereEventCaseStudy
//
//  Created by Fatih Tufan on 31.03.2026.
//

import SwiftUI

struct WalletDashboardView: View {
    // MARK: - Properties

    @ObservedObject private var viewModel: WalletDashboardViewModel
    @ObservedObject private var router: WalletDashboardRouter

    // MARK: - Initializer

    init(
        viewModel: WalletDashboardViewModel,
        router: WalletDashboardRouter
    ) {
        self.viewModel = viewModel
        self.router = router
    }

    // MARK: - Body

    var body: some View {
        NavigationStack(path: $router.path) {
            Group {
                switch viewModel.screenState {
                case .loading:
                    WalletDashboardLoadingView()
                case .loaded(let dashboard):
                    WalletDashboardContentView(dashboard: dashboard) {
                        await viewModel.retry()
                    } onTopUpTapped: {
                        viewModel.onTopUpTapped()
                    } onSeeAllTransactions: {
                        viewModel.didTapSeeAllTransactions()
                    } onChildTapped: { child in
                        viewModel.didTapChild(child)
                    } onTransactionTapped: { transaction in
                        viewModel.didTapTransaction(transaction)
                    }
                case .empty(let dashboard):
                    WalletDashboardEmptyView(dashboard: dashboard) {
                        await viewModel.retry()
                    } onTopUpTapped: {
                        viewModel.onTopUpTapped()
                    }
                case .error(let message):
                    WalletDashboardErrorView(message: message) {
                        Task {
                            await viewModel.retry()
                        }
                    }
                }
            }
            .background(Color.surfaceBackground.ignoresSafeArea())
            .navigationTitle(UIStrings.Dashboard.title)
            .navigationDestination(for: WalletDashboardRoute.self) { route in
                destinationView(for: route)
            }
        }
        .overlay(alignment: .bottom) {
            if let toastError = viewModel.toastError {
                Text(toastError)
                    .font(.bodyRegular)
                    .foregroundStyle(Color.textInverse)
                    .padding(.vertical, Dimens.Spacing.compact)
                    .padding(.horizontal, Dimens.Spacing.lg)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color.semanticError.opacity(0.92))
                    .clipShape(RoundedRectangle(cornerRadius: Dimens.Radius.card, style: .continuous))
                    .padding(.horizontal, Dimens.Insets.screen)
                    .padding(.bottom, Dimens.Spacing.lg)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        .animation(.easeInOut(duration: 0.2), value: viewModel.toastError)
        .task {
            await viewModel.loadIfNeeded()
        }
        .onDisappear {
            viewModel.onScreenDisappear()
        }
    }

    // MARK: - Navigation Destinations

    @ViewBuilder
    private func destinationView(for route: WalletDashboardRoute) -> some View {
        switch route {
        case .topUp:
            dashboardPlaceholderScreen(
                title: UIStrings.Dashboard.topUp,
                subtitle: "Top-up flow is outside Q1 scope and prepared as a placeholder route.",
                systemImage: "plus.circle.fill"
            )
        case .transactions:
            dashboardPlaceholderScreen(
                title: UIStrings.Dashboard.recentTransactions,
                subtitle: "Full transaction history screen is prepared as the next step.",
                systemImage: "list.bullet.rectangle.portrait.fill"
            )
        case .childDetails(let name):
            dashboardPlaceholderScreen(
                title: name,
                subtitle: "Child detail flow is prepared as the next step.",
                systemImage: "person.crop.circle.fill"
            )
        case .transactionDetails(let description):
            dashboardPlaceholderScreen(
                title: UIStrings.Dashboard.recentTransactions,
                subtitle: "Selected transaction: \(description)",
                systemImage: "doc.text.magnifyingglass"
            )
        }
    }

    private func dashboardPlaceholderScreen(
        title: String,
        subtitle: String,
        systemImage: String
    ) -> some View {
        VStack(spacing: Dimens.Spacing.md) {
            Image(systemName: systemImage)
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
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - Previews

#Preview("Loaded") {
    let module = WalletDashboardBuilder.makePreviewModule()
    WalletDashboardView(
        viewModel: module.viewModel,
        router: module.router
    )
}

#Preview("Empty") {
    let module = WalletDashboardBuilder.makePreviewModule(scenario: .empty)
    WalletDashboardView(
        viewModel: module.viewModel,
        router: module.router
    )
}

#Preview("Error") {
    let module = WalletDashboardBuilder.makePreviewModule(scenario: .error)
    WalletDashboardView(
        viewModel: module.viewModel,
        router: module.router
    )
}
