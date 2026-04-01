//
//  HereEventCaseStudyApp.swift
//  HereEventCaseStudy
//
//  Created by Fatih Tufan on 31.03.2026.
//

import SwiftUI

@main
struct HereEventCaseStudyApp: App {
    private let dependencies = AppDependencies(networkManager: NetworkManager())

    var body: some Scene {
        WindowGroup {
            MainTabBuilder.make(dependencies: dependencies)
        }
    }
}
