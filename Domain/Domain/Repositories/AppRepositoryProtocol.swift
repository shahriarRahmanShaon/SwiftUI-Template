//
//  AppRepositoryProtocol.swift
//  Domain
//
//  Created by Shahriar Rahman Shaon on 28/8/25.
//

import Foundation
import Combine

/// Protocol defining app-level repository interface
public protocol AppRepositoryProtocol {
    /// Get current application locale/language
    /// - Returns: Publisher emitting AppLanguage or DataError
    func getApplicationLocale() -> AnyPublisher<AppLanguage, DataError>
    
    /// Get current application theme mode
    /// - Returns: Publisher emitting AppThemeMode or DataError
    func getApplicationThemeMode() -> AnyPublisher<AppThemeMode, DataError>
    
    /// Save application locale/language preference
    /// - Parameter language: Language to save
    /// - Returns: Publisher emitting success or DataError
    func saveApplicationLocale(_ language: AppLanguage) -> AnyPublisher<Void, DataError>
    
    /// Save application theme mode preference
    /// - Parameter mode: Theme mode to save
    /// - Returns: Publisher emitting success or DataError
    func saveApplicationThemeMode(_ mode: AppThemeMode) -> AnyPublisher<Void, DataError>
    
    /// Get application information
    /// - Returns: Publisher emitting AppInfo or DataError
    func getAppInfo() -> AnyPublisher<AppInfo, DataError>
    
    /// Check if app is running for the first time
    /// - Returns: Publisher emitting first launch status or DataError
    func isFirstLaunch() -> AnyPublisher<Bool, DataError>
    
    /// Mark app as launched (no longer first time)
    /// - Returns: Publisher emitting success or DataError
    func markAsLaunched() -> AnyPublisher<Void, DataError>
    
    /// Get app launch count
    /// - Returns: Publisher emitting launch count or DataError
    func getLaunchCount() -> AnyPublisher<Int, DataError>
    
    /// Increment app launch count
    /// - Returns: Publisher emitting new launch count or DataError
    func incrementLaunchCount() -> AnyPublisher<Int, DataError>
    
    /// Get app version when first installed
    /// - Returns: Publisher emitting version string or DataError
    func getFirstInstalledVersion() -> AnyPublisher<String?, DataError>
    
    /// Check if app was updated since last launch
    /// - Returns: Publisher emitting update status or DataError
    func wasAppUpdated() -> AnyPublisher<Bool, DataError>
    
    /// Get previous app version (if updated)
    /// - Returns: Publisher emitting previous version or DataError
    func getPreviousAppVersion() -> AnyPublisher<String?, DataError>
    
    /// Update stored app version to current
    /// - Returns: Publisher emitting success or DataError
    func updateStoredAppVersion() -> AnyPublisher<Void, DataError>
    
    /// Clear all app preferences
    /// - Returns: Publisher emitting success or DataError
    func clearAllPreferences() -> AnyPublisher<Bool, DataError>
    
    /// Get app settings as dictionary
    /// - Returns: Publisher emitting settings dictionary or DataError
    func getAllSettings() -> AnyPublisher<[String: Any], DataError>
    
    /// Export app data for backup
    /// - Returns: Publisher emitting backup data or DataError
    func exportAppData() -> AnyPublisher<Data, DataError>
    
    /// Import app data from backup
    /// - Parameter data: Backup data to import
    /// - Returns: Publisher emitting success status or DataError
    func importAppData(_ data: Data) -> AnyPublisher<Bool, DataError>
}
