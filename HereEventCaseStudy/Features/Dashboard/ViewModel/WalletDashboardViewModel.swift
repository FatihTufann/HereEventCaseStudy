//
//  WalletDashboardViewModel.swift
//  HereEventCaseStudy
//
//  Created by Fatih Tufan on 31.03.2026.
//

import Foundation
import Combine

enum WalletDashboardScreenState: Equatable {
    case loading
    case loaded(WalletDashboard)
    case empty(WalletDashboard)
    case error(String)
}

private enum LoadSource {
    case initial
    case retry
}

@MainActor
final class WalletDashboardViewModel: BaseViewModel<WalletDashboard> {

    // MARK: - Dependencies

    private let service: any DashboardServiceProtocol
    private let onRouteRequested: @MainActor (WalletDashboardRoute) -> Void

    // MARK: - UI Feedback

    /// Non-blocking error message shown as a toast when refresh fails while data is already visible.
    @Published private(set) var toastError: String?
    private var toastDismissTask: Task<Void, Never>?
    private var loadTask: Task<WalletDashboard, Error>?
    private var loadGeneration = 0

    // MARK: - Initialization

    init(
        service: any DashboardServiceProtocol,
        onRouteRequested: @escaping @MainActor (WalletDashboardRoute) -> Void = { _ in }
    ) {
        self.service = service
        self.onRouteRequested = onRouteRequested
    }

    // MARK: - UI State

    /// Maps the generic base state to dashboard-specific screen states.
    var screenState: WalletDashboardScreenState {
        switch state {
        case .idle, .loading:
            return .loading
        case .success(let dashboard):
            return dashboard.isEmptyState ? .empty(dashboard) : .loaded(dashboard)
        case .failure(let error):
            return .error(error.localizedDescription)
        }
    }
}

// MARK: - Lifecycle

extension WalletDashboardViewModel {

    func loadIfNeeded() async {
        guard case .idle = state else { return }
        await load(source: .initial)
    }
}

// MARK: - Actions

extension WalletDashboardViewModel {

    func retry() async {
        AppLogger.ui("Dashboard action: retry")
        await load(source: .retry)
    }

    func didTapSeeAllTransactions() {
        AppLogger.ui("Dashboard action: didTapSeeAllTransactions")
        onRouteRequested(.transactions)
    }

    func onTopUpTapped() {
        AppLogger.ui("Dashboard action: onTopUpTapped")
        onRouteRequested(.topUp)
    }

    func didTapChild(_ child: ChildProfile) {
        AppLogger.ui("Dashboard action: didTapChild - \(child.fullName)")
        onRouteRequested(.childDetails(name: child.fullName))
    }

    func didTapTransaction(_ transaction: WalletTransaction) {
        AppLogger.ui("Dashboard action: didTapTransaction - \(transaction.displayDescription)")
        onRouteRequested(.transactionDetails(description: transaction.displayDescription))
    }

    func onScreenDisappear() {
        cancelOngoingLoadIfNeeded()
    }
}

// MARK: - Private

private extension WalletDashboardViewModel {

    func load(source: LoadSource) async {
        let hasVisibleData = state.value != nil
        let shouldShowFullLoading = source == .initial || !hasVisibleData

        clearToast()
        cancelOngoingLoadIfNeeded(resetStateToIdle: false)

        if shouldShowFullLoading {
            setLoading()
        }

        loadGeneration += 1
        let generation = loadGeneration

        let task = Task { [service] in
            try await service.fetchDashboard()
        }
        loadTask = task

        do {
            let dashboard = try await task.value
            guard generation == loadGeneration else { return }
            setSuccess(dashboard)
        } catch is CancellationError {
            AppLogger.debug("Dashboard load cancelled.")
            guard generation == loadGeneration else { return }

            if shouldShowFullLoading {
                setIdle()
            }
        } catch {
            guard generation == loadGeneration else { return }
            if hasVisibleData && source == .retry {
                showToast(message: error.localizedDescription)
            } else {
                setFailure(error)
            }
        }

        if generation == loadGeneration {
            loadTask = nil
        }
    }

    func showToast(message: String) {
        toastDismissTask?.cancel()
        toastError = message

        toastDismissTask = Task { @MainActor [weak self] in
            try? await Task.sleep(nanoseconds: 2_500_000_000)
            guard !Task.isCancelled else { return }
            self?.toastError = nil
        }
    }

    func clearToast() {
        toastDismissTask?.cancel()
        toastDismissTask = nil
        toastError = nil
    }

    func cancelOngoingLoadIfNeeded(resetStateToIdle: Bool = true) {
        guard let loadTask else { return }
        loadTask.cancel()
        self.loadTask = nil
        loadGeneration += 1

        if resetStateToIdle, case .loading = state {
            setIdle()
        }
    }
}
