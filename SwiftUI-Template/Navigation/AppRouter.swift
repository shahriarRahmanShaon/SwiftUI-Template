//
//  AppRouter.swift
//  SwiftUI-Template
//
//  Created by Shahriar Rahman Shaon on 28/8/25.
//

import SwiftUI

/// Simple navigation router for the app
@MainActor
public class AppRouter: ObservableObject {
    
    /// Navigation path for programmatic navigation
    @Published public var navigationPath = NavigationPath()
    
    /// Current tab selection
    @Published public var selectedTab = 0
    
    /// Current navigation arguments
    @Published public var currentArguments: (any BaseArgument)?
    
    /// Data environment for dependency injection
    private let dataEnvironment: DataEnvironment
    
    public init(dataEnvironment: DataEnvironment) {
        self.dataEnvironment = dataEnvironment
    }
    
    // MARK: - Navigation Methods
    
    /// Navigate to a route
    public func navigateTo(_ route: RoutePath) {
        currentArguments = nil
        navigationPath.append(route)
    }
    
    /// Navigate to a route with arguments
    public func navigateTo<T: BaseArgument>(_ route: RoutePath, arguments: T) {
        currentArguments = arguments
        navigationPath.append(route)
    }
    
    /// Navigate back
    public func navigateBack() {
        guard !navigationPath.isEmpty else { return }
        navigationPath.removeLast()
    }
    
    /// Navigate to root
    public func navigateToRoot() {
        navigationPath = NavigationPath()
    }
    
    /// Replace current route
    public func replaceWith(_ route: RoutePath) {
        if !navigationPath.isEmpty {
            navigationPath.removeLast()
        }
        navigationPath.append(route)
    }
    
    /// Navigate and clear stack
    public func navigateAndClearStack(to route: RoutePath) {
        navigationPath = NavigationPath()
        navigationPath.append(route)
    }
    
    // MARK: - View Builder
    
    @ViewBuilder
    public func buildView(for route: RoutePath) -> some View {
        switch route {
        case .splash:
            SplashView()
                .environmentObject(dataEnvironment)
        case .login:
            LoginView(arguments: currentArguments as? AuthArgument)
                .environmentObject(dataEnvironment)
        case .home:
            HomeView()
                .environmentObject(dataEnvironment)
        case .profile:
            ProfileView(arguments: currentArguments as? ProfileArgument)
                .environmentObject(dataEnvironment)
        case .settings:
            SettingsView()
                .environmentObject(dataEnvironment)
        case .movieList:
            MovieListView(arguments: currentArguments as? MovieArgument)
                .environmentObject(dataEnvironment)
        case .movieDetails:
            MovieDetailsView(arguments: currentArguments as? MovieArgument)
                .environmentObject(dataEnvironment)
        case .unknown:
            Text("Unknown Route")
        }
    }
    
    // MARK: - Root View
    
    public func createRootView() -> some View {
        NavigationStack(path: $navigationPath) {
            // Start with splash screen
            SplashView()
                .environmentObject(dataEnvironment)
                .navigationDestination(for: RoutePath.self) { route in
                    buildView(for: route)
                }
        }
        .environmentObject(self)
    }
}

