//
//  ApiClient.swift
//  Data
//
//  Created by Shahriar Rahman Shaon on 28/8/25.
//

import Foundation
import Combine
import domain_layer

/// Generic API client implementation - handles all error processing
public final class ApiClient: ApiClientProtocol {
    
    // MARK: - Properties
    public let baseURL: String
    public var customHeaders: [String: String] = [:]
    
    // MARK: - Private Properties
    private let session: URLSession
    private let jsonEncoder: JSONEncoder
    private let jsonDecoder: JSONDecoder
    
    // MARK: - Initialization
    public init(baseURL: String, session: URLSession = .shared) {
        self.baseURL = baseURL.trimmingCharacters(in: CharacterSet(charactersIn: "/"))
        self.session = session
        
        // Configure JSON encoder
        self.jsonEncoder = JSONEncoder()
        self.jsonEncoder.dateEncodingStrategy = .iso8601
        
        // Configure JSON decoder
        self.jsonDecoder = JSONDecoder()
        self.jsonDecoder.dateDecodingStrategy = .iso8601
        
        // Set default headers
        setupDefaultHeaders()
        
        Logger.info("ApiClient initialized with baseURL: \(self.baseURL)")
    }
    
    // MARK: - ApiClientProtocol Implementation
    
    public func get<T: Codable>(
        _ endpoint: String, 
        parameters: [String: Any]? = nil, 
        isAuthenticationRequired: Bool = true
    ) -> AnyPublisher<T, domain_layer.DataError> {
        return performRequest(
            method: "GET",
            endpoint: endpoint,
            parameters: parameters,
            body: nil,
            isAuthenticationRequired: isAuthenticationRequired
        )
    }
    
    public func post<T: Codable>(
        _ endpoint: String, 
        body: Encodable? = nil, 
        isAuthenticationRequired: Bool = true
    ) -> AnyPublisher<T, domain_layer.DataError> {
        return performRequest(
            method: "POST",
            endpoint: endpoint,
            parameters: nil,
            body: body,
            isAuthenticationRequired: isAuthenticationRequired
        )
    }
    
    public func put<T: Codable>(
        _ endpoint: String, 
        body: Encodable? = nil, 
        isAuthenticationRequired: Bool = true
    ) -> AnyPublisher<T, domain_layer.DataError> {
        return performRequest(
            method: "PUT",
            endpoint: endpoint,
            parameters: nil,
            body: body,
            isAuthenticationRequired: isAuthenticationRequired
        )
    }
    
    public func delete<T: Codable>(
        _ endpoint: String, 
        isAuthenticationRequired: Bool = true
    ) -> AnyPublisher<T, domain_layer.DataError> {
        return performRequest(
            method: "DELETE",
            endpoint: endpoint,
            parameters: nil,
            body: nil,
            isAuthenticationRequired: isAuthenticationRequired
        )
    }
    
    // MARK: - Private Methods
    
    /// Setup default headers for all requests
    private func setupDefaultHeaders() {
        customHeaders["Content-Type"] = "application/json"
        customHeaders["Accept"] = "application/json"
        customHeaders["User-Agent"] = createUserAgent()
    }
    
    /// Create user agent string
    private func createUserAgent() -> String {
        let appInfo = domain_layer.AppInfo.current()
        let systemVersion = ProcessInfo.processInfo.operatingSystemVersionString
        return "\(appInfo.name)/\(appInfo.version) (\(appInfo.platform.displayName); \(systemVersion))"
    }
    
    /// Get authorization headers if needed
    private func getAuthorizationHeaders() -> [String: String] {
        // In a real app, this would get token from secure storage
        // For now, we'll use the bearer token if set
        var authHeaders: [String: String] = [:]
        
        // Check if we have a bearer token set
        if let authHeader = customHeaders["Authorization"] {
            authHeaders["Authorization"] = authHeader
        }
        
        return authHeaders
    }
    
