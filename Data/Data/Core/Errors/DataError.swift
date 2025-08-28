//
//  DataError.swift
//  Data
//
//  Created by Shahriar Rahman Shaon on 28/8/25.
//

import Foundation

/// Main error type for the data layer
public enum DataError: Error, Equatable {
    case network(NetworkError)
    case authentication(AuthenticationError)
    case location(LocationError)
    case parsing(String)
    case storage(String)
    
    /// User-friendly error message
    public var localizedDescription: String {
        switch self {
        case .network(let networkError):
            return networkError.localizedDescription
        case .authentication(let authError):
            return authError.localizedDescription
        case .location(let locationError):
            return locationError.localizedDescription
        case .parsing(let message):
            return "Data parsing error: \(message)"
        case .storage(let message):
            return "Storage error: \(message)"
        }
    }
    
    /// Debug description for logging
    public var debugDescription: String {
        switch self {
        case .network(let networkError):
            return "Network Error: \(networkError.debugDescription)"
        case .authentication(let authError):
            return "Authentication Error: \(authError.rawValue)"
        case .location(let locationError):
            return "Location Error: \(locationError.rawValue)"
        case .parsing(let message):
            return "Parsing Error: \(message)"
        case .storage(let message):
            return "Storage Error: \(message)"
        }
    }
}
