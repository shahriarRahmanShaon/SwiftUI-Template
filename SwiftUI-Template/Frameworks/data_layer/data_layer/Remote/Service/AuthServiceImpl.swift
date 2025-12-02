//
//  AuthServiceImpl.swift
//  Data
//
//  Created by Shahriar Rahman Shaon on 28/8/25.
//

import Foundation
import Combine
import domain_layer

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
    
    public func login(_ request: LoginRequest) -> AnyPublisher<AuthResponse, domain_layer.DataError> {
        let publisher: AnyPublisher<AuthResponse, domain_layer.DataError> = apiClient.post(APIEndpoints.Auth.login, body: request, isAuthenticationRequired: false)
        return publisher
    }
    
    public func register(_ request: RegisterRequest) -> AnyPublisher<AuthResponse, domain_layer.DataError> {
        let publisher: AnyPublisher<AuthResponse, domain_layer.DataError> = apiClient.post(APIEndpoints.Auth.register, body: request, isAuthenticationRequired: false)
        return publisher
    }
    
    public func logout() -> AnyPublisher<AuthResponse, domain_layer.DataError> {
        let publisher: AnyPublisher<AuthResponse, domain_layer.DataError> = apiClient.post(APIEndpoints.Auth.logout, body: nil, isAuthenticationRequired: true)
        return publisher
    }
    
    public func refreshToken(_ request: RefreshTokenRequest) -> AnyPublisher<AuthResponse, domain_layer.DataError> {
        let publisher: AnyPublisher<AuthResponse, domain_layer.DataError> = apiClient.post(APIEndpoints.Auth.refresh, body: request, isAuthenticationRequired: false)
        return publisher
    }
    
    public func updateProfile(_ request: UpdateProfileRequest) -> AnyPublisher<AuthResponse, domain_layer.DataError> {
        let publisher: AnyPublisher<AuthResponse, domain_layer.DataError> = apiClient.put(APIEndpoints.Auth.profile, body: request, isAuthenticationRequired: true)
        return publisher
    }
    
    public func changePassword(_ request: ChangePasswordRequest) -> AnyPublisher<AuthResponse, domain_layer.DataError> {
        let publisher: AnyPublisher<AuthResponse, domain_layer.DataError> = apiClient.put(APIEndpoints.Auth.changePassword, body: request, isAuthenticationRequired: true)
        return publisher
    }
    
    public func getCurrentUser() -> AnyPublisher<AuthResponse, domain_layer.DataError> {
        let publisher: AnyPublisher<AuthResponse, domain_layer.DataError> = apiClient.get(APIEndpoints.Auth.profile, parameters: nil, isAuthenticationRequired: true)
        return publisher
    }
    
    public func forgotPassword(email: String) -> AnyPublisher<AuthResponse, domain_layer.DataError> {
        let request = ForgotPasswordRequest(email: email)
        let publisher: AnyPublisher<AuthResponse, domain_layer.DataError> = apiClient.post(APIEndpoints.Auth.forgotPassword, body: request, isAuthenticationRequired: false)
        return publisher
    }
    
    public func resetPassword(token: String, newPassword: String) -> AnyPublisher<AuthResponse, domain_layer.DataError> {
        let request = ResetPasswordRequest(token: token, password: newPassword, confirmPassword: newPassword)
        let publisher: AnyPublisher<AuthResponse, domain_layer.DataError> = apiClient.post(APIEndpoints.Auth.resetPassword, body: request, isAuthenticationRequired: false)
        return publisher
    }
    
    public func verifyEmail(token: String) -> AnyPublisher<AuthResponse, domain_layer.DataError> {
        let parameters = ["token": token]
        let publisher: AnyPublisher<AuthResponse, domain_layer.DataError> = apiClient.get(APIEndpoints.Auth.verifyEmail, parameters: parameters, isAuthenticationRequired: false)
        return publisher
    }
    
    public func resendVerification(email: String) -> AnyPublisher<AuthResponse, domain_layer.DataError> {
        let request = ResendVerificationRequest(email: email)
        let publisher: AnyPublisher<AuthResponse, domain_layer.DataError> = apiClient.post(APIEndpoints.Auth.resendVerification, body: request, isAuthenticationRequired: false)
        return publisher
    }
}
