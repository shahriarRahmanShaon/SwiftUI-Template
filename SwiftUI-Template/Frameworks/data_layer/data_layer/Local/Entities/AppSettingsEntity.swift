//
//  AppSettingsEntity.swift
//  Data
//
//  Created by Shahriar Rahman Shaon on 28/8/25.
//

import Foundation
import Combine

/// Storage entity for application settings
public struct AppSettingsEntity: Codable, Equatable, StorageEntity {
    
    // MARK: - Properties
    public let language: AppLanguage
    public let themeMode: AppThemeMode
    public let isFirstLaunch: Bool
    public let launchCount: Int
    public let firstInstalledVersion: String?
    public let lastKnownVersion: String
    public let lastUpdatedAt: Date
    
    // MARK: - Initialization
    public init(
        language: AppLanguage = .english,
        themeMode: AppThemeMode = .system,
        isFirstLaunch: Bool = true,
        launchCount: Int = 0,
        firstInstalledVersion: String? = nil,
        lastKnownVersion: String,
        lastUpdatedAt: Date = Date()
    ) {
        self.language = language
        self.themeMode = themeMode
        self.isFirstLaunch = isFirstLaunch
        self.launchCount = launchCount
        self.firstInstalledVersion = firstInstalledVersion
        self.lastKnownVersion = lastKnownVersion
        self.lastUpdatedAt = lastUpdatedAt
    }
    
    // MARK: - StorageEntity Implementation
    public var storageKey: String {
        return "app_settings"
    }
    
    // MARK: - Methods
    
    /// Create settings with updated language
    /// - Parameter language: New language
    /// - Returns: Updated AppSettingsEntity
    public func updatingLanguage(_ language: AppLanguage) -> AppSettingsEntity {
        return AppSettingsEntity(
            language: language,
            themeMode: self.themeMode,
            isFirstLaunch: self.isFirstLaunch,
            launchCount: self.launchCount,
            firstInstalledVersion: self.firstInstalledVersion,
            lastKnownVersion: self.lastKnownVersion,
            lastUpdatedAt: Date()
        )
    }
    
    /// Create settings with updated theme mode
    /// - Parameter themeMode: New theme mode
    /// - Returns: Updated AppSettingsEntity
    public func updatingThemeMode(_ themeMode: AppThemeMode) -> AppSettingsEntity {
        return AppSettingsEntity(
            language: self.language,
            themeMode: themeMode,
            isFirstLaunch: self.isFirstLaunch,
            launchCount: self.launchCount,
            firstInstalledVersion: self.firstInstalledVersion,
            lastKnownVersion: self.lastKnownVersion,
            lastUpdatedAt: Date()
        )
    }
    
    /// Mark app as launched (no longer first launch)
    /// - Returns: Updated AppSettingsEntity
    public func markingAsLaunched() -> AppSettingsEntity {
        return AppSettingsEntity(
            language: self.language,
            themeMode: self.themeMode,
            isFirstLaunch: false,
            launchCount: self.launchCount + 1,
            firstInstalledVersion: self.firstInstalledVersion,
            lastKnownVersion: self.lastKnownVersion,
            lastUpdatedAt: Date()
        )
    }
    
    /// Update version information
    /// - Parameter version: New version
    /// - Returns: Updated AppSettingsEntity
    public func updatingVersion(_ version: String) -> AppSettingsEntity {
        return AppSettingsEntity(
            language: self.language,
            themeMode: self.themeMode,
            isFirstLaunch: self.isFirstLaunch,
            launchCount: self.launchCount,
            firstInstalledVersion: self.firstInstalledVersion ?? version,
            lastKnownVersion: version,
            lastUpdatedAt: Date()
        )
    }
    
    /// Increment launch count
    /// - Returns: Updated AppSettingsEntity
    public func incrementingLaunchCount() -> AppSettingsEntity {
        return AppSettingsEntity(
            language: self.language,
            themeMode: self.themeMode,
            isFirstLaunch: false,
            launchCount: self.launchCount + 1,
            firstInstalledVersion: self.firstInstalledVersion,
            lastKnownVersion: self.lastKnownVersion,
            lastUpdatedAt: Date()
        )
    }
}

// MARK: - Static Methods
public extension AppSettingsEntity {
    
    /// Get current app settings
    /// - Returns: Publisher emitting AppSettingsEntity or DataError
    static func getCurrentSettings() -> AnyPublisher<AppSettingsEntity?, DataError> {
        return retrieveFromStorage()
    }
    
    /// Get settings or create default if not exists
    /// - Returns: Publisher emitting AppSettingsEntity or DataError
    static func getOrCreateDefaultSettings() -> AnyPublisher<AppSettingsEntity, DataError> {
        return getCurrentSettings()
            .map { settings in
                if let settings = settings {
                    return settings
                } else {
                    // Create default settings with current app version
                    let currentVersion = AppInfo.current().version
                    return AppSettingsEntity(
                        language: .english,
                        themeMode: .system,
                        isFirstLaunch: true,
                        launchCount: 0,
                        firstInstalledVersion: currentVersion,
                        lastKnownVersion: currentVersion
                    )
                }
            }
            .eraseToAnyPublisher()
    }
    
    /// Save current app settings
    /// - Parameter settings: Settings to save
    /// - Returns: Publisher emitting success or DataError
    static func saveCurrentSettings(_ settings: AppSettingsEntity) -> AnyPublisher<Void, DataError> {
        return settings.saveToStorage()
    }
    
    /// Clear all app settings
    /// - Returns: Publisher emitting success status or DataError
    static func clearAllSettings() -> AnyPublisher<Bool, DataError> {
        let localStorage: LocalStorageProtocol = DIContainer.shared.resolve()
        return localStorage.delete(forKey: "app_settings")
    }
    
    /// Check if app was updated
    /// - Returns: Publisher emitting update status and previous version
    static func checkForAppUpdate() -> AnyPublisher<(wasUpdated: Bool, previousVersion: String?), DataError> {
        let currentVersion = AppInfo.current().version
        
        return getCurrentSettings()
            .map { settings in
                guard let settings = settings else {
                    return (wasUpdated: false, previousVersion: nil)
                }
                
                let wasUpdated = settings.lastKnownVersion != currentVersion
                let previousVersion = wasUpdated ? settings.lastKnownVersion : nil
                
                return (wasUpdated: wasUpdated, previousVersion: previousVersion)
            }
            .eraseToAnyPublisher()
    }
}

// MARK: - CustomStringConvertible
extension AppSettingsEntity: CustomStringConvertible {
    public var description: String {
        return "AppSettingsEntity(language: \(language.rawValue), theme: \(themeMode.rawValue), launches: \(launchCount))"
    }
}
