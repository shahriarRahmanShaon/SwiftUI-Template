//
//  Mappable.swift
//  Data
//
//  Created by Shahriar Rahman Shaon on 28/8/25.
//

import Foundation

/// Protocol for objects that can be converted to/from JSON
protocol Mappable {
    /// Convert object to JSON dictionary
    func toJSON() -> [String: Any]
    
    /// Create object from JSON dictionary
    static func fromJSON(_ json: [String: Any]) -> Self?
}

/// Extension to provide default implementations for Codable objects
extension Mappable where Self: Codable {
    func toJSON() -> [String: Any] {
        do {
            let data = try JSONEncoder().encode(self)
            let json = try JSONSerialization.jsonObject(with: data, options: [])
            return json as? [String: Any] ?? [:]
        } catch {
            Logger.error("Failed to convert \(String(describing: Self.self)) to JSON: \(error.localizedDescription)")
            return [:]
        }
    }
    
    static func fromJSON(_ json: [String: Any]) -> Self? {
        do {
            let data = try JSONSerialization.data(withJSONObject: json, options: [])
            return try JSONDecoder().decode(Self.self, from: data)
        } catch {
            Logger.error("Failed to create \(String(describing: Self.self)) from JSON: \(error.localizedDescription)")
            return nil
        }
    }
}
