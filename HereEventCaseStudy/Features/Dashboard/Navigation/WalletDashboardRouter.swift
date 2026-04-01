//
//  WalletDashboardRouter.swift
//  HereEventCaseStudy
//
//  Created by Fatih Tufan on 31.03.2026.
//

import SwiftUI
import Combine

@MainActor
final class WalletDashboardRouter: ObservableObject {
    @Published var path: [WalletDashboardRoute] = []

    func navigate(to route: WalletDashboardRoute) {
        path.append(route)
    }

    func reset() {
        path.removeAll()
    }
}
