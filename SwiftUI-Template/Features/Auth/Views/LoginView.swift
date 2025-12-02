//
//  LoginView.swift
//  SwiftUI-Template
//
//  Created by Shahriar Rahman Shaon on 28/8/25.
//

import SwiftUI
import data_layer
import domain_layer

struct LoginView: View {
    @EnvironmentObject var dataEnvironment: DataEnvironment
    @StateObject private var viewModel: AuthViewModel
    let arguments: AuthArgument?
    
    init(arguments: AuthArgument?) {
        self.arguments = arguments
        // Initialize with a placeholder, will be set in onAppear
        self._viewModel = StateObject(wrappedValue: AuthViewModel(dataEnvironment: DataEnvironment(), arguments: arguments))
    }
    
    var body: some View {
        VStack(spacing: 20) {
            Text(viewModel.title)
                .font(.largeTitle)
                .fontWeight(.bold)
            
            if let redirect = viewModel.redirectPath {
                Text("Redirect: \(redirect)")
                    .foregroundColor(.secondary)
            }
            
            if viewModel.isLoading {
                ProgressView()
            } else {
                Button(viewModel.primaryButtonTitle) {
                    viewModel.handleLogin()
                }
                .buttonStyle(.borderedProminent)
                .disabled(viewModel.isLoading)
                
                if viewModel.showSecondaryActions {
                    VStack(spacing: 10) {
                        Button("Sign Up") {
                            viewModel.navigateToRegister()
                        }
                        .buttonStyle(.bordered)
                        
                        Button("Forgot Password?") {
                            viewModel.navigateToForgotPassword()
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            
            if let error = viewModel.errorMessage {
                Text(error)
                    .foregroundColor(.red)
                    .font(.caption)
            }
        }
        .navigationTitle(viewModel.title)
        .onAppear {
            viewModel.dataEnvironment = dataEnvironment
        }
    }
}
