//
//  WalletDashboard.swift
//  HereEventCaseStudy
//
//  Created by Fatih Tufan on 31.03.2026.
//

import Foundation

struct WalletDashboard: Equatable {
    let wallet: Wallet
    let children: [ChildProfile]
    let recentTransactions: [WalletTransaction]

    static let empty = WalletDashboard(wallet: .empty, children: [], recentTransactions: [])

    var isEmptyState: Bool {
        recentTransactions.isEmpty
    }

    func normalized() -> WalletDashboard {
        let sortedTransactions = recentTransactions.sorted {
            if $0.date == $1.date {
                return $0.stableID > $1.stableID
            }
            return $0.date > $1.date
        }

        return WalletDashboard(
            wallet: wallet,
            children: children,
            recentTransactions: sortedTransactions
        )
    }
}

struct Wallet: Equatable {
    let id: String?
    let currency: String
    let balance: Decimal
    let createdAt: Date?

    static let empty = Wallet(id: nil, currency: "TRY", balance: 0, createdAt: nil)

    var displayCurrency: String {
        currency
    }

    var displayBalance: Decimal {
        balance
    }
}

struct ChildProfile: Equatable {
    let id: String?
    let firstName: String
    let lastName: String
    let avatarURL: URL?
    let age: Int?
    let grade: String?
    let walletBalance: Decimal
    let schoolName: String?

    var stableID: String {
        id ?? "\(firstName)-\(lastName)-\(walletBalance.description)"
    }

    var displayFirstName: String {
        firstName
    }

    var displayLastName: String {
        lastName
    }

    var displayWalletBalance: Decimal {
        walletBalance
    }

    var fullName: String {
        let name = "\(firstName) \(lastName)".trimmingCharacters(in: .whitespaces)
        return name.isEmpty ? "Unknown Child" : name
    }
}

struct WalletTransaction: Equatable {
    let id: String?
    let type: TransactionType
    let category: String?
    let description: String
    let amount: Decimal
    let currency: String
    let date: Date
    let childID: String?
    let status: String?

    var stableID: String {
        id ?? "\(description)-\(date.timeIntervalSince1970)-\(amount.description)"
    }

    var displayType: TransactionType {
        type
    }

    var displayDescription: String {
        description
    }

    var displayAmount: Decimal {
        amount
    }

    var displayCurrency: String {
        currency
    }

    var displayDate: Date {
        date
    }
}

enum TransactionType: String, Equatable {
    case income
    case expense
}
