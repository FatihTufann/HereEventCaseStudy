//
//  DashboardService.swift
//  HereEventCaseStudy
//
//  Created by Fatih Tufan on 31.03.2026.
//

import Foundation

protocol DashboardServiceProtocol {
    func fetchDashboard() async throws -> WalletDashboard
}

final class DashboardService: DashboardServiceProtocol {
    private let networkManager: any NetworkProtocol

    init(networkManager: any NetworkProtocol) {
        self.networkManager = networkManager
    }

    func fetchDashboard() async throws -> WalletDashboard {
        let response: WalletDashboardResponseDTO = try await networkManager.request(
            endpoint: DashboardWalletEndpoint.walletDashboard
        )
        return response.toDomain().normalized()
    }
}
