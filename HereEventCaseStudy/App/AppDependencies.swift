//
//  AppDependencies.swift
//  HereEventCaseStudy
//
//  Created by Fatih Tufan on 31.03.2026.
//

import Foundation

/// Root dependency container used to wire app-wide services at startup.
final class AppDependencies {
    // MARK: - Properties

    /// Shared networking abstraction used by feature services.
    let networkManager: any NetworkProtocol

    // MARK: - Initializer

    /// - Parameter networkManager: Concrete network implementation injected by the app composition root.
    init(networkManager: any NetworkProtocol) {
        self.networkManager = networkManager
    }
}
