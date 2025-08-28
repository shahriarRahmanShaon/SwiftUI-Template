//
//  ProfileViewModel.swift
//  SwiftUI-Template
//
//  Created by Shahriar Rahman Shaon on 28/8/25.
//

import SwiftUI
import Combine

@MainActor
public class ProfileViewModel: ObservableObject {
    
    // MARK: - Published Properties
    @Published public var isLoading = false
    @Published public var errorMessage: String?
    @Published public var userId: String?
    @Published public var isCurrentUser: Bool = true
    @Published public var editMode: Bool = false
    @Published public var selectedTab: Int?
    
    // Profile data
    @Published public var userName: String = ""
    @Published public var userEmail: String = ""
    @Published public var profileImageURL: String?
    
    // MARK: - Dependencies
    public var dataEnvironment: DataEnvironment
    private var cancellables = Set<AnyCancellable>()
    
    // MARK: - Initialization
    public init(dataEnvironment: DataEnvironment, arguments: ProfileArgument? = nil) {
        self.dataEnvironment = dataEnvironment
        
        if let args = arguments {
            self.userId = args.userId
            self.isCurrentUser = args.isCurrentUser
            self.editMode = args.editMode
            self.selectedTab = args.selectedTab
        }
        
        loadProfile()
    }
    
    // MARK: - Public Methods
    
    /// Load profile data
    public func loadProfile() {
        isLoading = true
        errorMessage = nil
        
        // Simulate loading profile
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
            if let userId = self.userId {
                self.userName = "User \(userId)"
                self.userEmail = "user\(userId)@example.com"
            } else {
                self.userName = "Current User"
                self.userEmail = "current@example.com"
            }
            self.isLoading = false
        }
    }
    
    /// Toggle edit mode
    public func toggleEditMode() {
        editMode.toggle()
    }
    
    /// Save profile changes
    public func saveProfile() {
        isLoading = true
        
        // Simulate saving profile
        DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
            self.isLoading = false
            self.editMode = false
            // Show success message or handle error
        }
    }
    
    /// Navigate to edit profile screen
    public func navigateToEditProfile() {
        let editArgs = ProfileArgument(
            userId: userId,
            isCurrentUser: isCurrentUser,
            editMode: true
        )
        dataEnvironment.navigateTo(.profile, arguments: editArgs)
    }
    
    /// Navigate back
    public func navigateBack() {
        dataEnvironment.navigateBack()
    }
    
    /// Navigate to settings
    public func navigateToSettings() {
        dataEnvironment.navigateTo(.settings)
    }
    
    // MARK: - Computed Properties
    
    public var displayTitle: String {
        if editMode {
            return "Edit Profile"
        }
        return isCurrentUser ? "My Profile" : "Profile"
    }
    
    public var canEdit: Bool {
        return isCurrentUser
    }
    
    public var primaryButtonTitle: String {
        if editMode {
            return "Save Changes"
        }
        return canEdit ? "Edit Profile" : "View Details"
    }
}
