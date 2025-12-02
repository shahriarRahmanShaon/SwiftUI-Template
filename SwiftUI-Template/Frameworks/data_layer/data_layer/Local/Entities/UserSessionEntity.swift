//
//  UserSessionEntity.swift
//  Data
//
//  Created by Shahriar Rahman Shaon on 28/8/25.
//

import Foundation
import Combine
import domain_layer

/// Storage entity for user session data
public struct UserSessionEntity: Codable, Equatable, SecureStorageEntity {
    
    // MARK: - Properties
    public let userId: String
    public let accessToken: String
    public let refreshToken: String
    public let email: String?
    public let name: String?
    public let createdAt: Date
    public let expiresAt: Date
    public let lastRefreshedAt: Date?
    
    // MARK: - Initialization
    public init(
        userId: String,
        accessToken: String,
        refreshToken: String,
        email: String? = nil,
        name: String? = nil,
        createdAt: Date = Date(),
        expiresAt: Date,
        lastRefreshedAt: Date? = nil
    ) {
        self.userId = userId
        self.accessToken = accessToken
        self.refreshToken = refreshToken
        self.email = email
        self.name = name
        self.createdAt = createdAt
        self.expiresAt = expiresAt
        self.lastRefreshedAt = lastRefreshedAt
    }
    
    /// Initialize from domain UserSession
    public init(from userSession: UserSession) {
        self.userId = userSession.userId
        self.accessToken = userSession.accessToken
        self.refreshToken = userSession.refreshToken
        self.email = userSession.email
        self.name = userSession.name
        self.createdAt = userSession.createdAt
        self.expiresAt = userSession.expiresAt
        self.lastRefreshedAt = nil
    }
    
    // MARK: - SecureStorageEntity Implementation
    public var storageKey: String {
        return "user_session_\(userId)"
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
    
    /// Check if tokens need refresh (expires within 10 minutes)
    public var needsTokenRefresh: Bool {
        return timeUntilExpiration < 600 // 10 minutes
    }
    
    /// Display name for the user
    public var displayName: String {
        return name ?? email ?? "User"
    }
    
    // MARK: - Methods
    
    /// Convert to domain UserSession
    public func toDomainModel() -> UserSession {
        return UserSession(
            userId: userId,
            accessToken: accessToken,
            refreshToken: refreshToken,
            email: email,
            name: name,
            createdAt: createdAt,
            expiresAt: expiresAt
        )
    }
    
    /// Create a new entity with updated tokens
    /// - Parameters:
    ///   - accessToken: New access token
    ///   - refreshToken: New refresh token
    ///   - expiresAt: New expiration date
    /// - Returns: New UserSessionEntity instance
    public func updatingTokens(
        accessToken: String,
        refreshToken: String,
        expiresAt: Date
    ) -> UserSessionEntity {
        return UserSessionEntity(
            userId: self.userId,
            accessToken: accessToken,
            refreshToken: refreshToken,
            email: self.email,
            name: self.name,
            createdAt: self.createdAt,
            expiresAt: expiresAt,
            lastRefreshedAt: Date()
        )
    }
    
    /// Create a new entity with updated user information
    /// - Parameters:
    ///   - email: Updated email
    ///   - name: Updated name
    /// - Returns: New UserSessionEntity instance
    public func updatingUserInfo(
        email: String? = nil,
        name: String? = nil
    ) -> UserSessionEntity {
        return UserSessionEntity(
            userId: self.userId,
            accessToken: self.accessToken,
            refreshToken: self.refreshToken,
            email: email ?? self.email,
            name: name ?? self.name,
            createdAt: self.createdAt,
            expiresAt: self.expiresAt,
            lastRefreshedAt: self.lastRefreshedAt
        )
    }
}

// MARK: - Static Methods
public extension UserSessionEntity {
    
    /// Get current user session from storage
    /// - Returns: Publisher emitting UserSessionEntity or DataError
    static func getCurrentSession() -> AnyPublisher<UserSessionEntity?, DataError> {
        return retrieveFromSecureStorage()
    }
    
    /// Save current user session
    /// - Parameter session: Session to save
    /// - Returns: Publisher emitting success or DataError
    static func saveCurrentSession(_ session: UserSessionEntity) -> AnyPublisher<Void, DataError> {
        return session.saveToSecureStorage()
    }
    
    /// Clear current user session
    /// - Returns: Publisher emitting success status or DataError
    static func clearCurrentSession() -> AnyPublisher<Bool, DataError> {
        // We need to get the current session first to know which key to delete
        return getCurrentSession()
            .flatMap { session -> AnyPublisher<Bool, DataError> in
                guard let session = session else {
                    return Just(false).setFailureType(to: DataError.self).eraseToAnyPublisher()
                }
                return session.deleteFromSecureStorage()
            }
            .eraseToAnyPublisher()
    }
    
    /// Check if user is logged in
    /// - Returns: Publisher emitting login status or DataError
    static func isUserLoggedIn() -> AnyPublisher<Bool, DataError> {
        return getCurrentSession()
            .map { session in
                guard let session = session else { return false }
                return session.isValid
            }
            .eraseToAnyPublisher()
    }
}

// MARK: - CustomStringConvertible
extension UserSessionEntity: CustomStringConvertible {
    public var description: String {
        return "UserSessionEntity(userId: \(userId), email: \(email ?? "nil"), isValid: \(isValid))"
    }
}
