//
//  RepositoryProtocol.swift
//  Data
//
//  Created by Shahriar Rahman Shaon on 28/8/25.
//

import Foundation

/// Base protocol for all repository implementations
/// This serves as a marker protocol to ensure consistency across repositories
protocol RepositoryProtocol {
    /// Identifier for the repository type
    var repositoryId: String { get }
}

/// Extension providing default implementation
extension RepositoryProtocol {
    var repositoryId: String {
        return String(describing: type(of: self))
    }
}
