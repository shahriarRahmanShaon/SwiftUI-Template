//
//  CountryEntity.swift
//  Data
//
//  Created by Shahriar Rahman Shaon on 28/8/25.
//

import Foundation
import Combine

/// Storage entity for country data
public struct CountryEntity: Codable, Equatable, StorageEntity {
    
    // MARK: - Properties
    public let name: String
    public let code: String // ISO 3166-1 alpha-2 country code
    public let fullCode: String? // ISO 3166-1 alpha-3 country code
    public let numericCode: String? // ISO 3166-1 numeric country code
    public let dialCode: String? // Phone dial code
    public let currency: String? // Currency code
    public let flag: String? // Flag emoji or URL
    public let continent: String?
    public let region: String?
    public let subregion: String?
    public let lastUpdatedAt: Date
    
    // MARK: - Initialization
    public init(
        name: String,
        code: String,
        fullCode: String? = nil,
        numericCode: String? = nil,
        dialCode: String? = nil,
        currency: String? = nil,
        flag: String? = nil,
        continent: String? = nil,
        region: String? = nil,
        subregion: String? = nil,
        lastUpdatedAt: Date = Date()
    ) {
        self.name = name
        self.code = code.uppercased()
        self.fullCode = fullCode?.uppercased()
        self.numericCode = numericCode
        self.dialCode = dialCode
        self.currency = currency?.uppercased()
        self.flag = flag
        self.continent = continent
        self.region = region
        self.subregion = subregion
        self.lastUpdatedAt = lastUpdatedAt
    }
    
    /// Initialize from domain Country
    public init(from country: Country) {
        self.name = country.name
        self.code = country.code
        self.fullCode = country.fullCode
        self.numericCode = country.numericCode
        self.dialCode = country.dialCode
        self.currency = country.currency
        self.flag = country.flag
        self.continent = nil
        self.region = nil
        self.subregion = nil
        self.lastUpdatedAt = Date()
    }
    
    // MARK: - StorageEntity Implementation
    public var storageKey: String {
        return "country_\(code)"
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
    
    /// Geographic location string
    public var geographicLocation: String? {
        let components = [continent, region, subregion].compactMap { $0 }
        return components.isEmpty ? nil : components.joined(separator: " > ")
    }
    
    /// Age of the country data
    public var dataAge: TimeInterval {
        return Date().timeIntervalSince(lastUpdatedAt)
    }
    
    /// Check if country data is recent (less than 30 days old)
    public var isRecentData: Bool {
        return dataAge < 2_592_000 // 30 days
    }
    
    // MARK: - Methods
    
    /// Convert to domain Country
    public func toDomainModel() -> Country {
        return Country(
            name: name,
            code: code,
            fullCode: fullCode,
            numericCode: numericCode,
            dialCode: dialCode,
            currency: currency,
            flag: flag
        )
    }
    
    /// Create country with updated information
    /// - Parameters:
    ///   - continent: Continent name
    ///   - region: Region name
    ///   - subregion: Subregion name
    /// - Returns: Updated CountryEntity
    public func updatingGeographicInfo(
        continent: String? = nil,
        region: String? = nil,
        subregion: String? = nil
    ) -> CountryEntity {
        return CountryEntity(
            name: self.name,
            code: self.code,
            fullCode: self.fullCode,
            numericCode: self.numericCode,
            dialCode: self.dialCode,
            currency: self.currency,
            flag: self.flag,
            continent: continent ?? self.continent,
            region: region ?? self.region,
            subregion: subregion ?? self.subregion,
            lastUpdatedAt: Date()
        )
    }
    
    /// Create country with refreshed timestamp
    /// - Returns: Updated CountryEntity
    public func refreshingTimestamp() -> CountryEntity {
        return CountryEntity(
            name: self.name,
            code: self.code,
            fullCode: self.fullCode,
            numericCode: self.numericCode,
            dialCode: self.dialCode,
            currency: self.currency,
            flag: self.flag,
            continent: self.continent,
            region: self.region,
            subregion: self.subregion,
            lastUpdatedAt: Date()
        )
    }
}

// MARK: - Static Methods
public extension CountryEntity {
    
    /// Get current user's country
    /// - Returns: Publisher emitting CountryEntity or DataError
    static func getCurrentCountry() -> AnyPublisher<CountryEntity?, DataError> {
        let localStorage: LocalStorageProtocol = DIContainer.shared.resolve()
        return localStorage.retrieve(CountryEntity.self, forKey: "current_country")
    }
    
    /// Save as current country
    /// - Parameter country: Country to save
    /// - Returns: Publisher emitting success or DataError
    static func saveAsCurrentCountry(_ country: CountryEntity) -> AnyPublisher<Void, DataError> {
        let localStorage: LocalStorageProtocol = DIContainer.shared.resolve()
        return localStorage.save(country, forKey: "current_country")
    }
    
    /// Get cached countries
    /// - Returns: Publisher emitting array of CountryEntity or DataError
    static func getCachedCountries() -> AnyPublisher<[CountryEntity], DataError> {
        let localStorage: LocalStorageProtocol = DIContainer.shared.resolve()
        return localStorage.retrieve([CountryEntity].self, forKey: "cached_countries")
            .map { countries in
                return countries ?? []
            }
            .eraseToAnyPublisher()
    }
    
    /// Save countries to cache
    /// - Parameter countries: Countries to cache
    /// - Returns: Publisher emitting success or DataError
    static func saveCountriesToCache(_ countries: [CountryEntity]) -> AnyPublisher<Void, DataError> {
        let localStorage: LocalStorageProtocol = DIContainer.shared.resolve()
        return localStorage.save(countries, forKey: "cached_countries")
    }
    
    /// Find country by code
    /// - Parameter code: Country code to search for
    /// - Returns: Publisher emitting CountryEntity or DataError
    static func findByCode(_ code: String) -> AnyPublisher<CountryEntity?, DataError> {
        return getCachedCountries()
            .map { countries in
                return countries.first { $0.code.lowercased() == code.lowercased() }
            }
            .eraseToAnyPublisher()
    }
    
    /// Find country by name
    /// - Parameter name: Country name to search for
    /// - Returns: Publisher emitting CountryEntity or DataError
    static func findByName(_ name: String) -> AnyPublisher<CountryEntity?, DataError> {
        return getCachedCountries()
            .map { countries in
                return countries.first { $0.name.lowercased() == name.lowercased() }
            }
            .eraseToAnyPublisher()
    }
    
    /// Clear all country data
    /// - Returns: Publisher emitting success status or DataError
    static func clearAllCountryData() -> AnyPublisher<Bool, DataError> {
        let localStorage: LocalStorageProtocol = DIContainer.shared.resolve()
        
        return Publishers.Zip(
            localStorage.delete(forKey: "current_country"),
            localStorage.delete(forKey: "cached_countries")
        )
        .map { _, _ in true }
        .eraseToAnyPublisher()
    }
    
    /// Populate cache with common countries
    /// - Returns: Publisher emitting success or DataError
    static func populateWithCommonCountries() -> AnyPublisher<Void, DataError> {
        let commonCountriesEntities = Country.commonCountries.map { CountryEntity(from: $0) }
        return saveCountriesToCache(commonCountriesEntities)
    }
}

// MARK: - Comparable
extension CountryEntity: Comparable {
    public static func < (lhs: CountryEntity, rhs: CountryEntity) -> Bool {
        return lhs.name < rhs.name
    }
}

// MARK: - CustomStringConvertible
extension CountryEntity: CustomStringConvertible {
    public var description: String {
        return "CountryEntity(name: \(name), code: \(code))"
    }
}
