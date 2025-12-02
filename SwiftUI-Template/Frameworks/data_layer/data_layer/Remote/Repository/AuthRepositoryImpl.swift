//
//  AuthRepositoryImpl.swift
//  Data
//
//  Created by Shahriar Rahman Shaon on 28/8/25.
//

import Foundation
import Combine
import domain_layer

/// Implementation of AuthRepositoryProtocol - calls service and maps to domain
public final class AuthRepositoryImpl: AuthRepositoryProtocol, RepositoryProtocol {
    
    // MARK: - Properties
    private let authService: AuthServiceProtocol
    
    // MARK: - Initialization
    public init(authService: AuthServiceProtocol) {
        self.authService = authService
        Logger.info("AuthRepositoryImpl initialized")
    }
    
    // MARK: - AuthRepositoryProtocol Implementation
    
    public func login(email: String, password: String) -> AnyPublisher<domain_layer.UserSession, domain_layer.DataError> {
        let loginRequest = UserMapper.createLoginRequest(email: email, password: password, rememberMe: true)
        
        return authService.login(loginRequest)
            .compactMap { response in
                return UserMapper.mapAuthResponseToDomain(response)
            }
            .flatMap { userSession in
                return userSession.toStorageEntity().saveToSecureStorage()
                    .map { _ in userSession }
                    .eraseToAnyPublisher()
            }
            .eraseToAnyPublisher()
    }
    
    public func register(email: String, password: String) -> AnyPublisher<domain_layer.UserSession, domain_layer.DataError> {
        let registerRequest = UserMapper.createRegisterRequest(email: email, password: password, confirmPassword: password, agreeToTerms: true)
        
        return authService.register(registerRequest)
            .compactMap { response in
                return UserMapper.mapAuthResponseToDomain(response)
            }
            .flatMap { userSession in
                return userSession.toStorageEntity().saveToSecureStorage()
                    .map { _ in userSession }
                    .eraseToAnyPublisher()
            }
            .eraseToAnyPublisher()
    }
    
    public func getCurrentUser() -> AnyPublisher<domain_layer.UserSession, domain_layer.DataError> {
        return UserSessionEntity.getCurrentSession()
            .compactMap { entity in
                return entity?.toDomainModel()
            }
            .eraseToAnyPublisher()
    }
    
    public func logout() -> AnyPublisher<Bool, domain_layer.DataError> {
        return authService.logout()
            .flatMap { _ -> AnyPublisher<Bool, domain_layer.DataError> in
                return UserSessionEntity.clearCurrentSession()
            }
            .eraseToAnyPublisher()
    }
    
    public func isLoggedIn() -> AnyPublisher<Bool, domain_layer.DataError> {
        return getCurrentUser()
            .map { userSession in
                return userSession.isValid
            }
            .catch { _ in
                Just(false)
            }
            .setFailureType(to: domain_layer.DataError.self)
            .eraseToAnyPublisher()
    }
    
    public func refreshToken() -> AnyPublisher<domain_layer.UserSession, domain_layer.DataError> {
        return getCurrentUser()
            .flatMap { userSession -> AnyPublisher<domain_layer.UserSession, domain_layer.DataError> in
                let refreshRequest = userSession.toRefreshTokenRequest()
                
                return self.authService.refreshToken(refreshRequest)
                    .compactMap { response in
                        return UserMapper.mapAuthResponseToDomain(response)
                    }
                    .flatMap { refreshedSession in
                        return refreshedSession.toStorageEntity().saveToSecureStorage()
                            .map { _ in refreshedSession }
                            .eraseToAnyPublisher()
                    }
                    .eraseToAnyPublisher()
            }
            .eraseToAnyPublisher()
    }
    
    public func updateProfile(name: String?, email: String?) -> AnyPublisher<domain_layer.UserSession, domain_layer.DataError> {
        let updateRequest = UserMapper.createUpdateProfileRequest(name: name, email: email)
        
        return authService.updateProfile(updateRequest)
            .compactMap { response in
                return UserMapper.mapAuthResponseToDomain(response)
            }
            .flatMap { updatedSession in
                return updatedSession.toStorageEntity().saveToSecureStorage()
                    .map { _ in updatedSession }
                    .eraseToAnyPublisher()
            }
            .eraseToAnyPublisher()
    }
    
    public func changePassword(currentPassword: String, newPassword: String) -> AnyPublisher<Bool, domain_layer.DataError> {
        let changePasswordRequest = UserMapper.createChangePasswordRequest(
            currentPassword: currentPassword,
            newPassword: newPassword,
            confirmNewPassword: newPassword
        )
        
        return authService.changePassword(changePasswordRequest)
            .map { response in
                return response.success
            }
            .eraseToAnyPublisher()
    }
}