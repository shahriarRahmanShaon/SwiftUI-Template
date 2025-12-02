//
//  UserSession.swift
//  Domain
//
//  Created by Shahriar Rahman Shaon on 28/8/25.
//

import Foundation

/// Represents a user session with authentication information
public struct UserSession: Codable, Equatable, Identifiable {
    
    // MARK: - Properties
    public let id: String
    public let userId: String
    public let accessToken: String
    public let refreshToken: String
    public let email: String?
    public let name: String?
    public let createdAt: Date
    public let expiresAt: Date
    
    // MARK: - Initialization
    public init(
        userId: String,
        accessToken: String,
        refreshToken: String,
        email: String? = nil,
        name: String? = nil,
        createdAt: Date = Date(),
        expiresAt: Date
    ) {
        self.id = UUID().uuidString
        self.userId = userId
        self.accessToken = accessToken
        self.refreshToken = refreshToken
        self.email = email
        self.name = name
        self.createdAt = createdAt
        self.expiresAt = expiresAt
    }
    
    // MARK: - Computed Properties
    
    /// Check if the session is valid (not expired)
    public var isValid: Bool {
        return Date() < expiresAt
    }
    
    /// Check if the session is expired
    public var isExpired: Bool {
        return !isValid
    }
    
    /// Time remaining until session expires
    public var timeUntilExpiration: TimeInterval {
        return expiresAt.timeIntervalSinceNow
    }
    
    /// Check if session will expire soon (within 5 minutes)
    public var willExpireSoon: Bool {
        return timeUntilExpiration < 300 // 5 minutes
    }
    
    /// Display name for the user
    public var displayName: String {
        return name ?? email ?? "User"
    }
    
    // MARK: - Methods
    
    /// Create a new session with updated tokens
    /// - Parameters:
    ///   - accessToken: New access token
    ///   - refreshToken: New refresh token
    ///   - expiresAt: New expiration date
    /// - Returns: New UserSession instance
    public func updatingTokens(
        accessToken: String,
        refreshToken: String,
        expiresAt: Date
    ) -> UserSession {
        return UserSession(
            userId: self.userId,
            accessToken: accessToken,
            refreshToken: refreshToken,
            email: self.email,
            name: self.name,
            createdAt: self.createdAt,
            expiresAt: expiresAt
        )
    }
    
    /// Create a new session with updated user information
    /// - Parameters:
    ///   - email: Updated email
    ///   - name: Updated name
    /// - Returns: New UserSession instance
    public func updatingUserInfo(
        email: String? = nil,
        name: String? = nil
    ) -> UserSession {
        return UserSession(
            userId: self.userId,
            accessToken: self.accessToken,
            refreshToken: self.refreshToken,
            email: email ?? self.email,
            name: name ?? self.name,
            createdAt: self.createdAt,
            expiresAt: self.expiresAt
        )
    }
}

// MARK: - CustomStringConvertible
extension UserSession: CustomStringConvertible {
    public var description: String {
        return "UserSession(userId: \(userId), email: \(email ?? "nil"), isValid: \(isValid))"
    }
}
