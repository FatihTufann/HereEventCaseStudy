//
//  WalletDashboardRoute.swift
//  HereEventCaseStudy
//
//  Created by Fatih Tufan on 31.03.2026.
//

import Foundation

enum WalletDashboardRoute: Hashable {
    case topUp
    case transactions
    case childDetails(name: String)
    case transactionDetails(description: String)
}
