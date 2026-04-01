//
//  MainTabBuilder.swift
//  HereEventCaseStudy
//
//  Created by Fatih Tufan on 31.03.2026.
//

import SwiftUI

enum MainTabBuilder {
    @MainActor
    static func make(dependencies: AppDependencies) -> MainTabView {
        let walletDashboardModule = WalletDashboardBuilder.makeModule(
            dependencies: dependencies
        )
        return MainTabView(
            walletDashboardViewModel: walletDashboardModule.viewModel,
            walletDashboardRouter: walletDashboardModule.router
        )
    }

    @MainActor
    static func makePreview() -> MainTabView {
        let module = WalletDashboardBuilder.makePreviewModule()
        return MainTabView(
            walletDashboardViewModel: module.viewModel,
            walletDashboardRouter: module.router
        )
    }
}
