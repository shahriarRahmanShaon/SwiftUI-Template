//
//  BaseArgument.swift
//  SwiftUI-Template
//
//  Created by Shahriar Rahman Shaon on 28/8/25.
//

import Foundation

/// Base protocol for all navigation arguments
public protocol BaseArgument: Codable, Hashable {
    // Just a marker protocol - features will define their own arguments
}

/// Empty argument for routes that don't need parameters
public struct EmptyArgument: BaseArgument {
    public init() {}
}