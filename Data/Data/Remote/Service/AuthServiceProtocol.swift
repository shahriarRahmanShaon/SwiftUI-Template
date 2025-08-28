//
//  AuthServiceProtocol.swift
//  Data
//
//  Created by Shahriar Rahman Shaon on 28/8/25.
//

import Foundation
import Combine

/// Protocol for authentication service
public protocol AuthServiceProtocol {
    /// Login with credentials
    /// - Parameter request: Login request
    /// - Returns: Publisher emitting AuthResponse or DataError
    func login(_ request: LoginRequest) -> AnyPublisher<AuthResponse, DataError>
    
    /// Register new user
    /// - Parameter request: Register request
    /// - Returns: Publisher emitting AuthResponse or DataError
    func register(_ request: RegisterRequest) -> AnyPublisher<AuthResponse, DataError>
    
    /// Logout current user
    /// - Returns: Publisher emitting AuthResponse or DataError
    func logout() -> AnyPublisher<AuthResponse, DataError>
    
    /// Refresh access token
    /// - Parameter request: Refresh token request
    /// - Returns: Publisher emitting AuthResponse or DataError
    func refreshToken(_ request: RefreshTokenRequest) -> AnyPublisher<AuthResponse, DataError>
    
    /// Update user profile
    /// - Parameter request: Update profile request
    /// - Returns: Publisher emitting AuthResponse or DataError
    func updateProfile(_ request: UpdateProfileRequest) -> AnyPublisher<AuthResponse, DataError>
    
    /// Change password
    /// - Parameter request: Change password request
    /// - Returns: Publisher emitting AuthResponse or DataError
    func changePassword(_ request: ChangePasswordRequest) -> AnyPublisher<AuthResponse, DataError>
    
    /// Get current user profile
    /// - Returns: Publisher emitting AuthResponse or DataError
    func getCurrentUser() -> AnyPublisher<AuthResponse, DataError>
    
    /// Forgot password
    /// - Parameter email: User email
    /// - Returns: Publisher emitting AuthResponse or DataError
    func forgotPassword(email: String) -> AnyPublisher<AuthResponse, DataError>
    
    /// Reset password
    /// - Parameters:
    ///   - token: Reset token
    ///   - newPassword: New password
    /// - Returns: Publisher emitting AuthResponse or DataError
    func resetPassword(token: String, newPassword: String) -> AnyPublisher<AuthResponse, DataError>
    
    /// Verify email
    /// - Parameter token: Verification token
    /// - Returns: Publisher emitting AuthResponse or DataError
    func verifyEmail(token: String) -> AnyPublisher<AuthResponse, DataError>
    
    /// Resend verification email
    /// - Parameter email: User email
    /// - Returns: Publisher emitting AuthResponse or DataError
    func resendVerification(email: String) -> AnyPublisher<AuthResponse, DataError>
}
