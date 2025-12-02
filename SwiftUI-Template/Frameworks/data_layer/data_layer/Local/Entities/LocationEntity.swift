//
//  LocationEntity.swift
//  Data
//
//  Created by Shahriar Rahman Shaon on 28/8/25.
//

import Foundation
import Combine
import CoreLocation

/// Storage entity for location data
public struct LocationEntity: Codable, Equatable, StorageEntity {
    
    // MARK: - Properties
    public let id: String
    public let latitude: Double
    public let longitude: Double
    public let altitude: Double?
    public let accuracy: Double?
    public let timestamp: Date
    public let address: String?
    public let city: String?
    public let country: String?
    public let countryCode: String?
    
    // MARK: - Initialization
    public init(
        latitude: Double,
        longitude: Double,
        altitude: Double? = nil,
        accuracy: Double? = nil,
        timestamp: Date = Date(),
        address: String? = nil,
        city: String? = nil,
        country: String? = nil,
        countryCode: String? = nil
    ) {
        self.id = UUID().uuidString
        self.latitude = latitude
        self.longitude = longitude
        self.altitude = altitude
        self.accuracy = accuracy
        self.timestamp = timestamp
        self.address = address
        self.city = city
        self.country = country
        self.countryCode = countryCode
    }
    
    /// Initialize from domain Location
    public init(from location: Location, address: String? = nil, city: String? = nil, country: String? = nil, countryCode: String? = nil) {
        self.id = UUID().uuidString
        self.latitude = location.latitude
        self.longitude = location.longitude
        self.altitude = location.altitude
        self.accuracy = location.accuracy
        self.timestamp = location.timestamp
        self.address = address
        self.city = city
        self.country = country
        self.countryCode = countryCode
    }
    
    /// Initialize from CLLocation
    public init(from clLocation: CLLocation, address: String? = nil, city: String? = nil, country: String? = nil, countryCode: String? = nil) {
        self.id = UUID().uuidString
        self.latitude = clLocation.coordinate.latitude
        self.longitude = clLocation.coordinate.longitude
        self.altitude = clLocation.altitude
        self.accuracy = clLocation.horizontalAccuracy > 0 ? clLocation.horizontalAccuracy : nil
        self.timestamp = clLocation.timestamp
        self.address = address
        self.city = city
        self.country = country
        self.countryCode = countryCode
    }
    
    // MARK: - StorageEntity Implementation
    public var storageKey: String {
        return "location_\(id)"
    }
    
    // MARK: - Computed Properties
    
    /// Check if location coordinates are valid
    public var isValid: Bool {
        return CLLocationCoordinate2DIsValid(coordinate)
    }
    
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
    
    /// Full address string
    public var fullAddress: String? {
        let components = [address, city, country].compactMap { $0 }
        return components.isEmpty ? nil : components.joined(separator: ", ")
    }
    
    // MARK: - Methods
    
    /// Convert to domain Location
    public func toDomainModel() -> Location {
        return Location(
            latitude: latitude,
            longitude: longitude,
            altitude: altitude,
            accuracy: accuracy,
            timestamp: timestamp
        )
    }
    
    /// Calculate distance to another location
    /// - Parameter other: The other location
    /// - Returns: Distance in meters
    public func distance(to other: LocationEntity) -> Double {
        return clLocation.distance(from: other.clLocation)
    }
    
    /// Check if location is within a certain distance of another location
    /// - Parameters:
    ///   - other: The other location
    ///   - threshold: Maximum distance in meters
    /// - Returns: True if within threshold
    public func isWithin(_ threshold: Double, of other: LocationEntity) -> Bool {
        return distance(to: other) <= threshold
    }
    
