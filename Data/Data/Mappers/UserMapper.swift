//
//  UserMapper.swift
//  Data
//
//  Created by Shahriar Rahman Shaon on 28/8/25.
//

import Foundation

/// Mapper for converting user response models to domain models
public struct UserMapper {
    
    // MARK: - Auth Response to Domain
    
    /// Map AuthResponse to UserSession domain model
    /// - Parameter response: AuthResponse from API
    /// - Returns: UserSession domain model or nil if mapping fails
    public static func mapAuthResponseToDomain(_ response: AuthResponse) -> UserSession? {
        guard let data = response.data else {
            Logger.error("AuthResponse missing data")
            return nil
        }
        
        return UserSession(
            userId: data.user.id,
            accessToken: data.tokens.accessToken,
            refreshToken: data.tokens.refreshToken,
            email: data.user.email,
            name: data.user.displayName,
            createdAt: Date(),
            expiresAt: data.tokens.calculatedExpiresAt
        )
    }
    
    /// Map UserResponse to UserSession domain model (for profile updates)
    /// - Parameters:
    ///   - userResponse: UserResponse from API
    ///   - existingSession: Existing UserSession to preserve tokens
    /// - Returns: Updated UserSession domain model
    public static func mapUserResponseToDomain(
        _ userResponse: UserResponse,
        existingSession: UserSession
    ) -> UserSession {
        return existingSession.updatingUserInfo(
            email: userResponse.email,
            name: userResponse.displayName
        )
    }
    
    /// Map TokenResponse to updated UserSession domain model
    /// - Parameters:
    ///   - tokenResponse: TokenResponse from API
    ///   - existingSession: Existing UserSession to update
    /// - Returns: Updated UserSession domain model
    public static func mapTokenResponseToDomain(
        _ tokenResponse: TokenResponse,
        existingSession: UserSession
    ) -> UserSession {
        return existingSession.updatingTokens(
            accessToken: tokenResponse.accessToken,
            refreshToken: tokenResponse.refreshToken,
            expiresAt: tokenResponse.calculatedExpiresAt
        )
    }
    
    // MARK: - Domain to Storage Entity
    
    /// Map UserSession to UserSessionEntity
    /// - Parameter userSession: UserSession domain model
    /// - Returns: UserSessionEntity for storage
    public static func mapDomainToStorageEntity(_ userSession: UserSession) -> UserSessionEntity {
        return UserSessionEntity(from: userSession)
    }
    
    /// Map UserSessionEntity to UserSession domain model
    /// - Parameter entity: UserSessionEntity from storage
    /// - Returns: UserSession domain model
    public static func mapStorageEntityToDomain(_ entity: UserSessionEntity) -> UserSession {
        return entity.toDomainModel()
    }
    
    // MARK: - Domain to Request Models
    
    /// Create LoginRequest from credentials
    /// - Parameters:
    ///   - email: User email
    ///   - password: User password
    ///   - rememberMe: Remember me option
    ///   - includeDeviceInfo: Whether to include device information
    /// - Returns: LoginRequest for API
    public static func createLoginRequest(
        email: String,
        password: String,
        rememberMe: Bool = false,
        includeDeviceInfo: Bool = true
    ) -> LoginRequest {
        return LoginRequest(
            email: email,
            password: password,
            rememberMe: rememberMe,
            deviceInfo: includeDeviceInfo ? DeviceInfo.current() : nil
        )
    }
    
    /// Create RegisterRequest from user information
    /// - Parameters:
    ///   - email: User email
    ///   - password: User password
    ///   - confirmPassword: Password confirmation
    ///   - name: User name
    ///   - firstName: User first name
    ///   - lastName: User last name
    ///   - agreeToTerms: Terms agreement
    ///   - includeDeviceInfo: Whether to include device information
    /// - Returns: RegisterRequest for API
    public static func createRegisterRequest(
        email: String,
        password: String,
        confirmPassword: String? = nil,
        name: String? = nil,
        firstName: String? = nil,
        lastName: String? = nil,
        agreeToTerms: Bool = true,
        includeDeviceInfo: Bool = true
    ) -> RegisterRequest {
        return RegisterRequest(
            email: email,
            password: password,
            confirmPassword: confirmPassword,
            name: name,
            firstName: firstName,
            lastName: lastName,
            agreeToTerms: agreeToTerms,
            deviceInfo: includeDeviceInfo ? DeviceInfo.current() : nil
        )
    }
    
