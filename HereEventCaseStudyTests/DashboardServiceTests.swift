//
//  DashboardServiceTests.swift
//  HereEventCaseStudyTests
//
//  Created by Fatih Tufan on 31.03.2026.
//

import XCTest
@testable import HereEventCaseStudy

final class DashboardServiceTests: XCTestCase {

    @MainActor
    func testFetchDashboard_UsesWalletDashboardEndpoint_AndReturnsNormalizedTransactions() async throws {
        let network = NetworkProtocolSpy(stubbedResponse: DashboardFixture.loadedUnsortedResponse)
        let service = DashboardService(networkManager: network)

        let dashboard = try await service.fetchDashboard()
        let requestedPath = network.requestedPath
        let sortedTransactionIDs = dashboard.recentTransactions.map(\.stableID)

        XCTAssertEqual(requestedPath, "/wallet/dashboard")
        XCTAssertEqual(sortedTransactionIDs, ["txn_03", "txn_02", "txn_01"])
    }
}
