//
//  Location.swift
//  Domain
//
//  Created by Shahriar Rahman Shaon on 28/8/25.
//

import Foundation
import CoreLocation

/// Represents a geographical location
public struct Location: Codable, Equatable {
    
    // MARK: - Properties
    public let latitude: Double
    public let longitude: Double
    public let altitude: Double?
    public let accuracy: Double?
    public let timestamp: Date
    
    // MARK: - Initialization
    public init(
        latitude: Double,
        longitude: Double,
        altitude: Double? = nil,
        accuracy: Double? = nil,
        timestamp: Date = Date()
    ) {
        self.latitude = latitude
        self.longitude = longitude
        self.altitude = altitude
        self.accuracy = accuracy
        self.timestamp = timestamp
    }
    
    /// Initialize from CLLocation
    public init(from clLocation: CLLocation) {
        self.latitude = clLocation.coordinate.latitude
        self.longitude = clLocation.coordinate.longitude
        self.altitude = clLocation.altitude
        self.accuracy = clLocation.horizontalAccuracy
        self.timestamp = clLocation.timestamp
    }
    
    // MARK: - Computed Properties
    
    /// Convert to CLLocationCoordinate2D
    public var coordinate: CLLocationCoordinate2D {
        return CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }
    
    /// Convert to CLLocation
    public var clLocation: CLLocation {
        return CLLocation(
            coordinate: coordinate,
            altitude: altitude ?? 0,
            horizontalAccuracy: accuracy ?? 0,
            verticalAccuracy: 0,
            timestamp: timestamp
        )
    }
    
    /// Check if location is valid
    public var isValid: Bool {
        return CLLocationCoordinate2DIsValid(coordinate)
    }
    
    /// Check if location is accurate (accuracy < 100m)
    public var isAccurate: Bool {
        guard let accuracy = accuracy else { return false }
        return accuracy > 0 && accuracy < 100
    }
    
    /// Formatted coordinate string
    public var formattedCoordinates: String {
        return String(format: "%.6f, %.6f", latitude, longitude)
    }
    
    /// Formatted accuracy string
    public var formattedAccuracy: String? {
        guard let accuracy = accuracy, accuracy > 0 else { return nil }
        return String(format: "±%.0fm", accuracy)
    }
    
    /// Age of the location reading
    public var age: TimeInterval {
        return Date().timeIntervalSince(timestamp)
    }
    
    /// Check if location is recent (less than 5 minutes old)
    public var isRecent: Bool {
        return age < 300 // 5 minutes
    }
    
    // MARK: - Methods
    
    /// Calculate distance to another location
    /// - Parameter other: The other location
    /// - Returns: Distance in meters
    public func distance(to other: Location) -> Double {
        return clLocation.distance(from: other.clLocation)
    }
    
    /// Calculate distance to a coordinate
    /// - Parameter coordinate: The target coordinate
    /// - Returns: Distance in meters
    public func distance(to coordinate: CLLocationCoordinate2D) -> Double {
        let targetLocation = CLLocation(latitude: coordinate.latitude, longitude: coordinate.longitude)
        return clLocation.distance(from: targetLocation)
    }
    
    /// Check if location is within a certain distance of another location
    /// - Parameters:
    ///   - other: The other location
    ///   - threshold: Maximum distance in meters
    /// - Returns: True if within threshold
    public func isWithin(_ threshold: Double, of other: Location) -> Bool {
        return distance(to: other) <= threshold
    }
    
    /// Get a location with updated timestamp
    /// - Parameter timestamp: New timestamp
    /// - Returns: New Location instance
    public func updatingTimestamp(_ timestamp: Date = Date()) -> Location {
        return Location(
            latitude: latitude,
            longitude: longitude,
            altitude: altitude,
            accuracy: accuracy,
            timestamp: timestamp
        )
    }
}

// MARK: - CustomStringConvertible
extension Location: CustomStringConvertible {
    public var description: String {
        let accuracyString = formattedAccuracy.map { " (\($0))" } ?? ""
        return "Location(\(formattedCoordinates)\(accuracyString))"
    }
}

// MARK: - Hashable
extension Location: Hashable {
    public func hash(into hasher: inout Hasher) {
        hasher.combine(latitude)
        hasher.combine(longitude)
        hasher.combine(timestamp)
    }
}
