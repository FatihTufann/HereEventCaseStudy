//
//  Endpoint.swift
//  HereEventCaseStudy
//
//  Created by Fatih Tufan on 31.03.2026.
//

import Foundation

/// Contract that defines every field required to build a request.
protocol Endpoint {
    /// Base host URL for the endpoint (environment-dependent).
    var baseURL: String { get }
    /// Route path, e.g. `/wallet/dashboard`.
    var path: String { get }
    /// HTTP method used by this endpoint.
    var method: HTTPMethod { get }
    /// Optional HTTP headers.
    var header: [String: String]? { get }
    /// Optional request params: query for GET/DELETE, body for POST/PUT/PATCH.
    var parameters: [String: Any]? { get }
    /// Request timeout in seconds.
    var timeoutInterval: TimeInterval { get }
}

extension Endpoint {
    /// Default environment base URL for all endpoints.
    var baseURL: String {
        AppEnvironment.apiBaseURL.absoluteString
    }

    /// Default JSON content-type header.
    var header: [String: String]? {
        ["Content-Type": "application/json"]
    }

    /// Default no-parameter request.
    var parameters: [String: Any]? {
        nil
    }

    /// Default timeout applied to URLRequest instances.
    var timeoutInterval: TimeInterval {
        15
    }
}
