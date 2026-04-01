//
//  ViewState.swift
//  HereEventCaseStudy
//
//  Created by Fatih Tufan on 31.03.2026.
//

import Foundation

/// Generic screen state model used by view models.
enum ViewState<Value> {
    /// Initial state before any action starts.
    case idle
    /// In-progress state while asynchronous work is running.
    case loading
    /// Success state that carries decoded/business data.
    case success(Value)
    /// Failure state that carries the surfaced error.
    case failure(Error)
}

// MARK: - Convenience Accessors

extension ViewState {

    /// Returns `true` when state is loading.
    var isLoading: Bool {
        if case .loading = self { return true }
        return false
    }

    /// Returns associated success value if present.
    var value: Value? {
        if case .success(let value) = self { return value }
        return nil
    }

    /// Returns associated failure error if present.
    var error: Error? {
        if case .failure(let error) = self { return error }
        return nil
    }
}
