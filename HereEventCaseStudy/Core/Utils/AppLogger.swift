//
//  AppLogger.swift
//  HereEventCaseStudy
//
//  Created by Fatih Tufan on 31.03.2026.
//

import Foundation
import os.log

/// Centralized logger for the application using os.log
enum AppLogger {
    // MARK: - Properties

    private static let subsystem = Bundle.main.bundleIdentifier ?? "com.hereevent.case"

    // MARK: - Categories

    private static let networkLogger = Logger(subsystem: subsystem, category: "Network")
    private static let uiLogger = Logger(subsystem: subsystem, category: "UI")
    private static let debugLogger = Logger(subsystem: subsystem, category: "Debug")
    private static let errorLogger = Logger(subsystem: subsystem, category: "Error")

    // MARK: - Public API

    static func network(_ message: String) {
        networkLogger.info("\(message, privacy: .private)")
    }

    static func networkError(_ message: String) {
        networkLogger.error("\(message, privacy: .private)")
    }

    /// Log UI lifecycle or events
    static func ui(_ message: String) {
        uiLogger.info("\(message, privacy: .private)")
    }

    /// Log general debug information
    static func debug(_ message: String) {
        debugLogger.debug("\(message, privacy: .private)")
    }

    /// Log informative messages
    static func info(_ message: String) {
        debugLogger.info("\(message, privacy: .private)")
    }

    /// Log warnings
    static func warning(_ message: String) {
        debugLogger.warning("\(message, privacy: .private)")
    }

    /// Log errors
    static func error(_ message: String, error: Error? = nil) {
        if let error = error {
            errorLogger.error(
                "\(message, privacy: .private) - Error: \(error.localizedDescription, privacy: .private)"
            )
        } else {
            errorLogger.error("\(message, privacy: .private)")
        }
    }

    // MARK: - Detailed Network Logging (Debug Only)

    static func logRequest(_ request: URLRequest) {
        let method = request.httpMethod ?? "UNKNOWN"
        let url = request.url?.absoluteString ?? "N/A"

        network("[REQUEST] \(method) \(url)")

        #if DEBUG
        var log = "\n[REQUEST] \(method) \(url)"
        if let headers = request.allHTTPHeaderFields, !headers.isEmpty {
            log += "\nHeaders: \(redactedHeaders(headers))"
        }
        if let body = request.httpBody, let bodyString = String(data: body, encoding: .utf8) {
            log += "\nBody: \(bodyString)"
        }
        print(log)
        #endif
    }

    /// Detailed logging for network responses (Status, Body) - DEBUG only
    static func logResponse(_ response: HTTPURLResponse, data: Data) {
        let statusCode = response.statusCode
        let url = response.url?.absoluteString ?? "N/A"
        let isSuccess = (200...299).contains(statusCode)
        if isSuccess {
            network("[RESPONSE] \(statusCode) \(url)")
        } else {
            networkError("[RESPONSE] \(statusCode) \(url)")
        }
        #if DEBUG
        var log = "\n[RESPONSE] \(statusCode) \(url)"
        if let jsonObject = try? JSONSerialization.jsonObject(with: data),
           let prettyData = try? JSONSerialization.data(withJSONObject: jsonObject, options: .prettyPrinted),
           let prettyString = String(data: prettyData, encoding: .utf8) {
            log += "\nBody: \(prettyString)"
        } else if let bodyString = String(data: data, encoding: .utf8) {
            log += "\nBody: \(bodyString)"
        }
        print(log)
        #endif
    }

    private static func redactedHeaders(_ headers: [String: String]) -> [String: String] {
        var sanitized = headers
        let sensitiveKeys = ["authorization", "cookie", "set-cookie", "x-api-key", "token"]

        for key in headers.keys where sensitiveKeys.contains(key.lowercased()) {
            sanitized[key] = "<redacted>"
        }

        return sanitized
    }
}
