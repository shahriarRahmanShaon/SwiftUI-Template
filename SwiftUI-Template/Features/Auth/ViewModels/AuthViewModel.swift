//
//  AuthViewModel.swift
//  SwiftUI-Template
//
//  Created by Shahriar Rahman Shaon on 28/8/25.
//

import SwiftUI
import Combine
import Data
import Domain

@MainActor
public class AuthViewModel: ObservableObject {
    
    // MARK: - Published Properties
    @Published public var isLoading = false
    @Published public var errorMessage: String?
    @Published public var authType: AuthArgument.AuthType = .login
    @Published public var redirectPath: String?
    
    // MARK: - Dependencies
    public var dataEnvironment: DataEnvironment
    private var cancellables = Set<AnyCancellable>()
    
    // MARK: - Initialization
    public init(dataEnvironment: DataEnvironment, arguments: AuthArgument? = nil) {
        self.dataEnvironment = dataEnvironment
        
        if let args = arguments {
            self.authType = args.authType
            self.redirectPath = args.redirectPath
        }
    }
    
    // MARK: - Public Methods
    
    /// Handle login action
    public func handleLogin() {
        isLoading = true
        errorMessage = nil
        
        // Simulate login process
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            self.isLoading = false
            
            // Navigate to home and clear stack
            self.dataEnvironment.router.navigateAndClearStack(to: .home)
        }
    }
    
    /// Navigate to register screen
    public func navigateToRegister() {
        let registerArgs = AuthArgument(authType: .register)
        dataEnvironment.navigateTo(.login, arguments: registerArgs)
    }
    
    /// Navigate to forgot password screen
    public func navigateToForgotPassword() {
        let forgotArgs = AuthArgument(authType: .forgotPassword)
        dataEnvironment.navigateTo(.login, arguments: forgotArgs)
    }
    
    /// Handle back navigation
    public func navigateBack() {
        dataEnvironment.navigateBack()
    }
    
    // MARK: - Computed Properties
    
    public var title: String {
        switch authType {
        case .login:
            return "Login"
        case .register:
            return "Sign Up"
        case .forgotPassword:
            return "Forgot Password"
        }
    }
    
    public var primaryButtonTitle: String {
        switch authType {
        case .login:
            return "Login"
        case .register:
            return "Sign Up"
        case .forgotPassword:
            return "Reset Password"
        }
    }
    
    public var showSecondaryActions: Bool {
        return authType == .login
    }
}
