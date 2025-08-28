//
//  HomeViewModel.swift
//  SwiftUI-Template
//
//  Created by Shahriar Rahman Shaon on 28/8/25.
//

import SwiftUI
import Combine
import Data
import Domain

@MainActor
public class HomeViewModel: ObservableObject {
    
    // MARK: - Published Properties
    @Published public var isLoading = false
    @Published public var errorMessage: String?
    @Published public var welcomeMessage: String = "Welcome Home"
    
    // MARK: - Dependencies
    public var dataEnvironment: DataEnvironment
    private var cancellables = Set<AnyCancellable>()
    
    // MARK: - Initialization
    public init(dataEnvironment: DataEnvironment) {
        self.dataEnvironment = dataEnvironment
        loadHomeData()
    }
    
    // MARK: - Public Methods
    
    /// Load home screen data
    private func loadHomeData() {
        isLoading = true
        
        // Simulate loading home data
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            self.welcomeMessage = "Welcome Back!"
            self.isLoading = false
        }
    }
    
    /// Navigate to movies
    public func navigateToMovies() {
        let movieArgs = MovieArgument(listType: .popular)
        dataEnvironment.navigateTo(.movieList, arguments: movieArgs)
    }
    
    /// Navigate to profile
    public func navigateToProfile() {
        let profileArgs = ProfileArgument(isCurrentUser: true)
        dataEnvironment.navigateTo(.profile, arguments: profileArgs)
    }
    
    /// Navigate to settings
    public func navigateToSettings() {
        dataEnvironment.navigateTo(.settings)
    }
    
    /// Navigate to favorites
    public func navigateToFavorites() {
        let favoritesArgs = MovieArgument(listType: .favorites)
        dataEnvironment.navigateTo(.movieList, arguments: favoritesArgs)
    }
    
    /// Refresh home data
    public func refresh() {
        loadHomeData()
    }
}
