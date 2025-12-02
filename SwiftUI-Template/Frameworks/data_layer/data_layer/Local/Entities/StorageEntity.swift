//
//  StorageEntity.swift
//  Data
//
//  Created by Shahriar Rahman Shaon on 28/8/25.
//

import Foundation
import Combine
import domain_layer

/// Protocol for entities that can be stored locally
public protocol StorageEntity: Codable {
    /// Unique storage key for this entity
    var storageKey: String { get }
    
    /// Save entity to storage
    /// - Returns: Publisher emitting success or DataError
    func saveToStorage() -> AnyPublisher<Void, DataError>
    
    /// Retrieve entity from storage
    /// - Returns: Publisher emitting entity or DataError
    static func retrieveFromStorage() -> AnyPublisher<Self?, DataError>
    
    /// Delete entity from storage
    /// - Returns: Publisher emitting success status or DataError
    func deleteFromStorage() -> AnyPublisher<Bool, DataError>
}

// MARK: - Default Implementation
public extension StorageEntity {
    
    /// Default save implementation using DIContainer
    func saveToStorage() -> AnyPublisher<Void, DataError> {
        let localStorage: LocalStorageProtocol = DIContainer.shared.resolve()
        return localStorage.save(self, forKey: storageKey)
    }
    
    /// Default retrieve implementation using DIContainer
    static func retrieveFromStorage() -> AnyPublisher<Self?, DataError> {
        let localStorage: LocalStorageProtocol = DIContainer.shared.resolve()
        return localStorage.retrieve(Self.self, forKey: Self.defaultStorageKey)
    }
    
    /// Default delete implementation using DIContainer
    func deleteFromStorage() -> AnyPublisher<Bool, DataError> {
        let localStorage: LocalStorageProtocol = DIContainer.shared.resolve()
        return localStorage.delete(forKey: storageKey)
    }
    
    /// Default storage key based on type name
    static var defaultStorageKey: String {
        return String(describing: Self.self)
    }
}

// MARK: - Secure Storage Entity Protocol
/// Protocol for entities that require secure storage (keychain)
public protocol SecureStorageEntity: Codable {
    /// Unique storage key for this entity
    var storageKey: String { get }
    
    /// Save entity to secure storage
    /// - Returns: Publisher emitting success or DataError
    func saveToSecureStorage() -> AnyPublisher<Void, DataError>
    
    /// Retrieve entity from secure storage
    /// - Returns: Publisher emitting entity or DataError
    static func retrieveFromSecureStorage() -> AnyPublisher<Self?, DataError>
    
    /// Delete entity from secure storage
    /// - Returns: Publisher emitting success status or DataError
    func deleteFromSecureStorage() -> AnyPublisher<Bool, DataError>
}

// MARK: - Secure Storage Default Implementation
public extension SecureStorageEntity {
    
    /// Default secure save implementation using DIContainer
    func saveToSecureStorage() -> AnyPublisher<Void, DataError> {
        let keychainManager: KeychainManager = DIContainer.shared.resolve()
        return keychainManager.save(self, forKey: storageKey)
    }
    
    /// Default secure retrieve implementation using DIContainer
    static func retrieveFromSecureStorage() -> AnyPublisher<Self?, DataError> {
        let keychainManager: KeychainManager = DIContainer.shared.resolve()
        return keychainManager.retrieve(Self.self, forKey: Self.defaultStorageKey)
    }
    
    /// Default secure delete implementation using DIContainer
    func deleteFromSecureStorage() -> AnyPublisher<Bool, DataError> {
        let keychainManager: KeychainManager = DIContainer.shared.resolve()
        return keychainManager.delete(forKey: storageKey)
    }
    
    /// Default storage key based on type name
    static var defaultStorageKey: String {
        return String(describing: Self.self)
    }
}
