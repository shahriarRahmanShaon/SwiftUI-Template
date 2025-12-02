//
//  AuthResponse.swift
//  Data
//
//  Created by Shahriar Rahman Shaon on 28/8/25.
//

import Foundation
import UIKit

// MARK: - AuthResponse
/// Response model for authentication endpoints
public struct AuthResponse: Codable {
    public let success: Bool
    public let message: String?
    public let data: AuthData?
    public let errors: [String]?
    
    public init(success: Bool, message: String? = nil, data: AuthData? = nil, errors: [String]? = nil) {
        self.success = success
        self.message = message
        self.data = data
        self.errors = errors
    }
}

// MARK: - AuthData
/// Authentication data contained in AuthResponse
public struct AuthData: Codable {
    public let user: UserResponse
    public let tokens: TokenResponse
    
    public init(user: UserResponse, tokens: TokenResponse) {
        self.user = user
        self.tokens = tokens
    }
}

// MARK: - UserResponse
/// User information in authentication response
public struct UserResponse: Codable {
    public let id: String
    public let email: String?
    public let name: String?
    public let firstName: String?
    public let lastName: String?
    public let avatar: String?
    public let isVerified: Bool?
    public let createdAt: String?
    public let updatedAt: String?
    
    public init(
        id: String,
        email: String? = nil,
        name: String? = nil,
        firstName: String? = nil,
        lastName: String? = nil,
        avatar: String? = nil,
        isVerified: Bool? = nil,
        createdAt: String? = nil,
        updatedAt: String? = nil
    ) {
        self.id = id
        self.email = email
        self.name = name
        self.firstName = firstName
        self.lastName = lastName
        self.avatar = avatar
        self.isVerified = isVerified
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
    
    /// Computed display name
    public var displayName: String? {
        if let name = name, !name.isEmpty {
            return name
        }
        
        let firstNamePart = firstName ?? ""
        let lastNamePart = lastName ?? ""
        
        if !firstNamePart.isEmpty || !lastNamePart.isEmpty {
            return "\(firstNamePart) \(lastNamePart)".trimmingCharacters(in: .whitespaces)
        }
        
        return email
    }
}

// MARK: - TokenResponse
/// Token information in authentication response
public struct TokenResponse: Codable {
    public let accessToken: String
    public let refreshToken: String
    public let tokenType: String?
    public let expiresIn: Int? // seconds
    public let expiresAt: String? // ISO date string
    public let scope: String?
    
    public init(
        accessToken: String,
        refreshToken: String,
        tokenType: String? = nil,
        expiresIn: Int? = nil,
        expiresAt: String? = nil,
        scope: String? = nil
    ) {
        self.accessToken = accessToken
        self.refreshToken = refreshToken
        self.tokenType = tokenType
        self.expiresIn = expiresIn
        self.expiresAt = expiresAt
        self.scope = scope
    }
    
    /// Calculate expiration date
    public var calculatedExpiresAt: Date {
        // Try to parse expiresAt first
        if let expiresAtString = expiresAt,
           let date = ISO8601DateFormatter().date(from: expiresAtString) {
            return date
        }
        
        // Fallback to calculating from expiresIn
        let secondsToAdd = TimeInterval(expiresIn ?? 3600) // Default 1 hour
        return Date().addingTimeInterval(secondsToAdd)
    }
}


