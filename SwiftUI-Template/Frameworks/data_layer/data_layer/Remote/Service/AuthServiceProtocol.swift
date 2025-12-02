//
//  AuthServiceProtocol.swift
//  Data
//
//  Created by Shahriar Rahman Shaon on 28/8/25.
//

import Foundation
import Combine
import domain_layer


/// Protocol for authentication service
public protocol AuthServiceProtocol {
    /// Login with credentials
    /// - Parameter request: Login request
    /// - Returns: Publisher emitting AuthResponse or domain_layer.DataError
    func login(_ request: LoginRequest) -> AnyPublisher<AuthResponse, domain_layer.DataError>
    
    /// Register new user
    /// - Parameter request: Register request
    /// - Returns: Publisher emitting AuthResponse or domain_layer.DataError
    func register(_ request: RegisterRequest) -> AnyPublisher<AuthResponse, domain_layer.DataError>
    
    /// Logout current user
    /// - Returns: Publisher emitting AuthResponse or domain_layer.DataError
    func logout() -> AnyPublisher<AuthResponse, domain_layer.DataError>
    
    /// Refresh access token
    /// - Parameter request: Refresh token request
    /// - Returns: Publisher emitting AuthResponse or domain_layer.DataError
    func refreshToken(_ request: RefreshTokenRequest) -> AnyPublisher<AuthResponse, domain_layer.DataError>
    
    /// Update user profile
    /// - Parameter request: Update profile request
    /// - Returns: Publisher emitting AuthResponse or domain_layer.DataError
    func updateProfile(_ request: UpdateProfileRequest) -> AnyPublisher<AuthResponse, domain_layer.DataError>
    
    /// Change password
    /// - Parameter request: Change password request
    /// - Returns: Publisher emitting AuthResponse or domain_layer.DataError
    func changePassword(_ request: ChangePasswordRequest) -> AnyPublisher<AuthResponse, domain_layer.DataError>
    
    /// Get current user profile
    /// - Returns: Publisher emitting AuthResponse or domain_layer.DataError
    func getCurrentUser() -> AnyPublisher<AuthResponse, domain_layer.DataError>
    
    /// Forgot password
    /// - Parameter email: User email
    /// - Returns: Publisher emitting AuthResponse or domain_layer.DataError
    func forgotPassword(email: String) -> AnyPublisher<AuthResponse, domain_layer.DataError>
    
    /// Reset password
    /// - Parameters:
    ///   - token: Reset token
    ///   - newPassword: New password
    /// - Returns: Publisher emitting AuthResponse or domain_layer.DataError
    func resetPassword(token: String, newPassword: String) -> AnyPublisher<AuthResponse, domain_layer.DataError>
    
    /// Verify email
    /// - Parameter token: Verification token
    /// - Returns: Publisher emitting AuthResponse or domain_layer.DataError
    func verifyEmail(token: String) -> AnyPublisher<AuthResponse, domain_layer.DataError>
    
    /// Resend verification email
    /// - Parameter email: User email
    /// - Returns: Publisher emitting AuthResponse or domain_layer.DataError
    func resendVerification(email: String) -> AnyPublisher<AuthResponse, domain_layer.DataError>
}
