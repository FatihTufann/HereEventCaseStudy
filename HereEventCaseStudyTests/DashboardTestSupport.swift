//
//  DashboardTestSupport.swift
//  HereEventCaseStudyTests
//
//  Created by Fatih Tufan on 31.03.2026.
//

import Foundation
@testable import HereEventCaseStudy

struct InMemoryDashboardLoader: DashboardJSONLoading {
    let dashboards: [String: WalletDashboardResponseDTO]

    func loadDashboardResponse(named resourceName: String) throws -> WalletDashboardResponseDTO {
        guard let dashboard = dashboards[resourceName] else {
            throw DashboardDataError.resourceNotFound(resourceName)
        }
        return dashboard
    }
}

enum DashboardFixture {
    static let loaded: WalletDashboard = makeDashboard(
        transactionIDsInOrder: ["txn_02", "txn_01"]
    )

    static let loadedUnsorted: WalletDashboard = makeDashboard(
        transactionIDsInOrder: ["txn_01", "txn_02", "txn_03"]
    )

    static let empty = WalletDashboard(
        wallet: Wallet(
            id: "wallet_empty",
            currency: "TRY",
            balance: 0,
            createdAt: Date(timeIntervalSince1970: 1_700_000_000)
        ),
        children: [],
        recentTransactions: []
    )

    static let loadedResponse: WalletDashboardResponseDTO = makeResponse(from: loaded)
    static let loadedUnsortedResponse: WalletDashboardResponseDTO = makeResponse(from: loadedUnsorted)
    static let emptyResponse: WalletDashboardResponseDTO = makeResponse(from: empty)

    private static func makeDashboard(transactionIDsInOrder ids: [String]) -> WalletDashboard {
        let transactionsByID: [String: WalletTransaction] = [
            "txn_01": WalletTransaction(
                id: "txn_01",
                type: .expense,
                category: "cafeteria",
                description: "School Cafeteria - Elif",
                amount: -45,
                currency: "TRY",
                date: date(2026, 3, 25, 12, 0, 0),
                childID: "child_1",
                status: "completed"
            ),
            "txn_02": WalletTransaction(
                id: "txn_02",
                type: .income,
                category: "topup",
                description: "Wallet Top-Up",
                amount: 500,
                currency: "TRY",
                date: date(2026, 3, 28, 9, 0, 0),
                childID: nil,
                status: "completed"
            ),
            "txn_03": WalletTransaction(
                id: "txn_03",
                type: .expense,
                category: "event",
                description: "Science Fair Registration - Can",
                amount: -75,
                currency: "TRY",
                date: date(2026, 3, 28, 9, 0, 0),
                childID: "child_1",
                status: "completed"
            )
        ]

        return WalletDashboard(
            wallet: Wallet(
                id: "wallet_1",
                currency: "TRY",
                balance: 1500,
                createdAt: date(2026, 3, 1, 8, 0, 0)
            ),
            children: [
                ChildProfile(
                    id: "child_1",
                    firstName: "Elif",
                    lastName: "Yilmaz",
                    avatarURL: nil,
                    age: 12,
                    grade: "7th Grade",
                    walletBalance: 300,
                    schoolName: "Test School"
                )
            ],
            recentTransactions: ids.compactMap { transactionsByID[$0] }
        )
    }

    private static func makeResponse(from dashboard: WalletDashboard) -> WalletDashboardResponseDTO {
        WalletDashboardResponseDTO(
            wallet: WalletDTO(
                id: dashboard.wallet.id,
                currency: dashboard.wallet.currency,
                balance: dashboard.wallet.balance,
                createdAt: dashboard.wallet.createdAt
            ),
            children: dashboard.children.map {
                ChildProfileDTO(
                    id: $0.id,
                    firstName: $0.firstName,
                    lastName: $0.lastName,
                    avatarURL: $0.avatarURL,
                    age: $0.age,
                    grade: $0.grade,
                    walletBalance: $0.walletBalance,
                    schoolName: $0.schoolName
                )
            },
            recentTransactions: dashboard.recentTransactions.map {
                WalletTransactionDTO(
                    id: $0.id,
                    type: $0.type.rawValue,
                    category: $0.category,
                    description: $0.description,
                    amount: $0.amount,
                    currency: $0.currency,
                    date: $0.date,
                    childID: $0.childID,
                    status: $0.status
                )
            }
        )
    }

    private static func date(
        _ year: Int,
        _ month: Int,
        _ day: Int,
        _ hour: Int,
        _ minute: Int,
        _ second: Int
    ) -> Date {
        var components = DateComponents()
        components.calendar = Calendar(identifier: .gregorian)
        components.timeZone = TimeZone(secondsFromGMT: 0)
        components.year = year
        components.month = month
        components.day = day
        components.hour = hour
        components.minute = minute
        components.second = second
        return components.date ?? Date(timeIntervalSince1970: 0)
    }
}

enum TestError: LocalizedError {
    case simulated

    var errorDescription: String? {
        "Simulated test error"
    }
}

@MainActor
final class SpyDashboardService: DashboardServiceProtocol {
    private(set) var fetchCallCount = 0
    private var results: [Result<WalletDashboard, Error>]

    init(results: [Result<WalletDashboard, Error>]) {
        self.results = results
    }

    func fetchDashboard() async throws -> WalletDashboard {
        fetchCallCount += 1
        guard !results.isEmpty else { return DashboardFixture.loaded }

        let next = results.removeFirst()
        switch next {
        case .success(let dashboard):
            return dashboard
        case .failure(let error):
            throw error
        }
    }
}

final class NetworkProtocolSpy: NetworkProtocol {
    private(set) var requestedPath: String?
    private let stubbedResponse: WalletDashboardResponseDTO

    init(stubbedResponse: WalletDashboardResponseDTO) {
        self.stubbedResponse = stubbedResponse
    }

    func request<T: Decodable>(endpoint: Endpoint) async throws -> T {
        requestedPath = endpoint.path
        guard let typed = stubbedResponse as? T else {
            throw TestError.simulated
        }
        return typed
    }
}

struct SlowDashboardService: DashboardServiceProtocol {
    let delayNanoseconds: UInt64

    init(delayNanoseconds: UInt64 = 5_000_000_000) {
        self.delayNanoseconds = delayNanoseconds
    }

    func fetchDashboard() async throws -> WalletDashboard {
        try await Task.sleep(nanoseconds: delayNanoseconds)
        return DashboardFixture.loaded
    }
}
