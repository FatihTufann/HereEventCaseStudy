//
//  BundleDashboardJSONLoader.swift
//  HereEventCaseStudy
//
//  Created by Fatih Tufan on 31.03.2026.
//

import Foundation

protocol DashboardJSONLoading {
    func loadDashboardResponse(named resourceName: String) throws -> WalletDashboardResponseDTO
}

struct BundleDashboardJSONLoader: DashboardJSONLoading {
    let bundle: Bundle

    init(bundle: Bundle = .main) {
        self.bundle = bundle
    }

    func loadDashboardResponse(named resourceName: String) throws -> WalletDashboardResponseDTO {
        guard let url = bundle.url(forResource: resourceName, withExtension: "json") else {
            throw DashboardDataError.resourceNotFound(resourceName)
        }

        let data = try Data(contentsOf: url)
        let decoder = JSONDecoder.apiDecoder()
        return try decoder.decode(WalletDashboardResponseDTO.self, from: data)
    }
}
