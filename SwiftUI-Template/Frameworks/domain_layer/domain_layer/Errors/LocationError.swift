//
//  LocationError.swift
//  Data
//
//  Created by Shahriar Rahman Shaon on 28/8/25.
//

import Foundation

/// Location-specific errors
public enum LocationError: String, Error, CaseIterable {
    case permissionDenied = "permission_denied"
    case serviceDisabled = "service_disabled"
    case notFound = "not_found"
    case permissionDeniedForever = "permission_denied_forever"
    
    /// User-friendly error message
    public var localizedDescription: String {
        switch self {
        case .permissionDenied:
            return "Location access is required. Please enable location permissions in Settings."
        case .serviceDisabled:
            return "Location services are disabled. Please enable them in Settings."
        case .notFound:
            return "Unable to determine your current location. Please try again."
        case .permissionDeniedForever:
            return "Location access has been permanently denied. Please enable it in Settings > Privacy & Security > Location Services."
        }
    }
    
    /// Check if error can be resolved by user action
    public var isUserActionable: Bool {
        switch self {
        case .permissionDenied, .serviceDisabled, .permissionDeniedForever:
            return true
        case .notFound:
            return false
        }
    }
    
    /// Check if error requires opening Settings
    public var requiresSettingsAccess: Bool {
        switch self {
        case .serviceDisabled, .permissionDeniedForever:
            return true
        case .permissionDenied, .notFound:
            return false
        }
    }
}
