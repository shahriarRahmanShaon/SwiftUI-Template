//
//  DataEnvironment.swift
//  Data
//
//  Created by Shahriar Rahman Shaon on 28/8/25.
//

import SwiftUI
import Combine

/// Observable environment object containing all repository protocols
/// This serves as the primary dependency injection mechanism for SwiftUI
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
