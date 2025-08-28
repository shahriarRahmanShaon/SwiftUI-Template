//
//  LocalStorageManager.swift
//  Data
//
//  Created by Shahriar Rahman Shaon on 28/8/25.
//

import Foundation
import Combine

/// Local storage manager using UserDefaults
public final class LocalStorageManager: LocalStorageProtocol {
    
    // MARK: - Properties
    private let userDefaults: UserDefaults
    private let jsonEncoder: JSONEncoder
    private let jsonDecoder: JSONDecoder
    private let queue: DispatchQueue
    
    // MARK: - Initialization
    public init(userDefaults: UserDefaults = .standard) {
        self.userDefaults = userDefaults
        self.queue = DispatchQueue(label: "LocalStorageManager.queue", qos: .utility)
        
        // Configure JSON encoder/decoder
        self.jsonEncoder = JSONEncoder()
        self.jsonEncoder.dateEncodingStrategy = .iso8601
        
        self.jsonDecoder = JSONDecoder()
        self.jsonDecoder.dateDecodingStrategy = .iso8601
        
        Logger.info("LocalStorageManager initialized")
    }
    
    // MARK: - LocalStorageProtocol Implementation
    
    public func save<T: Codable>(_ object: T, forKey key: String) -> AnyPublisher<Void, DataError> {
        return Future { [weak self] promise in
            guard let self = self else {
                promise(.failure(DataError.storage("LocalStorageManager deallocated")))
                return
            }
            
            self.queue.async {
                do {
                    let data = try self.jsonEncoder.encode(object)
                    self.userDefaults.set(data, forKey: key)
                    
                    Logger.debug("Saved object to storage: \(key)")
                    promise(.success(()))
                } catch {
                    let errorMessage = "Failed to save object for key '\(key)': \(error.localizedDescription)"
                    Logger.error(errorMessage)
                    promise(.failure(DataError.storage(errorMessage)))
                }
            }
        }
        .eraseToAnyPublisher()
    }
    
    public func retrieve<T: Codable>(_ type: T.Type, forKey key: String) -> AnyPublisher<T?, DataError> {
        return Future { [weak self] promise in
            guard let self = self else {
                promise(.failure(DataError.storage("LocalStorageManager deallocated")))
                return
            }
            
            self.queue.async {
                guard let data = self.userDefaults.data(forKey: key) else {
                    Logger.debug("No data found for key: \(key)")
                    promise(.success(nil))
                    return
                }
                
                do {
                    let object = try self.jsonDecoder.decode(type, from: data)
                    Logger.debug("Retrieved object from storage: \(key)")
                    promise(.success(object))
                } catch {
                    let errorMessage = "Failed to retrieve object for key '\(key)': \(error.localizedDescription)"
                    Logger.error(errorMessage)
                    promise(.failure(DataError.parsing(errorMessage)))
                }
            }
        }
        .eraseToAnyPublisher()
    }
    
    public func delete(forKey key: String) -> AnyPublisher<Bool, DataError> {
        return Future { [weak self] promise in
            guard let self = self else {
                promise(.failure(DataError.storage("LocalStorageManager deallocated")))
                return
            }
            
            self.queue.async {
                let existedBefore = self.userDefaults.object(forKey: key) != nil
                self.userDefaults.removeObject(forKey: key)
                
                Logger.debug("Deleted object from storage: \(key)")
                promise(.success(existedBefore))
            }
        }
        .eraseToAnyPublisher()
    }
    
    public func clearAll() -> AnyPublisher<Bool, DataError> {
        return Future { [weak self] promise in
            guard let self = self else {
                promise(.failure(DataError.storage("LocalStorageManager deallocated")))
                return
            }
            
            self.queue.async {
                do {
                    guard let bundleId = Bundle.main.bundleIdentifier else {
                        promise(.failure(DataError.storage("Cannot get bundle identifier")))
                        return
                    }
                    
                    self.userDefaults.removePersistentDomain(forName: bundleId)
                    self.userDefaults.synchronize()
                    
                    Logger.info("Cleared all data from local storage")
                    promise(.success(true))
                } catch {
                    let errorMessage = "Failed to clear all storage: \(error.localizedDescription)"
                    Logger.error(errorMessage)
                    promise(.failure(DataError.storage(errorMessage)))
                }
            }
        }
        .eraseToAnyPublisher()
    }
}

// MARK: - Additional Methods
public extension LocalStorageManager {
    
    /// Save a simple value (String, Int, Bool, etc.)
    /// - Parameters:
    ///   - value: Value to save
    ///   - key: Storage key
    /// - Returns: Publisher emitting success or DataError
    func saveValue<T>(_ value: T, forKey key: String) -> AnyPublisher<Void, DataError> {
        return Future { [weak self] promise in
            guard let self = self else {
                promise(.failure(DataError.storage("LocalStorageManager deallocated")))
                return
            }
            
            self.queue.async {
                self.userDefaults.set(value, forKey: key)
                Logger.debug("Saved value to storage: \(key)")
                promise(.success(()))
            }
        }
        .eraseToAnyPublisher()
    }
    
    /// Retrieve a simple value
    /// - Parameters:
    ///   - type: Type of value to retrieve
    ///   - key: Storage key
    /// - Returns: Publisher emitting value or DataError
    func retrieveValue<T>(_ type: T.Type, forKey key: String) -> AnyPublisher<T?, DataError> {
        return Future { [weak self] promise in
            guard let self = self else {
                promise(.failure(DataError.storage("LocalStorageManager deallocated")))
                return
            }
            
            self.queue.async {
                let value = self.userDefaults.object(forKey: key) as? T
                Logger.debug("Retrieved value from storage: \(key)")
                promise(.success(value))
            }
        }
        .eraseToAnyPublisher()
    }
    
    /// Check if key exists
    /// - Parameter key: Storage key
    /// - Returns: Publisher emitting existence status
    func keyExists(_ key: String) -> AnyPublisher<Bool, DataError> {
        return Future { [weak self] promise in
            guard let self = self else {
                promise(.failure(DataError.storage("LocalStorageManager deallocated")))
                return
            }
            
            self.queue.async {
                let exists = self.userDefaults.object(forKey: key) != nil
                promise(.success(exists))
            }
        }
        .eraseToAnyPublisher()
    }
    
    /// Get all keys with a specific prefix
    /// - Parameter prefix: Key prefix to filter by
    /// - Returns: Array of matching keys
    func getKeys(withPrefix prefix: String) -> [String] {
        return userDefaults.dictionaryRepresentation().keys.filter { $0.hasPrefix(prefix) }
    }
    
    /// Get storage size estimation
    /// - Returns: Estimated size in bytes
    func getStorageSize() -> Int {
        let dictionary = userDefaults.dictionaryRepresentation()
        do {
            let data = try JSONSerialization.data(withJSONObject: dictionary)
            return data.count
        } catch {
            Logger.warning("Failed to estimate storage size: \(error.localizedDescription)")
            return 0
        }
    }
}
