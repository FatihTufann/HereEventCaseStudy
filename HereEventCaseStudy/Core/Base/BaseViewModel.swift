//
//  BaseViewModel.swift
//  HereEventCaseStudy
//
//  Created by Fatih Tufan on 31.03.2026.
//

import Foundation
import Combine

/// Generic base class for screen view models that expose a unified `ViewState`.
@MainActor
class BaseViewModel<Value>: ObservableObject {
    // MARK: - State

    /// Current lifecycle state of the screen.
    @Published private(set) var state: ViewState<Value> = .idle

    // MARK: - State Mutations

    /// Sets state to idle.
    func setIdle() {
        state = .idle
    }

    /// Sets state to loading.
    func setLoading() {
        state = .loading
    }

    /// Sets state to success with associated payload.
    func setSuccess(_ value: Value) {
        state = .success(value)
    }

    /// Sets state to failure with associated error.
    func setFailure(_ error: Error) {
        state = .failure(error)
    }
}
