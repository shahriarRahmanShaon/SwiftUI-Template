//
//  UserMapper.swift
//  Data
//
//  Created by Shahriar Rahman Shaon on 28/8/25.
//

import Foundation
import domain_layer

/// Simple mapper for converting API responses to domain models
public struct UserMapper {
    
    /// Map AuthResponse to UserSession domain model
    /// - Parameter response: AuthResponse from API
    /// - Returns: UserSession domain model or nil if mapping fails
    public static func mapAuthResponseToDomain(_ response: AuthResponse) -> domain_layer.UserSession? {
        guard let data = response.data else {
            return nil
        }
        
        return domain_layer.UserSession(
            userId: data.user.id,
            accessToken: data.tokens.accessToken,
            refreshToken: data.tokens.refreshToken,
            email: data.user.email,
            name: data.user.displayName,
            createdAt: Date(),
            expiresAt: data.tokens.calculatedExpiresAt
        )
    }
    
    /// Create LoginRequest from credentials
    /// - Parameters:
    ///   - email: User email
    ///   - password: User password
    ///   - rememberMe: Remember me option
    /// - Returns: LoginRequest for API
    public static func createLoginRequest(
        email: String,
        password: String,
        rememberMe: Bool = false
    ) -> LoginRequest {
        return LoginRequest(
            email: email,
            password: password,
            rememberMe: rememberMe,
            deviceInfo: DeviceInfo.current()
        )
    }
    
    /// Create RegisterRequest from user information
    /// - Parameters:
    ///   - email: User email
    ///   - password: User password
    ///   - confirmPassword: Password confirmation
    ///   - agreeToTerms: Terms agreement
    /// - Returns: RegisterRequest for API
    public static func createRegisterRequest(
        email: String,
        password: String,
        confirmPassword: String,
        agreeToTerms: Bool = true
    ) -> RegisterRequest {
        return RegisterRequest(
            email: email,
            password: password,
            confirmPassword: confirmPassword,
            name: nil,
            firstName: nil,
            lastName: nil,
            agreeToTerms: agreeToTerms,
            deviceInfo: DeviceInfo.current()
        )
    }
    
    /// Create ChangePasswordRequest
    /// - Parameters:
    ///   - currentPassword: Current password
    ///   - newPassword: New password
    ///   - confirmNewPassword: New password confirmation
    /// - Returns: ChangePasswordRequest for API
    public static func createChangePasswordRequest(
        currentPassword: String,
        newPassword: String,
        confirmNewPassword: String
    ) -> ChangePasswordRequest {
        return ChangePasswordRequest(
            currentPassword: currentPassword,
            newPassword: newPassword,
            confirmNewPassword: confirmNewPassword
        )
    }
    
    /// Create UpdateProfileRequest
    /// - Parameters:
    ///   - name: Updated name
    ///   - email: Updated email
    /// - Returns: UpdateProfileRequest for API
    public static func createUpdateProfileRequest(
        name: String? = nil,
        email: String? = nil
    ) -> UpdateProfileRequest {
        return UpdateProfileRequest(
            name: name,
            firstName: nil,
            lastName: nil,
            email: email
        )
    }
}

// MARK: - Simple Extensions for Domain Models
extension domain_layer.UserSession {
    /// Convert to storage entity
    public func toStorageEntity() -> UserSessionEntity {
        return UserSessionEntity(
            userId: self.userId,
            accessToken: self.accessToken,
            refreshToken: self.refreshToken,
            email: self.email,
            name: self.name,
            createdAt: self.createdAt,
            expiresAt: self.expiresAt
        )
    }
    
    /// Create refresh token request
    public func toRefreshTokenRequest() -> RefreshTokenRequest {
        return RefreshTokenRequest(
            refreshToken: self.refreshToken,
            deviceInfo: DeviceInfo.current()
        )
    }
}