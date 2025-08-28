//
//  AppInfo.swift
//  Domain
//
//  Created by Shahriar Rahman Shaon on 28/8/25.
//

import Foundation

/// Represents application information
public struct AppInfo: Codable, Equatable {
    
    // MARK: - Properties
    public let platform: AppPlatform
    public let name: String
    public let version: String
    public let buildNumber: String
    public let bundleId: String
    public let minimumOSVersion: String?
    public let sdkVersion: String?
    public let buildDate: Date?
    public let isDebugBuild: Bool
    
    // MARK: - Initialization
    public init(
        platform: AppPlatform,
        name: String,
        version: String,
        buildNumber: String,
        bundleId: String,
        minimumOSVersion: String? = nil,
        sdkVersion: String? = nil,
        buildDate: Date? = nil,
        isDebugBuild: Bool = false
    ) {
        self.platform = platform
        self.name = name
        self.version = version
        self.buildNumber = buildNumber
        self.bundleId = bundleId
        self.minimumOSVersion = minimumOSVersion
        self.sdkVersion = sdkVersion
        self.buildDate = buildDate
        self.isDebugBuild = isDebugBuild
    }
    
    // MARK: - Computed Properties
    
    /// Full version string (version + build)
    public var fullVersion: String {
        return "\(version) (\(buildNumber))"
    }
    
    /// Short version string for display
    public var displayVersion: String {
        return "v\(version)"
    }
    
    /// Full app name with version
    public var fullAppName: String {
        return "\(name) \(fullVersion)"
    }
    
    /// Build configuration string
    public var buildConfiguration: String {
        return isDebugBuild ? "Debug" : "Release"
    }
    
    /// Formatted build date
    public var formattedBuildDate: String? {
        guard let buildDate = buildDate else { return nil }
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter.string(from: buildDate)
    }
    
    /// App info summary for display
    public var summary: String {
        var components = [
            name,
            fullVersion,
            platform.displayName
        ]
        
        if let minimumOS = minimumOSVersion {
            components.append("Min OS: \(minimumOS)")
        }
        
        if isDebugBuild {
            components.append("DEBUG")
        }
        
        return components.joined(separator: " • ")
    }
    
    // MARK: - Static Factory Methods
    
    /// Create AppInfo from current bundle
    /// - Returns: AppInfo instance with current app information
    public static func current() -> AppInfo {
        let bundle = Bundle.main
        let infoDictionary = bundle.infoDictionary ?? [:]
        
        let name = infoDictionary["CFBundleDisplayName"] as? String ??
                   infoDictionary["CFBundleName"] as? String ??
                   "Unknown App"
        
        let version = infoDictionary["CFBundleShortVersionString"] as? String ?? "1.0.0"
        let buildNumber = infoDictionary["CFBundleVersion"] as? String ?? "1"
        let bundleId = bundle.bundleIdentifier ?? "com.unknown.app"
        
        let minimumOSVersion: String?
        #if os(iOS)
        minimumOSVersion = infoDictionary["MinimumOSVersion"] as? String
        #elseif os(macOS)
        minimumOSVersion = infoDictionary["LSMinimumSystemVersion"] as? String
        #else
        minimumOSVersion = nil
        #endif
        
        let sdkVersion = infoDictionary["DTSDKName"] as? String
        
        // Try to get build date from bundle
        var buildDate: Date?
        if let path = bundle.path(forResource: "Info", ofType: "plist"),
           let attributes = try? FileManager.default.attributesOfItem(atPath: path),
           let creationDate = attributes[.creationDate] as? Date {
            buildDate = creationDate
        }
        
        // Determine if debug build
        #if DEBUG
        let isDebugBuild = true
        #else
        let isDebugBuild = false
        #endif
        
        return AppInfo(
            platform: AppPlatform.current,
            name: name,
            version: version,
            buildNumber: buildNumber,
            bundleId: bundleId,
            minimumOSVersion: minimumOSVersion,
            sdkVersion: sdkVersion,
            buildDate: buildDate,
            isDebugBuild: isDebugBuild
        )
    }
}

// MARK: - CustomStringConvertible
extension AppInfo: CustomStringConvertible {
    public var description: String {
        return summary
    }
}
