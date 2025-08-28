//
//  DIContainer.swift
//  Data
//
//  Created by Shahriar Rahman Shaon on 28/8/25.
//

import Foundation

/// Dependency Injection Container using Swift generics and type erasure
public final class DIContainer {
    
    // MARK: - Singleton
    public static let shared = DIContainer()
    
    // MARK: - Private Properties
    private var services: [String: Any] = [:]
    private var singletonFactories: [String: () -> Any] = [:]
    private var singletonInstances: [String: Any] = [:]
    private let queue = DispatchQueue(label: "DIContainer.queue", attributes: .concurrent)
    
    // MARK: - Initialization
    private init() {}
    
    // MARK: - Registration Methods
    
    /// Register an instance directly
    /// - Parameter instance: The instance to register
    public func register<T>(_ instance: T) {
        let key = String(describing: T.self)
        queue.async(flags: .barrier) {
            self.services[key] = instance
            Logger.debug("Registered instance: \(key)")
        }
    }
    
    /// Register a singleton factory
    /// - Parameter factory: Factory closure to create the instance
    public func registerSingleton<T>(_ factory: @escaping () -> T) {
        let key = String(describing: T.self)
        queue.async(flags: .barrier) {
            self.singletonFactories[key] = factory
            Logger.debug("Registered singleton factory: \(key)")
        }
    }
    
    /// Register a singleton factory with dependencies
    /// - Parameter factory: Factory closure that receives the container
    public func registerSingleton<T>(_ factory: @escaping (DIContainer) -> T) {
        let key = String(describing: T.self)
        queue.async(flags: .barrier) {
            self.singletonFactories[key] = { factory(self) }
            Logger.debug("Registered singleton factory with dependencies: \(key)")
        }
    }
    
    // MARK: - Resolution Methods
    
    /// Resolve an instance by type
    /// - Returns: The resolved instance
    /// - Throws: Fatal error if type is not registered
    public func resolve<T>() -> T {
        let key = String(describing: T.self)
        
        return queue.sync {
            // Check for direct instance first
            if let instance = services[key] as? T {
                return instance
            }
            
            // Check for singleton instance
            if let singletonInstance = singletonInstances[key] as? T {
                return singletonInstance
            }
            
            // Check for singleton factory
            if let factory = singletonFactories[key] {
                let instance = factory() as! T
                singletonInstances[key] = instance
                Logger.debug("Created singleton instance: \(key)")
                return instance
            }
            
            // Type not registered
            Logger.error("Type \(key) is not registered in DIContainer")
            fatalError("Type \(key) is not registered in DIContainer")
        }
    }
    
    /// Try to resolve an instance by type (safe version)
    /// - Returns: The resolved instance or nil if not found
    public func tryResolve<T>() -> T? {
        let key = String(describing: T.self)
        
        return queue.sync {
            // Check for direct instance first
            if let instance = services[key] as? T {
                return instance
            }
            
            // Check for singleton instance
            if let singletonInstance = singletonInstances[key] as? T {
                return singletonInstance
            }
            
            // Check for singleton factory
            if let factory = singletonFactories[key] {
                let instance = factory() as! T
                singletonInstances[key] = instance
                Logger.debug("Created singleton instance: \(key)")
                return instance
            }
            
            return nil
        }
    }
    
    // MARK: - Utility Methods
    
    /// Unregister a type
    /// - Parameter type: The type to unregister
    public func unregister<T>(_ type: T.Type) {
        let key = String(describing: T.self)
        queue.async(flags: .barrier) {
            self.services.removeValue(forKey: key)
            self.singletonFactories.removeValue(forKey: key)
            self.singletonInstances.removeValue(forKey: key)
            Logger.debug("Unregistered: \(key)")
        }
    }
    
    /// Check if a type is registered
    /// - Parameter type: The type to check
    /// - Returns: True if registered, false otherwise
    public func isRegistered<T>(_ type: T.Type) -> Bool {
        let key = String(describing: T.self)
        return queue.sync {
            return services[key] != nil || 
                   singletonFactories[key] != nil || 
                   singletonInstances[key] != nil
        }
    }
    
    /// Clear all registrations
    public func clearAll() {
        queue.async(flags: .barrier) {
            self.services.removeAll()
            self.singletonFactories.removeAll()
            self.singletonInstances.removeAll()
            Logger.info("Cleared all DIContainer registrations")
        }
    }
    
    /// Get all registered type names (for debugging)
    public var registeredTypes: [String] {
        return queue.sync {
            let serviceKeys = Set(services.keys)
            let factoryKeys = Set(singletonFactories.keys)
            let instanceKeys = Set(singletonInstances.keys)
            return Array(serviceKeys.union(factoryKeys).union(instanceKeys)).sorted()
        }
    }
}
