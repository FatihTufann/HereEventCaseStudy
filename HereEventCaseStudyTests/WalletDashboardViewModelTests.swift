//
//  WalletDashboardViewModelTests.swift
//  HereEventCaseStudyTests
//
//  Created by Fatih Tufan on 31.03.2026.
//

import XCTest
@testable import HereEventCaseStudy

final class WalletDashboardViewModelTests: XCTestCase {

    @MainActor
    func testLoadIfNeeded_WithLoadedScenario_TransitionsToLoadedState() async {
        let service = DashboardMockService(
            scenario: .loaded,
            loader: InMemoryDashboardLoader(dashboards: [
                "wallet_loaded": DashboardFixture.loadedResponse,
                "wallet_empty": DashboardFixture.emptyResponse
            ]),
            simulatedDelayRange: 0...0
        )
        let viewModel = WalletDashboardViewModel(service: service)

        await viewModel.loadIfNeeded()

        guard case .loaded(let dashboard) = viewModel.screenState else {
            XCTFail("Expected loaded state")
            return
        }

        XCTAssertEqual(dashboard.recentTransactions.count, 2)
        XCTAssertEqual(dashboard.children.count, 1)
    }

    @MainActor
    func testLoadIfNeeded_WithEmptyScenario_TransitionsToEmptyState() async {
        let service = DashboardMockService(
            scenario: .empty,
            loader: InMemoryDashboardLoader(dashboards: [
                "wallet_loaded": DashboardFixture.loadedResponse,
                "wallet_empty": DashboardFixture.emptyResponse
            ]),
            simulatedDelayRange: 0...0
        )
        let viewModel = WalletDashboardViewModel(service: service)

        await viewModel.loadIfNeeded()

        guard case .empty(let dashboard) = viewModel.screenState else {
            XCTFail("Expected empty state")
            return
        }

        XCTAssertTrue(dashboard.recentTransactions.isEmpty)
    }

    @MainActor
    func testLoadIfNeeded_WithErrorScenario_TransitionsToErrorState() async {
        let service = DashboardMockService(
            scenario: .error,
            loader: InMemoryDashboardLoader(dashboards: [
                "wallet_loaded": DashboardFixture.loadedResponse,
                "wallet_empty": DashboardFixture.emptyResponse
            ]),
            simulatedDelayRange: 0...0
        )
        let viewModel = WalletDashboardViewModel(service: service)

        await viewModel.loadIfNeeded()

        guard case .error(let message) = viewModel.screenState else {
            XCTFail("Expected error state")
            return
        }

        XCTAssertFalse(message.isEmpty)
    }

    @MainActor
    func testLoadIfNeeded_WhenCalledTwice_FetchesOnlyOnce() async {
        let service = SpyDashboardService(results: [.success(DashboardFixture.loaded)])
        let viewModel = WalletDashboardViewModel(service: service)

        await viewModel.loadIfNeeded()
        await viewModel.loadIfNeeded()

        XCTAssertEqual(service.fetchCallCount, 1)
    }

    @MainActor
    func testRetry_AfterInitialFailure_FetchesAgainAndTransitionsToLoaded() async {
        let service = SpyDashboardService(results: [
            .failure(TestError.simulated),
            .success(DashboardFixture.loaded)
        ])
        let viewModel = WalletDashboardViewModel(service: service)

        await viewModel.loadIfNeeded()
        guard case .error = viewModel.screenState else {
            XCTFail("Expected error state after first attempt")
            return
        }

        await viewModel.retry()
        guard case .loaded = viewModel.screenState else {
            XCTFail("Expected loaded state after retry")
            return
        }

        XCTAssertEqual(service.fetchCallCount, 2)
    }

    @MainActor
    func testRetry_WhenExistingDataAndRequestFails_KeepsLoadedState() async {
        let service = SpyDashboardService(results: [
            .success(DashboardFixture.loaded),
            .failure(TestError.simulated)
        ])
        let viewModel = WalletDashboardViewModel(service: service)

        await viewModel.loadIfNeeded()
        guard case .loaded = viewModel.screenState else {
            XCTFail("Expected loaded state after initial success")
            return
        }

        await viewModel.retry()
        guard case .loaded = viewModel.screenState else {
            XCTFail("Expected loaded state to remain after retry failure")
            return
        }

        XCTAssertEqual(viewModel.toastError, TestError.simulated.localizedDescription)
        XCTAssertEqual(service.fetchCallCount, 2)
    }

    @MainActor
    func testRetry_WhenNoExistingDataAndRequestFails_TransitionsToErrorState() async {
        let service = SpyDashboardService(results: [
            .failure(TestError.simulated)
        ])
        let viewModel = WalletDashboardViewModel(service: service)

        await viewModel.retry()

        guard case .error(let message) = viewModel.screenState else {
            XCTFail("Expected error state when retry fails without prior data")
            return
        }

        XCTAssertEqual(message, TestError.simulated.localizedDescription)
        XCTAssertNil(viewModel.toastError)
    }

    @MainActor
    func testOnScreenDisappear_CancelsInFlightInitialLoad() async {
        let service = SlowDashboardService(delayNanoseconds: 10_000_000_000)
        let viewModel = WalletDashboardViewModel(service: service)

        let loadTask = Task {
            await viewModel.loadIfNeeded()
        }

        try? await Task.sleep(nanoseconds: 100_000_000)
        viewModel.onScreenDisappear()
        await loadTask.value

        guard case .idle = viewModel.state else {
            XCTFail("Expected idle state after cancellation")
            return
        }
    }
}
