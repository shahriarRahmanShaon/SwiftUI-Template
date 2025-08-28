//
//  Logger.swift
//  Data
//
//  Created by Shahriar Rahman Shaon on 28/8/25.
//

import Foundation
import os.log

/// Centralized logging utility for the application
public class Logger {
    
    // MARK: - Private Properties
    private static let subsystem = Bundle.main.bundleIdentifier ?? "com.app.swiftui-template"
    private static let category = "DataLayer"
    private static let osLog = OSLog(subsystem: subsystem, category: category)
    
    // MARK: - Log Levels
    public enum LogLevel: String, CaseIterable {
        case debug = "🔍 DEBUG"
        case info = "ℹ️ INFO"
        case warning = "⚠️ WARNING"
        case error = "❌ ERROR"
        
        var osLogType: OSLogType {
            switch self {
            case .debug:
                return .debug
            case .info:
                return .info
            case .warning:
                return .default
            case .error:
                return .error
            }
        }
    }
    
    // MARK: - Configuration
    private static var isLoggingEnabled: Bool {
        #if DEBUG
        return true
        #else
        return false
        #endif
    }
    
    // MARK: - Public Methods
    
    /// Log debug message
    /// - Parameter message: The message to log
    public static func debug(_ message: String) {
        log(message, level: .debug)
    }
    
    /// Log info message
    /// - Parameter message: The message to log
    public static func info(_ message: String) {
        log(message, level: .info)
    }
    
    /// Log warning message
    /// - Parameter message: The message to log
    public static func warning(_ message: String) {
        log(message, level: .warning)
    }
    
    /// Log error message
    /// - Parameter message: The message to log
    public static func error(_ message: String) {
        log(message, level: .error)
    }
    
    /// Log network request
    /// - Parameters:
    ///   - method: HTTP method
    ///   - url: Request URL
    ///   - headers: Request headers
    ///   - body: Request body
    public static func logRequest(method: String, url: String, headers: [String: String]? = nil, body: Data? = nil) {
        guard isLoggingEnabled else { return }
        
        var logMessage = """
        
        🌐 NETWORK REQUEST
        ==================
        Method: \(method)
        URL: \(url)
        """
        
        if let headers = headers, !headers.isEmpty {
            logMessage += "\nHeaders: \(prettyPrintJSON(headers))"
        }
        
        if let body = body, let bodyString = prettyPrintData(body) {
            logMessage += "\nBody: \(bodyString)"
        }
        
        logMessage += "\n=================="
        
        log(logMessage, level: .debug)
    }
    
    /// Log network response
    /// - Parameters:
    ///   - statusCode: HTTP status code
    ///   - url: Request URL
    ///   - headers: Response headers
    ///   - data: Response data
    public static func logResponse(statusCode: Int, url: String, headers: [AnyHashable: Any]? = nil, data: Data? = nil) {
        guard isLoggingEnabled else { return }
        
        let statusEmoji = statusCode < 400 ? "✅" : "❌"
        
        var logMessage = """
        
        \(statusEmoji) NETWORK RESPONSE
        ===================
        Status: \(statusCode)
        URL: \(url)
        """
        
        if let headers = headers, !headers.isEmpty {
            let headersDict = headers.compactMapValues { "\($0)" }
            logMessage += "\nHeaders: \(prettyPrintJSON(headersDict))"
        }
        
        if let data = data, let responseString = prettyPrintData(data) {
            logMessage += "\nResponse: \(responseString)"
        }
        
        logMessage += "\n==================="
        
        let level: LogLevel = statusCode < 400 ? .info : .error
        log(logMessage, level: level)
    }
    
    // MARK: - Private Methods
    
    /// Core logging method
    /// - Parameters:
    ///   - message: The message to log
    ///   - level: Log level
    ///   - file: Source file name
    ///   - function: Source function name
    ///   - line: Source line number
    private static func log(
        _ message: String,
        level: LogLevel,
        file: String = #file,
        function: String = #function,
        line: Int = #line
    ) {
        guard isLoggingEnabled else { return }
        
        let fileName = URL(fileURLWithPath: file).lastPathComponent
        let timestamp = DateFormatter.logTimestamp.string(from: Date())
        
        let logMessage = """
        \(level.rawValue) [\(timestamp)] \(fileName):\(line) \(function)
        \(message)
        """
        
        // Print to console
        print(logMessage)
        
        // Log to system log
        os_log("%@", log: osLog, type: level.osLogType, logMessage)
    }
    
    /// Pretty print JSON object
    /// - Parameter object: Object to print
    /// - Returns: Formatted JSON string
    private static func prettyPrintJSON<T>(_ object: T) -> String {
        do {
            let data = try JSONSerialization.data(withJSONObject: object, options: [.prettyPrinted, .sortedKeys])
            return String(data: data, encoding: .utf8) ?? "\(object)"
        } catch {
            return "\(object)"
        }
    }
    
    /// Pretty print data as JSON if possible
    /// - Parameter data: Data to print
    /// - Returns: Formatted string
    private static func prettyPrintData(_ data: Data) -> String? {
        // Try to parse as JSON first
        if let jsonObject = try? JSONSerialization.jsonObject(with: data, options: []) {
            do {
                let prettyData = try JSONSerialization.data(withJSONObject: jsonObject, options: [.prettyPrinted, .sortedKeys])
                return String(data: prettyData, encoding: .utf8)
            } catch {
                // Fallback to regular string
                return String(data: data, encoding: .utf8)
            }
        }
        
        // If not JSON, return as string
        return String(data: data, encoding: .utf8)
    }
}

// MARK: - DateFormatter Extension
private extension DateFormatter {
    static let logTimestamp: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm:ss.SSS"
        return formatter
    }()
}
