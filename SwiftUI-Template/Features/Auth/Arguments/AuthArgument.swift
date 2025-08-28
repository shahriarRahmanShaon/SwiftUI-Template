//
//  AuthArgument.swift
//  SwiftUI-Template
//
//  Created by Shahriar Rahman Shaon on 28/8/25.
//

import Foundation

/// Arguments for authentication screens
public struct AuthArgument: BaseArgument {
    public let authType: AuthType
    public let redirectPath: String?
    
    public enum AuthType: String, Codable {
        case login = "login"
        case register = "register"
        case forgotPassword = "forgotPassword"
    }
    
    public init(
        authType: AuthType = .login,
        redirectPath: String? = nil
    ) {
        self.authType = authType
        self.redirectPath = redirectPath
    }
}
