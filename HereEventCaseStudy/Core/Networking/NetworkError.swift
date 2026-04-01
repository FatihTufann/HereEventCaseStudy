//
//  NetworkError.swift
//  HereEventCaseStudy
//
//  Created by Fatih Tufan on 31.03.2026.
//

import Foundation

/// Unified networking errors surfaced by the core network layer.
enum NetworkError: LocalizedError {
    /// Request could not be created due to malformed URL/components.
    case invalidURL
    /// Response was missing HTTP metadata or was not an HTTP response.
    case invalidResponse
    /// Server returned a non-success HTTP status code.
    case httpStatusCode(Int)
    /// Mock payload mapping is missing for the requested route.
    case payloadNotFound(String)

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Could not create request URL."
        case .invalidResponse:
            return "The server returned an invalid response."
        case .httpStatusCode(let statusCode):
            return "Request failed with status code \(statusCode)."
        case .payloadNotFound(let path):
            return "No mock payload mapped for route: \(path)"
        }
    }
}
