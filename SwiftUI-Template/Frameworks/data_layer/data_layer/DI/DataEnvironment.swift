//
//  DataEnvironment.swift
//  Data
//
//  Created by Shahriar Rahman Shaon on 28/8/25.
//

import SwiftUI
import Combine
import domain_layer


/// Observable environment object containing all repository protocols
/// This serves as the primary dependency injection mechanism for SwiftUI
/// Now also integrates with the navigation system for seamless DI throughout the app
@MainActor
public final class DataEnvironment: ObservableObject {
    
    // MARK: - Published Properties
    @Published public private(set) var authRepository: AuthRepositoryProtocol?
    @Published public private(set) var movieRepository: MovieRepositoryProtocol?
    @Published public private(set) var locationRepository: LocationRepositoryProtocol?
    @Published public private(set) var appRepository: AppRepositoryProtocol?
    
    // MARK: - Private Properties
    private let container = DIContainer.shared
    private var cancellables = Set<AnyCancellable>()
    
    // MARK: - Navigation Integration
    
    /// Router instance for navigation (lazy initialization to avoid circular dependency)
    private var _router: AppRouter?
    
    /// Get the app router instance
    public var router: AppRouter {
        if _router == nil {
            _router = AppRouter(dataEnvironment: self)
        }
        return _router!
    }
    
    // MARK: - Initialization
    public init() {
        setupRepositories()
        Logger.info("DataEnvironment initialized")
    }
    
    // MARK: - Public Methods
    
    /// Refresh all repositories (useful after dependency re-injection)
    public func refreshRepositories() {
        setupRepositories()
        Logger.info("DataEnvironment repositories refreshed")
    }
    
    /// Check if all repositories are available
    public var areRepositoriesAvailable: Bool {
        return authRepository != nil &&
               movieRepository != nil &&
               locationRepository != nil &&
               appRepository != nil
    }
    
    /// Generic method to resolve any dependency from the container
    /// - Parameter type: The type to resolve
    /// - Returns: The resolved instance
    /// - Throws: DIError if the dependency cannot be resolved
    public func resolve<T>(_ type: T.Type) throws -> T {
        return try container.resolve(type)
    }
    
    // MARK: - Simple Navigation Helper Methods
    
    /// Navigate to a route
    public func navigateTo(_ routePath: RoutePath) {
        router.navigateTo(routePath)
    }
    
    /// Navigate to a route with arguments
    public func navigateTo<T: BaseArgument>(_ routePath: RoutePath, arguments: T) {
        router.navigateTo(routePath, arguments: arguments)
    }
    
    /// Navigate back
    public func navigateBack() {
        router.navigateBack()
    }
    
    // MARK: - Private Methods
    
    /// Setup all repositories from DIContainer
    private func setupRepositories() {
        // Resolve repositories from DIContainer
        authRepository = container.tryResolve()
        movieRepository = container.tryResolve()
        locationRepository = container.tryResolve()
        appRepository = container.tryResolve()
        
        // Log status
        logRepositoryStatus()
    }
    
    /// Log the status of repository resolution
    private func logRepositoryStatus() {
        let statuses = [
            ("AuthRepository", authRepository != nil),
            ("MovieRepository", movieRepository != nil),
            ("LocationRepository", locationRepository != nil),
            ("AppRepository", appRepository != nil)
        ]
        
        statuses.forEach { name, isAvailable in
            let status = isAvailable ? "✅" : "❌"
            Logger.debug("\(status) \(name): \(isAvailable ? "Available" : "Not Available")")
        }
        
        if areRepositoriesAvailable {
            Logger.info("All repositories are available in DataEnvironment")
        } else {
            Logger.warning("Some repositories are not available in DataEnvironment")
        }
    }
}

// MARK: - SwiftUI Environment Key
struct DataEnvironmentKey: EnvironmentKey {
    static let defaultValue = DataEnvironment()
}

// MARK: - EnvironmentValues Extension
public extension EnvironmentValues {
    var dataEnvironment: DataEnvironment {
        get { self[DataEnvironmentKey.self] }
        set { self[DataEnvironmentKey.self] = newValue }
    }
}
