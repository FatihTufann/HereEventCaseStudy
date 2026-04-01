//
//  DashboardWalletEndpoint.swift
//  HereEventCaseStudy
//
//  Created by Fatih Tufan on 31.03.2026.
//

import Foundation

enum DashboardWalletEndpoint: Endpoint {
    case walletDashboard
    case transactions(page: Int, limit: Int)

    var path: String {
        switch self {
        case .walletDashboard:
            return "/wallet/dashboard"
        case .transactions:
            return "/wallet/transactions"
        }
    }

    var method: HTTPMethod {
        .get
    }

    var parameters: [String: Any]? {
        switch self {
        case .walletDashboard:
            return nil
        case .transactions(let page, let limit):
            return [
                "page": page,
                "limit": limit
            ]
        }
    }

    var timeoutInterval: TimeInterval {
        switch self {
        case .walletDashboard:
            return 12
        case .transactions:
            return 15
        }
    }
}
