//
//  AuthRepositoryProtocol.swift
//  Domain
//
//  Created by Shahriar Rahman Shaon on 28/8/25.
//

import Foundation
import Combine

/// Protocol defining authentication repository interface
public protocol AuthRepositoryProtocol {
    /// Login with email and password
    /// - Parameters:
    ///   - email: User email
    ///   - password: User password
    /// - Returns: Publisher emitting UserSession or DataError
    func login(email: String, password: String) -> AnyPublisher<UserSession, DataError>
    
    /// Register new user with email and password
    /// - Parameters:
    ///   - email: User email
    ///   - password: User password
    /// - Returns: Publisher emitting UserSession or DataError
    func register(email: String, password: String) -> AnyPublisher<UserSession, DataError>
    
    /// Get current user session
    /// - Returns: Publisher emitting UserSession or DataError
    func getCurrentUser() -> AnyPublisher<UserSession, DataError>
    
    /// Logout current user
    /// - Returns: Publisher emitting success status or DataError
    func logout() -> AnyPublisher<Bool, DataError>
    
    /// Check if user is logged in
    /// - Returns: Publisher emitting login status or DataError
    func isLoggedIn() -> AnyPublisher<Bool, DataError>
    
    /// Refresh user session token
    /// - Returns: Publisher emitting refreshed UserSession or DataError
    func refreshToken() -> AnyPublisher<UserSession, DataError>
    
    /// Update user profile information
    /// - Parameters:
    ///   - name: Updated name
    ///   - email: Updated email
    /// - Returns: Publisher emitting updated UserSession or DataError
    func updateProfile(name: String?, email: String?) -> AnyPublisher<UserSession, DataError>
    
    /// Change user password
    /// - Parameters:
    ///   - currentPassword: Current password
    ///   - newPassword: New password
    /// - Returns: Publisher emitting success status or DataError
    func changePassword(currentPassword: String, newPassword: String) -> AnyPublisher<Bool, DataError>
}