    /// Core method to perform HTTP requests - handles ALL error processing
    private func performRequest<T: Codable>(
        method: String,
        endpoint: String,
        parameters: [String: Any]?,
        body: Encodable?,
        isAuthenticationRequired: Bool
    ) -> AnyPublisher<T, domain_layer.DataError> {
        
        // Build URL
        guard let url = buildURL(endpoint: endpoint, parameters: parameters) else {
            return Fail(error: domain_layer.DataError.network(domain_layer.NetworkError(statusCode: -1, message: "Invalid URL")))
                .eraseToAnyPublisher()
        }
        
        // Create request
        var request = URLRequest(url: url)
        request.httpMethod = method
        
        // Add default headers
        var allHeaders = customHeaders
        
        // Add auth headers if required
        if isAuthenticationRequired {
            let authHeaders = getAuthorizationHeaders()
            allHeaders.merge(authHeaders) { _, new in new }
        }
        
        // Set headers
        allHeaders.forEach { key, value in
            request.setValue(value, forHTTPHeaderField: key)
        }
        
        // Add body if provided
        if let body = body {
            do {
                request.httpBody = try jsonEncoder.encode(body)
            } catch {
                return Fail(error: domain_layer.DataError.parsing("Failed to encode request body: \(error.localizedDescription)"))
                    .eraseToAnyPublisher()
            }
        }
        
        // Log request
        Logger.logRequest(
            method: method,
            url: url.absoluteString,
            headers: allHeaders,
            body: request.httpBody
        )
        
        // Perform request and handle ALL errors here
        return session.dataTaskPublisher(for: request)
            .tryMap { [weak self] data, response -> Data in
                guard let self = self else {
                    throw domain_layer.DataError.network(domain_layer.NetworkError(statusCode: -1, message: "ApiClient deallocated"))
                }
                
                return try self.processResponse(data: data, response: response, url: url)
            }
            .decode(type: T.self, decoder: jsonDecoder)
            .mapError { [weak self] error in
                self?.mapError(error, url: url) ?? domain_layer.DataError.parsing("Unknown error")
            }
            .eraseToAnyPublisher()
    }
    
    /// Build URL with endpoint and parameters
    private func buildURL(endpoint: String, parameters: [String: Any]?) -> URL? {
        let cleanEndpoint = endpoint.hasPrefix("/") ? String(endpoint.dropFirst()) : endpoint
        let urlString = "\(baseURL)/\(cleanEndpoint)"
        
        guard var urlComponents = URLComponents(string: urlString) else {
            return nil
        }
        
        // Add query parameters
        if let parameters = parameters, !parameters.isEmpty {
            urlComponents.queryItems = parameters.compactMap { key, value in
                URLQueryItem(name: key, value: String(describing: value))
            }
        }
        
        return urlComponents.url
    }
    
    /// Process HTTP response - handles all status codes and errors
    private func processResponse(data: Data, response: URLResponse, url: URL) throws -> Data {
        guard let httpResponse = response as? HTTPURLResponse else {
            throw domain_layer.DataError.network(domain_layer.NetworkError(statusCode: -1, message: "Invalid response type"))
        }
        
        // Log response
        Logger.logResponse(
            statusCode: httpResponse.statusCode,
            url: url.absoluteString,
            headers: httpResponse.allHeaderFields,
            data: data
        )
        
        // Handle different status codes
        if 200...299 ~= httpResponse.statusCode {
            // Success - return data (even if empty for DELETE operations)
            return data
        } else {
            // Error - extract message and throw appropriate error
            let errorMessage = extractErrorMessage(from: data) ?? 
                             HTTPURLResponse.localizedString(forStatusCode: httpResponse.statusCode)
            
            let networkError = domain_layer.NetworkError(
                statusCode: httpResponse.statusCode,
                message: errorMessage,
                data: data
            )
            
            // Map to appropriate domain_layer.DataError based on status code
            switch httpResponse.statusCode {
            case 401:
                throw domain_layer.DataError.authentication(domain_layer.AuthenticationError.unauthorized)
            case 403:
                throw domain_layer.DataError.authentication(domain_layer.AuthenticationError.unauthorized)
            case 422:
                if errorMessage.lowercased().contains("already exists") {
                    throw domain_layer.DataError.authentication(domain_layer.AuthenticationError.emailAlreadyExists)
                }
                throw domain_layer.DataError.network(networkError)
            default:
                throw domain_layer.DataError.network(networkError)
            }
        }
    }
    