    /// Create RefreshTokenRequest from existing session
    /// - Parameters:
    ///   - userSession: Existing UserSession
    ///   - includeDeviceInfo: Whether to include device information
    /// - Returns: RefreshTokenRequest for API
    public static func createRefreshTokenRequest(
        from userSession: UserSession,
        includeDeviceInfo: Bool = true
    ) -> RefreshTokenRequest {
        return RefreshTokenRequest(
            refreshToken: userSession.refreshToken,
            deviceInfo: includeDeviceInfo ? DeviceInfo.current() : nil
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
        confirmNewPassword: String? = nil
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
    ///   - firstName: Updated first name
    ///   - lastName: Updated last name
    ///   - email: Updated email
    /// - Returns: UpdateProfileRequest for API
    public static func createUpdateProfileRequest(
        name: String? = nil,
        firstName: String? = nil,
        lastName: String? = nil,
        email: String? = nil
    ) -> UpdateProfileRequest {
        return UpdateProfileRequest(
            name: name,
            firstName: firstName,
            lastName: lastName,
            email: email
        )
    }
    
    // MARK: - Validation Helpers
    
    /// Validate AuthResponse for successful authentication
    /// - Parameter response: AuthResponse to validate
    /// - Returns: True if response is valid for authentication
    public static func isValidAuthResponse(_ response: AuthResponse) -> Bool {
        guard response.success,
              let data = response.data,
              !data.user.id.isEmpty,
              !data.tokens.accessToken.isEmpty,
              !data.tokens.refreshToken.isEmpty else {
            return false
        }
        
        return true
    }
    
    /// Validate UserSession for completeness
    /// - Parameter userSession: UserSession to validate
    /// - Returns: True if session has all required fields
    public static func isValidUserSession(_ userSession: UserSession) -> Bool {
        return !userSession.userId.isEmpty &&
               !userSession.accessToken.isEmpty &&
               !userSession.refreshToken.isEmpty &&
               userSession.isValid
    }
    
    /// Extract error messages from AuthResponse
    /// - Parameter response: AuthResponse with potential errors
    /// - Returns: Combined error message or nil if no errors
    public static func extractErrorMessage(from response: AuthResponse) -> String? {
        if let errors = response.errors, !errors.isEmpty {
            return errors.joined(separator: ", ")
        }
        
        if !response.success, let message = response.message {
            return message
        }
        
        return nil
    }
}

// MARK: - Extensions for Response Models
extension AuthResponse {
    /// Convert to domain UserSession model
    public func toDomainModel() -> UserSession? {
        return UserMapper.mapAuthResponseToDomain(self)
    }
    
    /// Check if response is valid for authentication
    public var isValidForAuth: Bool {
        return UserMapper.isValidAuthResponse(self)
    }
    
    /// Extract error message if any
    public var errorMessage: String? {
        return UserMapper.extractErrorMessage(from: self)
    }
}

extension UserResponse {
    /// Convert to updated UserSession domain model
    public func toDomainModel(existingSession: UserSession) -> UserSession {
        return UserMapper.mapUserResponseToDomain(self, existingSession: existingSession)
    }
}

extension TokenResponse {
    /// Convert to updated UserSession domain model
    public func toDomainModel(existingSession: UserSession) -> UserSession {
        return UserMapper.mapTokenResponseToDomain(self, existingSession: existingSession)
    }
}

// MARK: - Extensions for Domain Models
extension UserSession {
    /// Convert to storage entity
    public func toStorageEntity() -> UserSessionEntity {
        return UserMapper.mapDomainToStorageEntity(self)
    }
    
    /// Create refresh token request
    public func toRefreshTokenRequest(includeDeviceInfo: Bool = true) -> RefreshTokenRequest {
        return UserMapper.createRefreshTokenRequest(from: self, includeDeviceInfo: includeDeviceInfo)
    }
    
    /// Check if session is valid for use
    public var isValidForUse: Bool {
        return UserMapper.isValidUserSession(self)
    }
}

extension UserSessionEntity {
    /// Convert to domain model
    public func toDomainModel() -> UserSession {
        return UserMapper.mapStorageEntityToDomain(self)
    }
}
