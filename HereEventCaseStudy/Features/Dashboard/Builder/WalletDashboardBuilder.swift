//
//  WalletDashboardBuilder.swift
//  HereEventCaseStudy
//
//  Created by Fatih Tufan on 31.03.2026.
//

import SwiftUI

struct WalletDashboardModule {
    let viewModel: WalletDashboardViewModel
    let router: WalletDashboardRouter
}

enum WalletDashboardBuilder {
    @MainActor
    static func makeModule(dependencies: AppDependencies) -> WalletDashboardModule {
        let service: any DashboardServiceProtocol = DashboardMockService(
            scenario: .loaded,
            simulatedDelayRange: 800_000_000...1_100_000_000
        )

        // Use this line when switching to the live API:
        // let service: any DashboardServiceProtocol = DashboardService(networkManager: dependencies.networkManager)
        let router = WalletDashboardRouter()
        let viewModel = WalletDashboardViewModel(service: service) { [weak router] route in
            router?.navigate(to: route)
        }

        return WalletDashboardModule(viewModel: viewModel, router: router)
    }

    @MainActor
    static func makePreviewModule(
        scenario: DashboardScenario = .loaded
    ) -> WalletDashboardModule {
        let service = DashboardMockService(scenario: scenario, simulatedDelayRange: 0...0)
        let router = WalletDashboardRouter()
        let viewModel = WalletDashboardViewModel(service: service) { [weak router] route in
            router?.navigate(to: route)
        }
        return WalletDashboardModule(viewModel: viewModel, router: router)
    }
}
