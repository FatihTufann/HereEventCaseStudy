//
//  WalletDashboardMapper.swift
//  HereEventCaseStudy
//
//  Created by Fatih Tufan on 31.03.2026.
//

import Foundation

extension WalletDashboardResponseDTO {
    func toDomain() -> WalletDashboard {
        WalletDashboard(
            wallet: wallet?.toDomain() ?? .empty,
            children: (children ?? []).map { $0.toDomain() },
            recentTransactions: (recentTransactions ?? []).map { $0.toDomain() }
        )
    }
}

private extension WalletDTO {
    func toDomain() -> Wallet {
        Wallet(
            id: id,
            currency: currency?.nonEmptyOrNil ?? "TRY",
            balance: balance ?? 0,
            createdAt: createdAt
        )
    }
}

private extension ChildProfileDTO {
    func toDomain() -> ChildProfile {
        ChildProfile(
            id: id,
            firstName: firstName?.nonEmptyOrNil ?? "",
            lastName: lastName?.nonEmptyOrNil ?? "",
            avatarURL: avatarURL,
            age: age,
            grade: grade?.nonEmptyOrNil,
            walletBalance: walletBalance ?? 0,
            schoolName: schoolName?.nonEmptyOrNil
        )
    }
}

private extension WalletTransactionDTO {
    func toDomain() -> WalletTransaction {
        WalletTransaction(
            id: id,
            type: TransactionType(rawValue: type?.lowercased() ?? "") ?? .expense,
            category: category?.nonEmptyOrNil,
            description: description?.nonEmptyOrNil ?? "Transaction",
            amount: amount ?? 0,
            currency: currency?.nonEmptyOrNil ?? "TRY",
            date: date ?? .distantPast,
            childID: childID?.nonEmptyOrNil,
            status: status?.nonEmptyOrNil
        )
    }
}

private extension String {
    var nonEmptyOrNil: String? {
        let trimmed = trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? nil : trimmed
    }
}
