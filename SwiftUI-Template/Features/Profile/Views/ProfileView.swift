//
//  ProfileView.swift
//  SwiftUI-Template
//
//  Created by Shahriar Rahman Shaon on 28/8/25.
//

import SwiftUI

struct ProfileView: View {
    @EnvironmentObject var dataEnvironment: DataEnvironment
    @StateObject private var viewModel: ProfileViewModel
    let arguments: ProfileArgument?
    
    init(arguments: ProfileArgument?) {
        self.arguments = arguments
        self._viewModel = StateObject(wrappedValue: ProfileViewModel(dataEnvironment: DataEnvironment(), arguments: arguments))
    }
    
    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Profile Header
                VStack(spacing: 16) {
                    Circle()
                        .fill(Color.blue.gradient)
                        .frame(width: 100, height: 100)
                        .overlay(
                            Text(viewModel.userName.prefix(1))
                                .font(.largeTitle)
                                .fontWeight(.bold)
                                .foregroundColor(.white)
                        )
                    
                    if viewModel.isLoading {
                        ProgressView()
                    } else {
                        Text(viewModel.userName)
                            .font(.title2)
                            .fontWeight(.semibold)
                        
                        Text(viewModel.userEmail)
                            .font(.body)
                            .foregroundColor(.secondary)
                    }
                }
                .padding()
                
                // Profile Details
                if !viewModel.isLoading {
                    VStack(spacing: 16) {
                        ProfileDetailRow(title: "User Type", value: viewModel.isCurrentUser ? "Current User" : "Other User")
                        
                        if let userId = viewModel.userId {
                            ProfileDetailRow(title: "User ID", value: userId)
                        }
                        
                        if viewModel.editMode {
                            ProfileDetailRow(title: "Mode", value: "Edit Mode")
                        }
                        
                        if let tab = viewModel.selectedTab {
                            ProfileDetailRow(title: "Selected Tab", value: "\(tab)")
                        }
                    }
                    .padding()
                    .background(Color(.systemGray6))
                    .cornerRadius(12)
                }
                
                // Action Buttons
                VStack(spacing: 12) {
                    if viewModel.canEdit {
                        Button(viewModel.primaryButtonTitle) {
                            if viewModel.editMode {
                                viewModel.saveProfile()
                            } else {
                                viewModel.toggleEditMode()
                            }
                        }
                        .buttonStyle(.borderedProminent)
                        .disabled(viewModel.isLoading)
                        
                        Button("Settings") {
                            viewModel.navigateToSettings()
                        }
                        .buttonStyle(.bordered)
                    }
                    
                    Button("Go Back") {
                        viewModel.navigateBack()
                    }
                    .buttonStyle(.plain)
                }
                
                if let error = viewModel.errorMessage {
                    Text(error)
                        .foregroundColor(.red)
                        .font(.caption)
                        .padding()
                }
            }
            .padding()
        }
        .navigationTitle(viewModel.displayTitle)
        .navigationBarTitleDisplayMode(.large)
        .onAppear {
            viewModel.dataEnvironment = dataEnvironment
        }
    }
}

struct ProfileDetailRow: View {
    let title: String
    let value: String
    
    var body: some View {
        HStack {
            Text(title)
                .font(.headline)
                .foregroundColor(.primary)
            
            Spacer()
            
            Text(value)
                .font(.body)
                .foregroundColor(.secondary)
        }
    }
}
