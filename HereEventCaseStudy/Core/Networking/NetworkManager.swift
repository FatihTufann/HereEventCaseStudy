//
//  NetworkManager.swift
//  HereEventCaseStudy
//
//  Created by Fatih Tufan on 31.03.2026.
//

import Foundation

protocol NetworkProtocol {
    /// Performs the endpoint request and decodes the response body to `T`.
    func request<T: Decodable>(endpoint: Endpoint) async throws -> T
}

final class NetworkManager: NetworkProtocol {

    // MARK: - Retry Policy

    private enum RetryPolicy {
        static let maxRetryCount = 2
        static let baseDelayNanoseconds: UInt64 = 300_000_000
    }

    // MARK: - Public API

    func request<T: Decodable>(endpoint: Endpoint) async throws -> T {
        guard let request = createRequest(from: endpoint) else {
            AppLogger.error("Failed to create URLRequest for path: \(endpoint.path)")
            throw NetworkError.invalidURL
        }

        AppLogger.logRequest(request)

        do {
            let (data, response) = try await executeWithRetryIfNeeded(request: request, method: endpoint.method)

            guard let httpResponse = response as? HTTPURLResponse else {
                AppLogger.networkError("Invalid HTTP response for: \(request.url?.absoluteString ?? "N/A")")
                throw NetworkError.invalidResponse
            }

            AppLogger.logResponse(httpResponse, data: data)

            guard (200...299).contains(httpResponse.statusCode) else {
                AppLogger.networkError("HTTP \(httpResponse.statusCode) for: \(request.url?.absoluteString ?? "N/A")")
                throw NetworkError.httpStatusCode(httpResponse.statusCode)
            }

            let decoder = JSONDecoder.apiDecoder()

            do {
                return try decoder.decode(T.self, from: data)
            } catch {
                AppLogger.error("Decoding failed for: \(request.url?.absoluteString ?? "N/A")", error: error)
                throw error
            }
        } catch is CancellationError {
            AppLogger.debug("Request cancelled for: \(request.url?.absoluteString ?? "N/A")")
            throw CancellationError()
        } catch {
            AppLogger.networkError("Request failed for: \(request.url?.absoluteString ?? "N/A")")
            throw error
        }
    }
}

// MARK: - Request Building

private extension NetworkManager {

    private func createRequest(from endpoint: Endpoint) -> URLRequest? {
        guard var urlComponents = URLComponents(string: endpoint.baseURL) else {
            return nil
        }

        let normalizedBasePath = urlComponents.path.trimmingCharacters(in: CharacterSet(charactersIn: "/"))
        let normalizedEndpointPath = endpoint.path.trimmingCharacters(in: CharacterSet(charactersIn: "/"))
        let pathSegments = [normalizedBasePath, normalizedEndpointPath].filter { !$0.isEmpty }
        urlComponents.path = pathSegments.isEmpty ? "/" : "/\(pathSegments.joined(separator: "/"))"

        if endpoint.method == .get || endpoint.method == .delete {
            let queryItems = queryItems(from: endpoint.parameters)
            if !queryItems.isEmpty {
                urlComponents.queryItems = queryItems
            }
        }

        guard let url = urlComponents.url else {
            return nil
        }

        var request = URLRequest(url: url)
        request.httpMethod = endpoint.method.rawValue
        request.timeoutInterval = endpoint.timeoutInterval

        endpoint.header?.forEach { key, value in
            request.setValue(value, forHTTPHeaderField: key)
        }

        if endpoint.method == .post || endpoint.method == .put || endpoint.method == .patch {
            request.httpBody = requestBody(from: endpoint.parameters)
        }

        return request
    }

    private func queryItems(from parameters: [String: Any]?) -> [URLQueryItem] {
        guard let parameters else { return [] }

        return parameters
            .sorted { $0.key < $1.key }
            .compactMap { key, value in
                guard !(value is NSNull) else { return nil }
                return URLQueryItem(name: key, value: String(describing: value))
            }
    }

    private func requestBody(from parameters: [String: Any]?) -> Data? {
        guard let parameters else { return nil }
        guard JSONSerialization.isValidJSONObject(parameters) else { return nil }
        return try? JSONSerialization.data(withJSONObject: parameters, options: [])
    }

    private func executeWithRetryIfNeeded(request: URLRequest, method: HTTPMethod) async throws -> (Data, URLResponse) {
        var retryCount = 0

        while true {
            try Task.checkCancellation()

            do {
                return try await URLSession.shared.data(for: request)
            } catch is CancellationError {
                throw CancellationError()
            } catch let urlError as URLError where urlError.code == .cancelled {
                throw CancellationError()
            } catch {
                guard shouldRetry(error: error, method: method, retryCount: retryCount) else {
                    throw error
                }

                let delay = backoffDelayNanoseconds(for: retryCount)
                AppLogger.warning(
                    "Transient network error. Retrying \(request.url?.absoluteString ?? "N/A") in \(Double(delay) / 1_000_000_000)s."
                )

                retryCount += 1
                try Task.checkCancellation()
                try await Task.sleep(nanoseconds: delay)
            }
        }
    }

    private func shouldRetry(error: Error, method: HTTPMethod, retryCount: Int) -> Bool {
        guard method == .get else { return false }
        guard retryCount < RetryPolicy.maxRetryCount else { return false }
        guard let urlError = error as? URLError else { return false }

        switch urlError.code {
        case .timedOut, .notConnectedToInternet, .networkConnectionLost:
            return true
        default:
            return false
        }
    }

    private func backoffDelayNanoseconds(for retryCount: Int) -> UInt64 {
        let multiplier = UInt64(1 << retryCount)
        return RetryPolicy.baseDelayNanoseconds * multiplier
    }
}
