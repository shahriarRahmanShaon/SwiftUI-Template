//
//  Country.swift
//  Domain
//
//  Created by Shahriar Rahman Shaon on 28/8/25.
//

import Foundation

/// Represents a country
public struct Country: Codable, Equatable, Identifiable {
    
    // MARK: - Properties
    public let id: String
    public let name: String
    public let code: String // ISO 3166-1 alpha-2 country code
    public let fullCode: String? // ISO 3166-1 alpha-3 country code
    public let numericCode: String? // ISO 3166-1 numeric country code
    public let dialCode: String? // Phone dial code
    public let currency: String? // Currency code
    public let flag: String? // Flag emoji or URL
    
    // MARK: - Initialization
    public init(
        name: String,
        code: String,
        fullCode: String? = nil,
        numericCode: String? = nil,
        dialCode: String? = nil,
        currency: String? = nil,
        flag: String? = nil
    ) {
        self.id = code
        self.name = name
        self.code = code.uppercased()
        self.fullCode = fullCode?.uppercased()
        self.numericCode = numericCode
        self.dialCode = dialCode
        self.currency = currency?.uppercased()
        self.flag = flag
    }
    
    // MARK: - Computed Properties
    
    /// Check if country code is valid (2 characters)
    public var isValidCode: Bool {
        return code.count == 2 && code.allSatisfy { $0.isLetter }
    }
    
    /// Formatted display name with flag
    public var displayNameWithFlag: String {
        if let flag = flag, !flag.isEmpty {
            return "\(flag) \(name)"
        }
        return name
    }
    
    /// Formatted dial code
    public var formattedDialCode: String? {
        guard let dialCode = dialCode else { return nil }
        return dialCode.hasPrefix("+") ? dialCode : "+\(dialCode)"
    }
    
    /// Full display string with all available info
    public var fullDisplayString: String {
        var components: [String] = [name, code]
        
        if let dialCode = formattedDialCode {
            components.append(dialCode)
        }
        
        if let currency = currency {
            components.append(currency)
        }
        
        return components.joined(separator: " • ")
    }
}

// MARK: - Comparable
extension Country: Comparable {
    public static func < (lhs: Country, rhs: Country) -> Bool {
        return lhs.name < rhs.name
    }
}

// MARK: - CustomStringConvertible
extension Country: CustomStringConvertible {
    public var description: String {
        return "Country(name: \(name), code: \(code))"
    }
}

// MARK: - Common Countries
extension Country {
    
    /// Common countries for quick access
    public static let commonCountries: [Country] = [
        Country(name: "United States", code: "US", fullCode: "USA", numericCode: "840", dialCode: "+1", currency: "USD", flag: "🇺🇸"),
        Country(name: "United Kingdom", code: "GB", fullCode: "GBR", numericCode: "826", dialCode: "+44", currency: "GBP", flag: "🇬🇧"),
        Country(name: "Canada", code: "CA", fullCode: "CAN", numericCode: "124", dialCode: "+1", currency: "CAD", flag: "🇨🇦"),
        Country(name: "Australia", code: "AU", fullCode: "AUS", numericCode: "036", dialCode: "+61", currency: "AUD", flag: "🇦🇺"),
        Country(name: "Germany", code: "DE", fullCode: "DEU", numericCode: "276", dialCode: "+49", currency: "EUR", flag: "🇩🇪"),
        Country(name: "France", code: "FR", fullCode: "FRA", numericCode: "250", dialCode: "+33", currency: "EUR", flag: "🇫🇷"),
        Country(name: "Japan", code: "JP", fullCode: "JPN", numericCode: "392", dialCode: "+81", currency: "JPY", flag: "🇯🇵"),
        Country(name: "China", code: "CN", fullCode: "CHN", numericCode: "156", dialCode: "+86", currency: "CNY", flag: "🇨🇳"),
        Country(name: "India", code: "IN", fullCode: "IND", numericCode: "356", dialCode: "+91", currency: "INR", flag: "🇮🇳"),
        Country(name: "Brazil", code: "BR", fullCode: "BRA", numericCode: "076", dialCode: "+55", currency: "BRL", flag: "🇧🇷"),
        Country(name: "Mexico", code: "MX", fullCode: "MEX", numericCode: "484", dialCode: "+52", currency: "MXN", flag: "🇲🇽"),
        Country(name: "Spain", code: "ES", fullCode: "ESP", numericCode: "724", dialCode: "+34", currency: "EUR", flag: "🇪🇸"),
        Country(name: "Italy", code: "IT", fullCode: "ITA", numericCode: "380", dialCode: "+39", currency: "EUR", flag: "🇮🇹"),
        Country(name: "Russia", code: "RU", fullCode: "RUS", numericCode: "643", dialCode: "+7", currency: "RUB", flag: "🇷🇺"),
        Country(name: "South Korea", code: "KR", fullCode: "KOR", numericCode: "410", dialCode: "+82", currency: "KRW", flag: "🇰🇷")
    ]
    
    /// Get country by code
    /// - Parameter code: 2-letter country code
    /// - Returns: Country if found
    public static func byCode(_ code: String) -> Country? {
        return commonCountries.first { $0.code.lowercased() == code.lowercased() }
    }
    
    /// Get country by name
    /// - Parameter name: Country name
    /// - Returns: Country if found
    public static func byName(_ name: String) -> Country? {
        return commonCountries.first { $0.name.lowercased() == name.lowercased() }
    }
}
