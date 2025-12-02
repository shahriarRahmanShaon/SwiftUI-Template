//
//  NetworkError.swift
//  Data
//
//  Created by Shahriar Rahman Shaon on 28/8/25.
//

import Foundation

/// Network-specific error information
public struct NetworkError: Error, Equatable {
    public let statusCode: Int
    public let message: String
    public let data: Data?
    
    public init(statusCode: Int, message: String, data: Data? = nil) {
        self.statusCode = statusCode
        self.message = message
        self.data = data
    }
    
    /// User-friendly error message
    public var localizedDescription: String {
        switch statusCode {
        case 400:
            return "Bad request: \(message)"
        case 401:
            return "Unauthorized: Please check your credentials"
        case 403:
            return "Forbidden: Access denied"
        case 404:
            return "Not found: The requested resource was not found"
        case 422:
            return "Validation error: \(message)"
        case 500...599:
            return "Server error: Please try again later"
        default:
            return message.isEmpty ? "Network error occurred" : message
        }
    }
    
    /// Debug description for logging
    public var debugDescription: String {
        var description = "HTTP \(statusCode): \(message)"
        if let data = data, let dataString = String(data: data, encoding: .utf8) {
            description += "\nResponse data: \(dataString)"
        }
        return description
    }
    
    /// Check if error is retryable
    public var isRetryable: Bool {
        return statusCode >= 500 || statusCode == 408 || statusCode == 429
    }
}

// MARK: - Common Network Errors
extension NetworkError {
    static let noInternetConnection = NetworkError(
        statusCode: -1009,
        message: "No internet connection available"
    )
    
    static let requestTimeout = NetworkError(
        statusCode: 408,
        message: "Request timeout"
    )
    
    static let serverUnavailable = NetworkError(
        statusCode: 503,
        message: "Server is temporarily unavailable"
    )
}
