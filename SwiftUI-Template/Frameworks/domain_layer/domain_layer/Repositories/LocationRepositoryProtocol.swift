//
//  LocationRepositoryProtocol.swift
//  Domain
//
//  Created by Shahriar Rahman Shaon on 28/8/25.
//

import Foundation
import Combine

/// Protocol defining location repository interface
public protocol LocationRepositoryProtocol {
    /// Get current device location
    /// - Returns: Publisher emitting Location or DataError
    func getCurrentLocation() -> AnyPublisher<Location, DataError>
    
    /// Get last known location from storage
    /// - Returns: Publisher emitting optional Location or DataError
    func getLastKnownLocation() -> AnyPublisher<Location?, DataError>
    
    /// Get current country based on location
    /// - Returns: Publisher emitting Country or DataError
    func getCurrentCountry() -> AnyPublisher<Country, DataError>
    
    /// Get continuous location updates
    /// - Returns: Publisher emitting Location stream or DataError
    func getLocationUpdates() -> AnyPublisher<Location, DataError>
    
    /// Request location permission
    /// - Returns: Publisher emitting permission status or DataError
    func requestLocationPermission() -> AnyPublisher<Bool, DataError>
    
    /// Check current location permission status
    /// - Returns: Publisher emitting permission status or DataError
    func checkLocationPermission() -> AnyPublisher<Bool, DataError>
    
    /// Save location to storage
    /// - Parameter location: Location to save
    /// - Returns: Publisher emitting success status or DataError
    func saveLocation(_ location: Location) -> AnyPublisher<Bool, DataError>
    
    /// Clear saved locations
    /// - Returns: Publisher emitting success status or DataError
    func clearSavedLocations() -> AnyPublisher<Bool, DataError>
    
    /// Get location history
    /// - Parameter limit: Maximum number of locations to return
    /// - Returns: Publisher emitting array of Location or DataError
    func getLocationHistory(limit: Int) -> AnyPublisher<[Location], DataError>
    
    /// Calculate distance between two locations
    /// - Parameters:
    ///   - from: Starting location
    ///   - to: Destination location
    /// - Returns: Distance in meters
    func calculateDistance(from: Location, to: Location) -> Double
}
