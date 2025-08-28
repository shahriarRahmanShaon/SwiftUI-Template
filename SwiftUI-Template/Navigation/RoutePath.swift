//
//  RoutePath.swift
//  SwiftUI-Template
//
//  Created by Shahriar Rahman Shaon on 28/8/25.
//

import Foundation

/// Simple enumeration of all possible routes in the application
public enum RoutePath: String, CaseIterable, Hashable {
    // Authentication
    case splash = "splash"
    case login = "login"
    
    // Main App
    case home = "home"
    case profile = "profile"
    case settings = "settings"
    
    // Movies
    case movieList = "movieList"
    case movieDetails = "movieDetails"
    
    // Special
    case unknown = "unknown"
    
    /// Convert string to RoutePath
    public static func fromString(_ path: String?) -> RoutePath {
        guard let path = path else { return .unknown }
        return RoutePath(rawValue: path) ?? .unknown
    }
    
    /// Get string representation
    public var pathString: String {
        return rawValue
    }
    
    /// Get display name
    public var displayName: String {
        switch self {
        case .splash: return "Splash"
        case .login: return "Login"
        case .home: return "Home"
        case .profile: return "Profile"
        case .settings: return "Settings"
        case .movieList: return "Movies"
        case .movieDetails: return "Movie Details"
        case .unknown: return "Unknown"
        }
    }
}