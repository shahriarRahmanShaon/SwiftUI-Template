//
//  AuthServiceImpl.swift
//  Data
//
//  Created by Shahriar Rahman Shaon on 28/8/25.
//

import Foundation
import Combine

/// Implementation of AuthServiceProtocol - simple API calls only
public final class AuthServiceImpl: AuthServiceProtocol {
    
    // MARK: - Properties
    private let apiClient: ApiClientProtocol
    
    // MARK: - Initialization
    public init(apiClient: ApiClientProtocol) {
        self.apiClient = apiClient
        Logger.info("AuthServiceImpl initialized")
    }
    
    // MARK: - AuthServiceProtocol Implementation
    
    public func login(_ request: LoginRequest) -> AnyPublisher<AuthResponse, DataError> {
        return apiClient.post<AuthResponse>(APIEndpoints.Auth.login, body: request, isAuthenticationRequired: false)
    }
    
    public func register(_ request: RegisterRequest) -> AnyPublisher<AuthResponse, DataError> {
        return apiClient.post<AuthResponse>(APIEndpoints.Auth.register, body: request, isAuthenticationRequired: false)
    }
    
    public func logout() -> AnyPublisher<AuthResponse, DataError> {
        return apiClient.post<AuthResponse>(APIEndpoints.Auth.logout, body: nil, isAuthenticationRequired: true)
    }
    
    public func refreshToken(_ request: RefreshTokenRequest) -> AnyPublisher<AuthResponse, DataError> {
        return apiClient.post<AuthResponse>(APIEndpoints.Auth.refresh, body: request, isAuthenticationRequired: false)
    }
    
    public func updateProfile(_ request: UpdateProfileRequest) -> AnyPublisher<AuthResponse, DataError> {
        return apiClient.put<AuthResponse>(APIEndpoints.Auth.profile, body: request, isAuthenticationRequired: true)
    }
    
    public func changePassword(_ request: ChangePasswordRequest) -> AnyPublisher<AuthResponse, DataError> {
        return apiClient.put<AuthResponse>(APIEndpoints.Auth.changePassword, body: request, isAuthenticationRequired: true)
    }
    
    public func getCurrentUser() -> AnyPublisher<AuthResponse, DataError> {
        return apiClient.get<AuthResponse>(APIEndpoints.Auth.profile, parameters: nil, isAuthenticationRequired: true)
    }
    
    public func forgotPassword(email: String) -> AnyPublisher<AuthResponse, DataError> {
        let request = ForgotPasswordRequest(email: email)
        return apiClient.post<AuthResponse>(APIEndpoints.Auth.forgotPassword, body: request, isAuthenticationRequired: false)
    }
    
    public func resetPassword(token: String, newPassword: String) -> AnyPublisher<AuthResponse, DataError> {
        let request = ResetPasswordRequest(token: token, password: newPassword, confirmPassword: newPassword)
        return apiClient.post<AuthResponse>(APIEndpoints.Auth.resetPassword, body: request, isAuthenticationRequired: false)
    }
    
    public func verifyEmail(token: String) -> AnyPublisher<AuthResponse, DataError> {
        let request = VerifyEmailRequest(token: token)
        let parameters = request.toParameters()
        return apiClient.get<AuthResponse>(APIEndpoints.Auth.verifyEmail, parameters: parameters, isAuthenticationRequired: false)
    }
    
    public func resendVerification(email: String) -> AnyPublisher<AuthResponse, DataError> {
        let request = ResendVerificationRequest(email: email)
        return apiClient.post<AuthResponse>(APIEndpoints.Auth.resendVerification, body: request, isAuthenticationRequired: false)
    }
}