    /// Create location with updated address information
    /// - Parameters:
    ///   - address: Street address
    ///   - city: City name
    ///   - country: Country name
    ///   - countryCode: Country code
    /// - Returns: Updated LocationEntity
    public func updatingAddress(
        address: String? = nil,
        city: String? = nil,
        country: String? = nil,
        countryCode: String? = nil
    ) -> LocationEntity {
        return LocationEntity(
            latitude: self.latitude,
            longitude: self.longitude,
            altitude: self.altitude,
            accuracy: self.accuracy,
            timestamp: self.timestamp,
            address: address ?? self.address,
            city: city ?? self.city,
            country: country ?? self.country,
            countryCode: countryCode ?? self.countryCode
        )
    }
}

// MARK: - Static Methods
public extension LocationEntity {
    
    /// Get last known location
    /// - Returns: Publisher emitting LocationEntity or DataError
    static func getLastKnownLocation() -> AnyPublisher<LocationEntity?, DataError> {
        let localStorage: LocalStorageProtocol = DIContainer.shared.resolve()
        return localStorage.retrieve(LocationEntity.self, forKey: "last_known_location")
    }
    
    /// Save as last known location
    /// - Parameter location: Location to save
    /// - Returns: Publisher emitting success or DataError
    static func saveAsLastKnownLocation(_ location: LocationEntity) -> AnyPublisher<Void, DataError> {
        let localStorage: LocalStorageProtocol = DIContainer.shared.resolve()
        return localStorage.save(location, forKey: "last_known_location")
    }
    
    /// Get location history
    /// - Parameter limit: Maximum number of locations to return
    /// - Returns: Publisher emitting array of LocationEntity or DataError
    static func getLocationHistory(limit: Int = 50) -> AnyPublisher<[LocationEntity], DataError> {
        let localStorage: LocalStorageProtocol = DIContainer.shared.resolve()
        return localStorage.retrieve([LocationEntity].self, forKey: "location_history")
            .map { history in
                guard let history = history else { return [] }
                return Array(history.prefix(limit))
            }
            .eraseToAnyPublisher()
    }
    
    /// Add location to history
    /// - Parameter location: Location to add
    /// - Returns: Publisher emitting success or DataError
    static func addToLocationHistory(_ location: LocationEntity) -> AnyPublisher<Void, DataError> {
        let localStorage: LocalStorageProtocol = DIContainer.shared.resolve()
        
        return getLocationHistory(limit: 100)
            .flatMap { history in
                var updatedHistory = history
                updatedHistory.insert(location, at: 0)
                
                // Keep only the most recent 100 locations
                if updatedHistory.count > 100 {
                    updatedHistory = Array(updatedHistory.prefix(100))
                }
                
                return localStorage.save(updatedHistory, forKey: "location_history")
            }
            .eraseToAnyPublisher()
    }
    
    /// Clear location history
    /// - Returns: Publisher emitting success status or DataError
    static func clearLocationHistory() -> AnyPublisher<Bool, DataError> {
        let localStorage: LocalStorageProtocol = DIContainer.shared.resolve()
        return localStorage.delete(forKey: "location_history")
    }
    
    /// Clear all location data
    /// - Returns: Publisher emitting success status or DataError
    static func clearAllLocationData() -> AnyPublisher<Bool, DataError> {
        let localStorage: LocalStorageProtocol = DIContainer.shared.resolve()
        
        return Publishers.Zip(
            localStorage.delete(forKey: "last_known_location"),
            localStorage.delete(forKey: "location_history")
        )
        .map { _, _ in true }
        .eraseToAnyPublisher()
    }
}

// MARK: - Comparable
extension LocationEntity: Comparable {
    public static func < (lhs: LocationEntity, rhs: LocationEntity) -> Bool {
        return lhs.timestamp > rhs.timestamp // More recent first
    }
}

// MARK: - CustomStringConvertible
extension LocationEntity: CustomStringConvertible {
    public var description: String {
        let accuracyString = formattedAccuracy.map { " (\($0))" } ?? ""
        let addressString = fullAddress.map { " - \($0)" } ?? ""
        return "LocationEntity(\(formattedCoordinates)\(accuracyString)\(addressString))"
    }
}
