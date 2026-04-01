//
//  DashboardMockService.swift
//  HereEventCaseStudy
//
//  Created by Fatih Tufan on 31.03.2026.
//

import Foundation

enum DashboardScenario {
    case loaded
    case empty
    case error

    var resourceName: String {
        switch self {
        case .loaded:
            return "wallet_loaded"
        case .empty:
            return "wallet_empty"
        case .error:
            return "wallet_loaded"
        }
    }
}

enum DashboardDataError: LocalizedError {
    case simulatedFailure
    case resourceNotFound(String)

    var errorDescription: String? {
        switch self {
        case .simulatedFailure:
            return "We could not load your wallet right now. Please try again."
        case .resourceNotFound(let name):
            return "Missing mock file: \(name).json"
        }
    }
}

struct DashboardMockService: DashboardServiceProtocol {
    private let scenario: DashboardScenario
    private let loader: DashboardJSONLoading
    private let simulatedDelayRange: ClosedRange<UInt64>

    init(
        scenario: DashboardScenario = .loaded,
        loader: DashboardJSONLoading = BundleDashboardJSONLoader(),
        simulatedDelayRange: ClosedRange<UInt64> = 700_000_000...1_200_000_000
    ) {
        self.scenario = scenario
        self.loader = loader
        self.simulatedDelayRange = simulatedDelayRange
    }

    func fetchDashboard() async throws -> WalletDashboard {
        let delay = UInt64.random(in: simulatedDelayRange)
        if delay > 0 {
            try await Task.sleep(nanoseconds: delay)
        }

        if scenario == .error {
            throw DashboardDataError.simulatedFailure
        }

        let response = try loader.loadDashboardResponse(named: scenario.resourceName)
        return response.toDomain().normalized()
    }
}
