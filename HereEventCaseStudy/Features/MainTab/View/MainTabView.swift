//
//  MainTabView.swift
//  HereEventCaseStudy
//
//  Created by Fatih Tufan on 31.03.2026.
//

import SwiftUI

struct MainTabView: View {
    // MARK: - Properties

    @StateObject private var walletDashboardViewModel: WalletDashboardViewModel
    @StateObject private var walletDashboardRouter: WalletDashboardRouter

    // MARK: - Initializer

    init(
        walletDashboardViewModel: WalletDashboardViewModel,
        walletDashboardRouter: WalletDashboardRouter
    ) {
        _walletDashboardViewModel = StateObject(wrappedValue: walletDashboardViewModel)
        _walletDashboardRouter = StateObject(wrappedValue: walletDashboardRouter)
    }

    // MARK: - Body

    var body: some View {
        TabView {
            walletTab
            activityTab
            profileTab
        }
        .tint(Color.brandPrimary)
    }

    // MARK: - Tabs

    private var walletTab: some View {
        WalletDashboardView(
            viewModel: walletDashboardViewModel,
            router: walletDashboardRouter
        )
            .tabItem {
                Label(UIStrings.MainTab.wallet, systemImage: "wallet.pass.fill")
            }
    }

    private var activityTab: some View {
        FeaturePlaceholderView(
            title: UIStrings.MainTab.activity,
            subtitle: UIStrings.MainTab.activitySubtitle
        )
        .tabItem {
            Label(UIStrings.MainTab.activity, systemImage: "clock.arrow.circlepath")
        }
    }

    private var profileTab: some View {
        FeaturePlaceholderView(
            title: UIStrings.MainTab.profile,
            subtitle: UIStrings.MainTab.profileSubtitle
        )
        .tabItem {
            Label(UIStrings.MainTab.profile, systemImage: "person.crop.circle")
        }
    }
}

// MARK: - Preview

#Preview {
    MainTabBuilder.makePreview()
}
