//
//  KeychainManager.swift
//  Data
//
//  Created by Shahriar Rahman Shaon on 28/8/25.
//

import Foundation
import Security
import Combine
import domain_layer

/// Keychain manager for secure token storage
public final class KeychainManager {
    
    // MARK: - Properties
    private let service: String
    private let accessGroup: String?
    private let queue: DispatchQueue
    
    // MARK: - Initialization
    public init(service: String? = nil, accessGroup: String? = nil) {
        self.service = service ?? Bundle.main.bundleIdentifier ?? "com.app.swiftui-template"
        self.accessGroup = accessGroup
        self.queue = DispatchQueue(label: "KeychainManager.queue", qos: .userInitiated)
        
        Logger.info("KeychainManager initialized with service: \(self.service)")
    }
    
    // MARK: - Public Methods
    
    /// Save data to keychain
    /// - Parameters:
    ///   - data: Data to save
    ///   - key: Keychain key
    /// - Returns: Publisher emitting success or DataError
    public func save(_ data: Data, forKey key: String) -> AnyPublisher<Void, DataError> {
        return Future { [weak self] promise in
            guard let self = self else {
                promise(.failure(DataError.storage("KeychainManager deallocated")))
                return
            }
            
            self.queue.async {
                let query = self.buildQuery(for: key)
                let attributes: [String: Any] = [
                    kSecValueData as String: data
                ]
                
                // Try to update existing item first
                let updateStatus = SecItemUpdate(query as CFDictionary, attributes as CFDictionary)
                
                if updateStatus == errSecSuccess {
                    Logger.debug("Updated keychain item: \(key)")
                    promise(.success(()))
                    return
                }
                
                // If update failed, try to add new item
                var addQuery = query
                addQuery[kSecValueData as String] = data
                
                let addStatus = SecItemAdd(addQuery as CFDictionary, nil)
                
                if addStatus == errSecSuccess {
                    Logger.debug("Added keychain item: \(key)")
                    promise(.success(()))
                } else {
                    let errorMessage = "Failed to save to keychain: \(self.keychainErrorMessage(addStatus))"
                    Logger.error(errorMessage)
                    promise(.failure(DataError.storage(errorMessage)))
                }
            }
        }
        .eraseToAnyPublisher()
    }
    
    /// Save string to keychain
    /// - Parameters:
    ///   - string: String to save
    ///   - key: Keychain key
    /// - Returns: Publisher emitting success or DataError
    public func save(_ string: String, forKey key: String) -> AnyPublisher<Void, DataError> {
        guard let data = string.data(using: .utf8) else {
            return Fail(error: DataError.storage("Failed to convert string to data"))
                .eraseToAnyPublisher()
        }
        return save(data, forKey: key)
    }
    
    /// Save Codable object to keychain
    /// - Parameters:
    ///   - object: Object to save
    ///   - key: Keychain key
    /// - Returns: Publisher emitting success or DataError
    public func save<T: Codable>(_ object: T, forKey key: String) -> AnyPublisher<Void, DataError> {
        do {
            let encoder = JSONEncoder()
            encoder.dateEncodingStrategy = .iso8601
            let data = try encoder.encode(object)
            return save(data, forKey: key)
        } catch {
            return Fail(error: DataError.parsing("Failed to encode object: \(error.localizedDescription)"))
                .eraseToAnyPublisher()
        }
    }
    
    /// Retrieve data from keychain
    /// - Parameter key: Keychain key
    /// - Returns: Publisher emitting data or DataError
    public func retrieveData(forKey key: String) -> AnyPublisher<Data?, DataError> {
        return Future { [weak self] promise in
            guard let self = self else {
                promise(.failure(DataError.storage("KeychainManager deallocated")))
                return
            }
            
            self.queue.async {
                var query = self.buildQuery(for: key)
                query[kSecReturnData as String] = true
                query[kSecMatchLimit as String] = kSecMatchLimitOne
                
                var result: AnyObject?
                let status = SecItemCopyMatching(query as CFDictionary, &result)
                
                if status == errSecSuccess {
                    Logger.debug("Retrieved keychain item: \(key)")
                    promise(.success(result as? Data))
                } else if status == errSecItemNotFound {
                    Logger.debug("Keychain item not found: \(key)")
                    promise(.success(nil))
                } else {
                    let errorMessage = "Failed to retrieve from keychain: \(self.keychainErrorMessage(status))"
                    Logger.error(errorMessage)
                    promise(.failure(DataError.storage(errorMessage)))
                }
            }
        }
        .eraseToAnyPublisher()
    }
    
    /// Retrieve string from keychain
    /// - Parameter key: Keychain key
    /// - Returns: Publisher emitting string or DataError
    public func retrieveString(forKey key: String) -> AnyPublisher<String?, DataError> {
        return retrieveData(forKey: key)
            .map { data in
                guard let data = data else { return nil }
                return String(data: data, encoding: .utf8)
            }
            .eraseToAnyPublisher()
    }
    
    /// Retrieve Codable object from keychain
    /// - Parameters:
    ///   - type: Type of object to retrieve
    ///   - key: Keychain key
    /// - Returns: Publisher emitting object or DataError
    public func retrieve<T: Codable>(_ type: T.Type, forKey key: String) -> AnyPublisher<T?, DataError> {
        return retrieveData(forKey: key)
            .tryMap { data in
                guard let data = data else { return nil }
                
                let decoder = JSONDecoder()
                decoder.dateDecodingStrategy = .iso8601
                return try decoder.decode(type, from: data)
            }
            .mapError { error in
                if let dataError = error as? DataError {
                    return dataError
                }
                return DataError.parsing("Failed to decode object: \(error.localizedDescription)")
            }
            .eraseToAnyPublisher()
    }
    
