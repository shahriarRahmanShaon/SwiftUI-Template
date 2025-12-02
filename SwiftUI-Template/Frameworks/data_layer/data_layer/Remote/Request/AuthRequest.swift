//
//  AuthRequest.swift
//  Data
//
//  Created by Shahriar Rahman Shaon on 28/8/25.
//

import Foundation

// MARK: - Login Request
public struct LoginRequest: BaseRequest {
    public let email: String
    public let password: String
    public let rememberMe: Bool?
    public let deviceInfo: DeviceInfo?
    
    public init(email: String, password: String, rememberMe: Bool? = nil, deviceInfo: DeviceInfo? = nil) {
        self.email = email
        self.password = password
        self.rememberMe = rememberMe
        self.deviceInfo = deviceInfo
    }
}

// MARK: - Register Request
public struct RegisterRequest: BaseRequest {
    public let email: String
    public let password: String
    public let confirmPassword: String?
    public let name: String?
    public let firstName: String?
    public let lastName: String?
    public let agreeToTerms: Bool?
    public let deviceInfo: DeviceInfo?
    
    public init(
        email: String,
        password: String,
        confirmPassword: String? = nil,
        name: String? = nil,
        firstName: String? = nil,
        lastName: String? = nil,
        agreeToTerms: Bool? = nil,
        deviceInfo: DeviceInfo? = nil
    ) {
        self.email = email
        self.password = password
        self.confirmPassword = confirmPassword
        self.name = name
        self.firstName = firstName
        self.lastName = lastName
        self.agreeToTerms = agreeToTerms
        self.deviceInfo = deviceInfo
    }
}

// MARK: - Refresh Token Request
public struct RefreshTokenRequest: BaseRequest {
    public let refreshToken: String
    public let deviceInfo: DeviceInfo?
    
    public init(refreshToken: String, deviceInfo: DeviceInfo? = nil) {
        self.refreshToken = refreshToken
        self.deviceInfo = deviceInfo
    }
}

// MARK: - Change Password Request
public struct ChangePasswordRequest: BaseRequest {
    public let currentPassword: String
    public let newPassword: String
    public let confirmNewPassword: String?
    
    public init(currentPassword: String, newPassword: String, confirmNewPassword: String? = nil) {
        self.currentPassword = currentPassword
        self.newPassword = newPassword
        self.confirmNewPassword = confirmNewPassword
    }
}

// MARK: - Update Profile Request
public struct UpdateProfileRequest: BaseRequest {
    public let name: String?
    public let firstName: String?
    public let lastName: String?
    public let email: String?
    
    public init(name: String? = nil, firstName: String? = nil, lastName: String? = nil, email: String? = nil) {
        self.name = name
        self.firstName = firstName
        self.lastName = lastName
        self.email = email
    }
}

// MARK: - Forgot Password Request
public struct ForgotPasswordRequest: Codable {
    public let email: String
    
    public init(email: String) {
        self.email = email
    }
}

// MARK: - Reset Password Request
public struct ResetPasswordRequest: Codable {
    public let token: String
    public let password: String
    public let confirmPassword: String?
    
    public init(token: String, password: String, confirmPassword: String? = nil) {
        self.token = token
        self.password = password
        self.confirmPassword = confirmPassword
    }
}

// MARK: - Verify Email Request
public struct VerifyEmailRequest: Codable {
    public let token: String
    
    public init(token: String) {
        self.token = token
    }
}

// MARK: - Resend Verification Request
public struct ResendVerificationRequest: Codable {
    public let email: String
    
    public init(email: String) {
        self.email = email
    }
}

// MARK: - Device Info
public struct DeviceInfo: Codable {
    public let deviceId: String?
    public let deviceName: String?
    public let platform: String?
    public let osVersion: String?
    public let appVersion: String?
    public let deviceModel: String?
    public let timezone: String?
    
    public init(
        deviceId: String? = nil,
        deviceName: String? = nil,
        platform: String? = nil,
        osVersion: String? = nil,
        appVersion: String? = nil,
        deviceModel: String? = nil,
        timezone: String? = nil
    ) {
        self.deviceId = deviceId
        self.deviceName = deviceName
        self.platform = platform
        self.osVersion = osVersion
        self.appVersion = appVersion
        self.deviceModel = deviceModel
        self.timezone = timezone
    }
    
    /// Create device info for current device
    public static func current() -> DeviceInfo {
        let appInfo = AppInfo.current()
        
        return DeviceInfo(
            deviceId: UIDevice.current.identifierForVendor?.uuidString,
            deviceName: UIDevice.current.name,
            platform: appInfo.platform.rawValue,
            osVersion: UIDevice.current.systemVersion,
            appVersion: appInfo.version,
            deviceModel: UIDevice.current.model,
            timezone: TimeZone.current.identifier
        )
    }
}
