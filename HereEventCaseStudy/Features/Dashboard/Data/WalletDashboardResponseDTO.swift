//
//  WalletDashboardResponseDTO.swift
//  HereEventCaseStudy
//
//  Created by Fatih Tufan on 31.03.2026.
//

import Foundation

struct WalletDashboardResponseDTO: Decodable {
    let wallet: WalletDTO?
    let children: [ChildProfileDTO]?
    let recentTransactions: [WalletTransactionDTO]?

    enum CodingKeys: String, CodingKey {
        case wallet
        case children
        case recentTransactions = "recent_transactions"
    }
}

struct WalletDTO: Decodable {
    let id: String?
    let currency: String?
    let balance: Decimal?
    let createdAt: Date?

    enum CodingKeys: String, CodingKey {
        case id
        case currency
        case balance
        case createdAt = "created_at"
    }
}

struct ChildProfileDTO: Decodable {
    let id: String?
    let firstName: String?
    let lastName: String?
    let avatarURL: URL?
    let age: Int?
    let grade: String?
    let walletBalance: Decimal?
    let schoolName: String?

    enum CodingKeys: String, CodingKey {
        case id
        case firstName = "first_name"
        case lastName = "last_name"
        case avatarURL = "avatar_url"
        case age
        case grade
        case walletBalance = "wallet_balance"
        case schoolName = "school_name"
    }
}

struct WalletTransactionDTO: Decodable {
    let id: String?
    let type: String?
    let category: String?
    let description: String?
    let amount: Decimal?
    let currency: String?
    let date: Date?
    let childID: String?
    let status: String?

    enum CodingKeys: String, CodingKey {
        case id
        case type
        case category
        case description
        case amount
        case currency
        case date
        case childID = "child_id"
        case status
    }
}
