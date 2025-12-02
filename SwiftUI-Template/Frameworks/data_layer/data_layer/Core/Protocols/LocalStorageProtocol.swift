//
//  LocalStorageProtocol.swift
//  Data
//
//  Created by Shahriar Rahman Shaon on 28/8/25.
//

import Foundation
import Combine
import domain_layer

/// Protocol defining the interface for local storage implementations
protocol LocalStorageProtocol {
    /// Save an object to local storage
    /// - Parameters:
    ///   - object: The object to save (must be Codable)
    ///   - key: The storage key
    /// - Returns: Publisher emitting success or DataError
    func save<T: Codable>(_ object: T, forKey key: String) -> AnyPublisher<Void, DataError>
    
    /// Retrieve an object from local storage
    /// - Parameters:
    ///   - type: The type of object to retrieve
    ///   - key: The storage key
    /// - Returns: Publisher emitting the object (if found) or DataError
    func retrieve<T: Codable>(_ type: T.Type, forKey key: String) -> AnyPublisher<T?, DataError>
    
    /// Delete an object from local storage
    /// - Parameter key: The storage key
    /// - Returns: Publisher emitting success status or DataError
    func delete(forKey key: String) -> AnyPublisher<Bool, DataError>
    
    /// Clear all stored data
    /// - Returns: Publisher emitting success status or DataError
    func clearAll() -> AnyPublisher<Bool, DataError>
}