    /// Delete item from keychain
    /// - Parameter key: Keychain key
    /// - Returns: Publisher emitting success status or DataError
    public func delete(forKey key: String) -> AnyPublisher<Bool, DataError> {
        return Future { [weak self] promise in
            guard let self = self else {
                promise(.failure(DataError.storage("KeychainManager deallocated")))
                return
            }
            
            self.queue.async {
                let query = self.buildQuery(for: key)
                let status = SecItemDelete(query as CFDictionary)
                
                if status == errSecSuccess {
                    Logger.debug("Deleted keychain item: \(key)")
                    promise(.success(true))
                } else if status == errSecItemNotFound {
                    Logger.debug("Keychain item not found for deletion: \(key)")
                    promise(.success(false))
                } else {
                    let errorMessage = "Failed to delete from keychain: \(self.keychainErrorMessage(status))"
                    Logger.error(errorMessage)
                    promise(.failure(DataError.storage(errorMessage)))
                }
            }
        }
        .eraseToAnyPublisher()
    }
    
    /// Clear all items for this service
    /// - Returns: Publisher emitting success status or DataError
    public func clearAll() -> AnyPublisher<Bool, DataError> {
        return Future { [weak self] promise in
            guard let self = self else {
                promise(.failure(DataError.storage("KeychainManager deallocated")))
                return
            }
            
            self.queue.async {
                var query: [String: Any] = [
                    kSecClass as String: kSecClassGenericPassword,
                    kSecAttrService as String: self.service
                ]
                
                if let accessGroup = self.accessGroup {
                    query[kSecAttrAccessGroup as String] = accessGroup
                }
                
                let status = SecItemDelete(query as CFDictionary)
                
                if status == errSecSuccess || status == errSecItemNotFound {
                    Logger.info("Cleared all keychain items for service: \(self.service)")
                    promise(.success(true))
                } else {
                    let errorMessage = "Failed to clear keychain: \(self.keychainErrorMessage(status))"
                    Logger.error(errorMessage)
                    promise(.failure(DataError.storage(errorMessage)))
                }
            }
        }
        .eraseToAnyPublisher()
    }
    
    /// Check if key exists in keychain
    /// - Parameter key: Keychain key
    /// - Returns: Publisher emitting existence status
    public func keyExists(_ key: String) -> AnyPublisher<Bool, DataError> {
        return retrieveData(forKey: key)
            .map { $0 != nil }
            .eraseToAnyPublisher()
    }
    
    // MARK: - Private Methods
    
    /// Build keychain query dictionary
    /// - Parameter key: Keychain key
    /// - Returns: Query dictionary
    private func buildQuery(for key: String) -> [String: Any] {
        var query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: key,
            kSecAttrAccessible as String: kSecAttrAccessibleWhenUnlockedThisDeviceOnly
        ]
        
        if let accessGroup = accessGroup {
            query[kSecAttrAccessGroup as String] = accessGroup
        }
        
        return query
    }
    
    /// Convert keychain error code to readable message
    /// - Parameter status: OSStatus error code
    /// - Returns: Human-readable error message
    private func keychainErrorMessage(_ status: OSStatus) -> String {
        switch status {
        case errSecItemNotFound:
            return "Item not found"
        case errSecDuplicateItem:
            return "Duplicate item"
        case errSecAuthFailed:
            return "Authentication failed"
        case errSecUserCancel:
            return "User cancelled"
        case errSecParam:
            return "Invalid parameters"
        case errSecAllocate:
            return "Memory allocation failed"
        case errSecNotAvailable:
            return "Keychain not available"
        case errSecDecode:
            return "Unable to decode"
        case errSecInteractionNotAllowed:
            return "Interaction not allowed"
        default:
            return "Keychain error \(status)"
        }
    }
}

// MARK: - Token Management
public extension KeychainManager {
    
    /// Save access token
    /// - Parameter token: Access token
    /// - Returns: Publisher emitting success or DataError
    func saveAccessToken(_ token: String) -> AnyPublisher<Void, DataError> {
        return save(token, forKey: "access_token")
    }
    
    /// Retrieve access token
    /// - Returns: Publisher emitting access token or DataError
    func getAccessToken() -> AnyPublisher<String?, DataError> {
        return retrieveString(forKey: "access_token")
    }
    
    /// Save refresh token
    /// - Parameter token: Refresh token
    /// - Returns: Publisher emitting success or DataError
    func saveRefreshToken(_ token: String) -> AnyPublisher<Void, DataError> {
        return save(token, forKey: "refresh_token")
    }
    
    /// Retrieve refresh token
    /// - Returns: Publisher emitting refresh token or DataError
    func getRefreshToken() -> AnyPublisher<String?, DataError> {
        return retrieveString(forKey: "refresh_token")
    }
    
    /// Clear all tokens
    /// - Returns: Publisher emitting success status or DataError
    func clearTokens() -> AnyPublisher<Bool, DataError> {
        return Publishers.Zip(
            delete(forKey: "access_token"),
            delete(forKey: "refresh_token")
        )
        .map { _, _ in true }
        .eraseToAnyPublisher()
    }
}