    /// Extract error message from response data
    private func extractErrorMessage(from data: Data) -> String? {
        // Handle empty response body (like DELETE operations)
        guard !data.isEmpty else {
            return nil
        }
        
        do {
            if let json = try JSONSerialization.jsonObject(with: data) as? [String: Any] {
                // Try common error message keys (similar to your Dart implementation)
                let errorKeys = ["message", "error", "detail", "description", "error_description"]
                for key in errorKeys {
                    if let message = json[key] as? String {
                        return message
                    }
                }
                
                // Check for errors.error as array
                if let errors = json["errors"] as? [String: Any],
                   let errorArray = errors["error"] as? [String] {
                    return errorArray.joined(separator: ", ")
                }
                
                // Check for nested error objects
                if let errorObj = json["error"] as? [String: Any],
                   let message = errorObj["message"] as? String {
                    return message
                }
                
                return "Unknown error"
            }
        } catch {
            Logger.warning("Failed to parse error message from response: \(error.localizedDescription)")
        }
        
        return nil
    }
    
    /// Map various errors to domain_layer.DataError
    private func mapError(_ error: Error, url: URL) -> domain_layer.DataError {
        switch error {
        case let dataError as domain_layer.DataError:
            return dataError
            
        case let decodingError as DecodingError:
            let message = "JSON decoding failed: \(decodingError.localizedDescription)"
            Logger.error("Decoding error for \(url.absoluteString): \(message)")
            return domain_layer.DataError.parsing(message)
            
        case let urlError as URLError:
            let networkError = mapURLError(urlError)
            return domain_layer.DataError.network(networkError)
            
        default:
            Logger.error("Unknown error for \(url.absoluteString): \(error.localizedDescription)")
            return domain_layer.DataError.network(domain_layer.NetworkError(statusCode: -1, message: error.localizedDescription))
        }
    }
    
    /// Map URLError to domain_layer.NetworkError
    private func mapURLError(_ urlError: URLError) -> domain_layer.NetworkError {
        let statusCode: Int
        let message: String
        
        switch urlError.code {
        case .notConnectedToInternet, .networkConnectionLost:
            statusCode = -1009
            message = "No internet connection available"
            
        case .timedOut:
            statusCode = 408
            message = "Request timeout"
            
        case .cannotFindHost, .dnsLookupFailed:
            statusCode = -1003
            message = "Cannot find host"
            
        case .cannotConnectToHost:
            statusCode = -1004
            message = "Cannot connect to host"
            
        case .secureConnectionFailed:
            statusCode = -1200
            message = "Secure connection failed"
            
        case .serverCertificateUntrusted:
            statusCode = -1202
            message = "Server certificate untrusted"
            
        default:
            statusCode = urlError.errorCode
            message = urlError.localizedDescription
        }
        
        return domain_layer.NetworkError(statusCode: statusCode, message: message)
    }
}

// MARK: - Header Management
public extension ApiClient {
    
    /// Add or update a custom header
    /// - Parameters:
    ///   - value: Header value
    ///   - key: Header key
    func setHeader(_ value: String, forKey key: String) {
        customHeaders[key] = value
        Logger.debug("Set header: \(key) = \(value)")
    }
    
    /// Remove a custom header
    /// - Parameter key: Header key to remove
    func removeHeader(forKey key: String) {
        customHeaders.removeValue(forKey: key)
        Logger.debug("Removed header: \(key)")
    }
    
    /// Set authorization header with bearer token
    /// - Parameter token: Bearer token
    func setBearerToken(_ token: String) {
        setHeader("Bearer \(token)", forKey: "Authorization")
    }
    
    /// Remove authorization header
    func removeBearerToken() {
        removeHeader(forKey: "Authorization")
    }
    
    /// Clear all custom headers except defaults
    func clearCustomHeaders() {
        customHeaders.removeAll()
        setupDefaultHeaders()
        Logger.debug("Cleared all custom headers")
    }
}