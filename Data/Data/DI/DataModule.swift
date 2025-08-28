//
//  DataModule.swift
//  Data
//
//  Created by Shahriar Rahman Shaon on 28/8/25.
//

import Foundation

/// Module responsible for setting up all data layer dependencies
public final class DataModule {
    
    // MARK: - Singleton
    public static let shared = DataModule()
    
    // MARK: - Private Properties
    private let container = DIContainer.shared
    private var isInjected = false
    
    // MARK: - Initialization
    private init() {}
    
    // MARK: - Public Methods
    
    /// Inject all data layer dependencies
    public func injectDependencies() {
        guard !isInjected else {
            Logger.warning("Dependencies already injected")
            return
        }
        
        Logger.info("Starting data layer dependency injection")
        
        injectApiClient()
        injectLocalStorage()
        injectRepositories()
        
        isInjected = true
        Logger.info("Data layer dependency injection completed")
    }
    
    /// Remove all dependencies
    public func removeDependencies() {
        container.clearAll()
        isInjected = false
        Logger.info("Removed all data layer dependencies")
    }
    
    // MARK: - Private Injection Methods
    
    /// Inject API client dependencies
    private func injectApiClient() {
        // Register ApiClient as singleton
        container.registerSingleton { () -> ApiClientProtocol in
            let baseURL = self.getBaseURL()
            let client = ApiClient(baseURL: baseURL)
            Logger.debug("Created ApiClient with baseURL: \(baseURL)")
            return client
        }
    }
    
    /// Inject local storage dependencies
    private func injectLocalStorage() {
        // Register LocalStorageManager as singleton
        container.registerSingleton { () -> LocalStorageProtocol in
            let manager = LocalStorageManager()
            Logger.debug("Created LocalStorageManager")
            return manager
        }
        
        // Register KeychainManager as singleton
        container.registerSingleton { () -> KeychainManager in
            let manager = KeychainManager()
            Logger.debug("Created KeychainManager")
            return manager
        }
    }
    
    /// Inject repository dependencies
    private func injectRepositories() {
        // Register AuthRepository
        container.registerSingleton { (container: DIContainer) -> AuthRepositoryProtocol in
            let apiClient: ApiClientProtocol = container.resolve()
            let localStorage: LocalStorageProtocol = container.resolve()
            let keychainManager: KeychainManager = container.resolve()
            
            let repository = AuthRepositoryImpl(
                apiClient: apiClient,
                localStorage: localStorage,
                keychainManager: keychainManager
            )
            Logger.debug("Created AuthRepositoryImpl")
            return repository
        }
        
        // Register MovieRepository
        container.registerSingleton { (container: DIContainer) -> MovieRepositoryProtocol in
            let apiClient: ApiClientProtocol = container.resolve()
            let localStorage: LocalStorageProtocol = container.resolve()
            
            let repository = MovieRepositoryImpl(
                apiClient: apiClient,
                localStorage: localStorage
            )
            Logger.debug("Created MovieRepositoryImpl")
            return repository
        }
        
        // Register LocationRepository
        container.registerSingleton { (container: DIContainer) -> LocationRepositoryProtocol in
            let localStorage: LocalStorageProtocol = container.resolve()
            
            let repository = LocationRepositoryImpl(
                localStorage: localStorage
            )
            Logger.debug("Created LocationRepositoryImpl")
            return repository
        }
        
        // Register AppRepository
        container.registerSingleton { (container: DIContainer) -> AppRepositoryProtocol in
            let localStorage: LocalStorageProtocol = container.resolve()
            
            let repository = AppRepositoryImpl(
                localStorage: localStorage
            )
            Logger.debug("Created AppRepositoryImpl")
            return repository
        }
    }
    
    // MARK: - Configuration Helpers
    
    /// Get base URL from configuration
    private func getBaseURL() -> String {
        guard let infoPlist = Bundle.main.infoDictionary else {
            Logger.warning("Could not find Info.plist")
            return "https://api.example.com"
        }
        
        // Try to get from Info.plist first
        if let baseURL = infoPlist["API_BASE_URL"] as? String, !baseURL.isEmpty {
            return baseURL
        }
        
        // Fallback to environment-specific URLs
        #if DEBUG
        return "https://api-dev.example.com"
        #elseif STAGING
        return "https://api-staging.example.com"
        #else
        return "https://api.example.com"
        #endif
    }
}
