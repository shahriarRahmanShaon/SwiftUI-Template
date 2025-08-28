//
//  AuthRepositoryImpl.swift
//  Data
//
//  Created by Shahriar Rahman Shaon on 28/8/25.
//

import Foundation
import Combine

/// Implementation of AuthRepositoryProtocol - calls service and maps to domain
public final class AuthRepositoryImpl: AuthRepositoryProtocol, RepositoryProtocol {
    
    // MARK: - Properties
    private let authService: AuthServiceProtocol
    private let localStorage: LocalStorageProtocol
    private let keychainManager: KeychainManager
    
    // MARK: - Initialization
    public init(
        authService: AuthServiceProtocol,
        localStorage: LocalStorageProtocol,
        keychainManager: KeychainManager
    ) {
        self.authService = authService
        self.localStorage = localStorage
        self.keychainManager = keychainManager
        
        Logger.info("AuthRepositoryImpl initialized")
    }
    
    // MARK: - AuthRepositoryProtocol Implementation
    
    public func login(email: String, password: String) -> AnyPublisher<UserSession, DataError> {
        let loginRequest = UserMapper.createLoginRequest(email: email, password: password, rememberMe: true)
        
        return authService.login(loginRequest)
            .map { response in
                return UserMapper.mapAuthResponseToDomain(response)!
            }
            .flatMap { [weak self] userSession in
                guard let self = self else {
                    return Fail<UserSession, DataError>(error: DataError.storage("Repository deallocated"))
                        .eraseToAnyPublisher()
                }
                
                return self.saveUserSession(userSession)
                    .map { _ in userSession }
                    .eraseToAnyPublisher()
            }
            .eraseToAnyPublisher()
    }
    
    public func register(email: String, password: String) -> AnyPublisher<UserSession, DataError> {
        let registerRequest = UserMapper.createRegisterRequest(email: email, password: password, confirmPassword: password, agreeToTerms: true)
        
        return authService.register(registerRequest)
            .map { response in
                return UserMapper.mapAuthResponseToDomain(response)!
            }
            .flatMap { [weak self] userSession in
                guard let self = self else {
                    return Fail<UserSession, DataError>(error: DataError.storage("Repository deallocated"))
                        .eraseToAnyPublisher()
                }
                
                return self.saveUserSession(userSession)
                    .map { _ in userSession }
                    .eraseToAnyPublisher()
            }
            .eraseToAnyPublisher()
    }
    
    public func getCurrentUser() -> AnyPublisher<UserSession, DataError> {
        return UserSessionEntity.getCurrentSession()
            .map { entity in
                return entity?.toDomainModel()
            }
            .compactMap { $0 }
            .eraseToAnyPublisher()
    }
    
    public func logout() -> AnyPublisher<Bool, DataError> {
        return authService.logout()
            .flatMap { [weak self] _ -> AnyPublisher<Bool, DataError> in
                guard let self = self else {
                    return Just(false).setFailureType(to: DataError.self).eraseToAnyPublisher()
                }
                
                return self.clearUserSession()
            }
            .eraseToAnyPublisher()
    }
    
    public func isLoggedIn() -> AnyPublisher<Bool, DataError> {
        return getCurrentUser()
            .map { userSession in
                return userSession.isValid
            }
            .catch { _ in
                Just(false)
            }
            .setFailureType(to: DataError.self)
            .eraseToAnyPublisher()
    }
    
    public func refreshToken() -> AnyPublisher<UserSession, DataError> {
        return getCurrentUser()
            .flatMap { [weak self] userSession -> AnyPublisher<UserSession, DataError> in
                guard let self = self else {
                    return Fail(error: DataError.storage("Repository deallocated"))
                        .eraseToAnyPublisher()
                }
                
                let refreshRequest = userSession.toRefreshTokenRequest()
                
                return self.authService.refreshToken(refreshRequest)
                    .map { response in
                        return UserMapper.mapAuthResponseToDomain(response)!
                    }
                    .flatMap { refreshedSession in
                        return self.saveUserSession(refreshedSession)
                            .map { _ in refreshedSession }
                            .eraseToAnyPublisher()
                    }
                    .eraseToAnyPublisher()
            }
            .eraseToAnyPublisher()
    }
    
    public func updateProfile(name: String?, email: String?) -> AnyPublisher<UserSession, DataError> {
        let updateRequest = UserMapper.createUpdateProfileRequest(name: name, email: email)
        
        return authService.updateProfile(updateRequest)
            .map { response in
                return UserMapper.mapAuthResponseToDomain(response)!
            }
            .flatMap { [weak self] updatedSession in
                guard let self = self else {
                    return Fail<UserSession, DataError>(error: DataError.storage("Repository deallocated"))
                        .eraseToAnyPublisher()
                }
                
                return self.saveUserSession(updatedSession)
                    .map { _ in updatedSession }
                    .eraseToAnyPublisher()
            }
            .eraseToAnyPublisher()
    }
    
    public func changePassword(currentPassword: String, newPassword: String) -> AnyPublisher<Bool, DataError> {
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
    
    // MARK: - Private Helper Methods
    
    private func saveUserSession(_ userSession: UserSession) -> AnyPublisher<Void, DataError> {
        let entity = userSession.toStorageEntity()
        return entity.saveToSecureStorage()
    }
    
    private func clearUserSession() -> AnyPublisher<Bool, DataError> {
        return UserSessionEntity.clearCurrentSession()
    }
}