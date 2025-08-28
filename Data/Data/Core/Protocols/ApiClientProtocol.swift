//
//  ApiClientProtocol.swift
//  Data
//
//  Created by Shahriar Rahman Shaon on 28/8/25.
//

import Foundation
import Combine

/// Protocol defining the interface for API client implementations
protocol ApiClientProtocol {
    /// Base URL for API requests
    var baseURL: String { get }
    
    /// Custom headers to be included in all requests
    var customHeaders: [String: String] { get set }
    
    /// Perform GET request
    /// - Parameters:
    ///   - endpoint: The API endpoint path
    ///   - parameters: Optional query parameters
    ///   - isAuthenticationRequired: Whether to include auth headers
    /// - Returns: Publisher emitting the decoded response or DataError
    func get<T: Codable>(_ endpoint: String, parameters: [String: Any]?, isAuthenticationRequired: Bool) -> AnyPublisher<T, DataError>
    
    /// Perform POST request
    /// - Parameters:
    ///   - endpoint: The API endpoint path
    ///   - body: Optional request body
    ///   - isAuthenticationRequired: Whether to include auth headers
    /// - Returns: Publisher emitting the decoded response or DataError
    func post<T: Codable>(_ endpoint: String, body: Encodable?, isAuthenticationRequired: Bool) -> AnyPublisher<T, DataError>
    
    /// Perform PUT request
    /// - Parameters:
    ///   - endpoint: The API endpoint path
    ///   - body: Optional request body
    ///   - isAuthenticationRequired: Whether to include auth headers
    /// - Returns: Publisher emitting the decoded response or DataError
    func put<T: Codable>(_ endpoint: String, body: Encodable?, isAuthenticationRequired: Bool) -> AnyPublisher<T, DataError>
    
    /// Perform DELETE request
    /// - Parameters:
    ///   - endpoint: The API endpoint path
    ///   - isAuthenticationRequired: Whether to include auth headers
    /// - Returns: Publisher emitting the decoded response or DataError
    func delete<T: Codable>(_ endpoint: String, isAuthenticationRequired: Bool) -> AnyPublisher<T, DataError>
}
