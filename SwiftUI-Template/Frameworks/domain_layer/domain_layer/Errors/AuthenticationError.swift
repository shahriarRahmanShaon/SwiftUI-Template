//
//  AuthenticationError.swift
//  Data
//
//  Created by Shahriar Rahman Shaon on 28/8/25.
//

import Foundation

/// Authentication-specific errors
public enum AuthenticationError: String, Error, CaseIterable {
    case invalidCredentials = "invalid_credentials"
    case tokenExpired = "token_expired"
    case unauthorized = "unauthorized"
    case emailAlreadyExists = "email_already_exists"
    
    /// User-friendly error message
    public var localizedDescription: String {
        switch self {
        case .invalidCredentials:
            return "Invalid email or password. Please try again."
        case .tokenExpired:
            return "Your session has expired. Please log in again."
        case .unauthorized:
            return "You don't have permission to perform this action."
        case .emailAlreadyExists:
            return "An account with this email already exists."
        }
    }
    
    /// Check if error requires re-authentication
    public var requiresReauth: Bool {
        switch self {
        case .tokenExpired, .unauthorized:
            return true
        case .invalidCredentials, .emailAlreadyExists:
            return false
        }
    }
}
