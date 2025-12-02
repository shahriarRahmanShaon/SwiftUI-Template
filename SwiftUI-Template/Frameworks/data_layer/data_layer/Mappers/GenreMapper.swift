//
//  GenreMapper.swift
//  Data
//
//  Created by Shahriar Rahman Shaon on 28/8/25.
//

import Foundation
import domain_layer
/// Mapper for converting genre response models to domain models
public struct GenreMapper {
    
    // MARK: - Genre Response to Domain
    
    /// Map GenreResponse to Genre domain model
    /// - Parameter response: GenreResponse from API
    /// - Returns: Genre domain model or nil if mapping fails
    public static func mapResponseToDomain(_ response: GenreResponse) -> Genre? {
        return mapStringToGenre(response.name)
    }
    
    /// Map genre string to Genre enum
    /// - Parameter genreString: Genre name as string
    /// - Returns: Genre domain model or nil if not found
    public static func mapStringToGenre(_ genreString: String) -> Genre? {
        let normalizedString = genreString.lowercased()
            .replacingOccurrences(of: " ", with: "_")
            .replacingOccurrences(of: "-", with: "_")
        
        // Direct mapping attempts
        if let genre = Genre(rawValue: normalizedString) {
            return genre
        }
        
        // Custom mappings for common variations
        switch normalizedString {
        case "sci_fi", "science_fiction", "scifi":
            return .scienceFiction
        case "action_adventure", "action/adventure":
            return .action
        case "comedy_drama", "dramedy":
            return .comedy
        case "romantic_comedy", "rom_com":
            return .romance
        case "horror_thriller":
            return .horror
        case "documentary_film", "doc":
            return .documentary
        case "animated", "cartoon":
            return .animation
        case "biography_drama", "biographical":
            return .biography
        case "war_drama", "war_film":
            return .war
        case "sports", "sport_film":
            return .sport
        case "musical", "music_film":
            return .music
        case "historical", "period":
            return .history
        case "family_film", "kids":
            return .family
        case "mystery_thriller":
            return .mystery
        case "crime_thriller", "crime_drama":
            return .crime
        case "western_film", "cowboy":
            return .western
        default:
            Logger.warning("Unknown genre: \(genreString)")
            return nil
        }
    }
    
    /// Map Genre domain model to string
    /// - Parameter genre: Genre domain model
    /// - Returns: Genre display name
    public static func mapDomainToString(_ genre: Genre) -> String {
        return genre.displayName
    }
    
    /// Map array of GenreResponse to array of Genre domain models
    /// - Parameter responses: Array of GenreResponse
    /// - Returns: Array of Genre domain models (filtered for valid mappings)
    public static func mapResponseArrayToDomain(_ responses: [GenreResponse]) -> [Genre] {
        return responses.compactMap { mapResponseToDomain($0) }
    }
    
    /// Map array of genre strings to array of Genre domain models
    /// - Parameter genreStrings: Array of genre name strings
    /// - Returns: Array of Genre domain models (filtered for valid mappings)
    public static func mapStringArrayToDomain(_ genreStrings: [String]) -> [Genre] {
        return genreStrings.compactMap { mapStringToGenre($0) }
    }
    
    /// Map array of Genre domain models to array of strings
    /// - Parameter genres: Array of Genre domain models
    /// - Returns: Array of genre display names
    public static func mapDomainArrayToStrings(_ genres: [Genre]) -> [String] {
        return genres.map { mapDomainToString($0) }
    }
    
    // MARK: - Genre ID Mapping (for APIs that use numeric IDs)
    
    /// Map genre ID to Genre domain model (common TMDB IDs)
    /// - Parameter genreId: Numeric genre ID
    /// - Returns: Genre domain model or nil if not found
    public static func mapIdToGenre(_ genreId: Int) -> Genre? {
        switch genreId {
        case 28:
            return .action
        case 12:
            return .adventure
        case 16:
            return .animation
        case 99:
            return .documentary
        case 18:
            return .drama
        case 10751:
            return .family
        case 14:
            return .fantasy
        case 36:
            return .history
        case 27:
            return .horror
        case 10402:
            return .music
        case 9648:
            return .mystery
        case 10749:
            return .romance
        case 878:
            return .scienceFiction
        case 10770:
            return .thriller // TV Movie mapped to thriller
        case 53:
            return .thriller
        case 10752:
            return .war
        case 37:
            return .western
        case 35:
            return .comedy
        case 80:
            return .crime
        case 10759:
            return .action // Action & Adventure mapped to action
        case 10762:
            return .family // Kids mapped to family
        case 10763:
            return .documentary // News mapped to documentary
        case 10764:
            return .drama // Reality mapped to drama
        case 10765:
            return .scienceFiction // Sci-Fi & Fantasy mapped to sci-fi
        case 10766:
            return .drama // Soap mapped to drama
        case 10767:
            return .comedy // Talk mapped to comedy
        case 10768:
            return .war // War & Politics mapped to war
        default:
            Logger.warning("Unknown genre ID: \(genreId)")
            return nil
        }
    }
    
    /// Map Genre domain model to genre ID (common TMDB IDs)
    /// - Parameter genre: Genre domain model
    /// - Returns: Numeric genre ID or nil if not found
    public static func mapGenreToId(_ genre: Genre) -> Int? {
        switch genre {
        case .action:
            return 28
        case .adventure:
            return 12
        case .animation:
            return 16
        case .biography:
            return 99 // Using documentary ID as fallback
        case .comedy:
            return 35
        case .crime:
            return 80
        case .documentary:
            return 99
        case .drama:
            return 18
        case .family:
            return 10751
        case .fantasy:
            return 14
        case .history:
            return 36
        case .horror:
            return 27
        case .music:
            return 10402
        case .mystery:
            return 9648
        case .romance:
            return 10749
        case .scienceFiction:
            return 878
        case .sport:
            return 18 // Using drama ID as fallback
        case .thriller:
            return 53
        case .war:
            return 10752
        case .western:
            return 37
        }
    }
    
    /// Map array of genre IDs to array of Genre domain models
    /// - Parameter genreIds: Array of numeric genre IDs
    /// - Returns: Array of Genre domain models (filtered for valid mappings)
    public static func mapIdArrayToDomain(_ genreIds: [Int]) -> [Genre] {
        return genreIds.compactMap { mapIdToGenre($0) }
    }
    
    /// Map array of Genre domain models to array of genre IDs
    /// - Parameter genres: Array of Genre domain models
    /// - Returns: Array of numeric genre IDs (filtered for valid mappings)
    public static func mapDomainArrayToIds(_ genres: [Genre]) -> [Int] {
        return genres.compactMap { mapGenreToId($0) }
    }
}

// MARK: - Extensions for Response Models
extension GenreResponse {
    /// Convert to domain Genre model
    public func toDomainModel() -> Genre? {
        return GenreMapper.mapResponseToDomain(self)
    }
}

extension Array where Element == GenreResponse {
    /// Convert array to domain Genre models
    public func toDomainModels() -> [Genre] {
        return GenreMapper.mapResponseArrayToDomain(self)
    }
}

// MARK: - Extensions for Domain Models
extension Genre {
    /// Convert to display string
    public var displayString: String {
        return GenreMapper.mapDomainToString(self)
    }
    
    /// Convert to genre ID (if available)
    public var genreId: Int? {
        return GenreMapper.mapGenreToId(self)
    }
}

extension Array where Element == Genre {
    /// Convert array to display strings
    public var displayStrings: [String] {
        return GenreMapper.mapDomainArrayToStrings(self)
    }
    
    /// Convert array to genre IDs
    public var genreIds: [Int] {
        return GenreMapper.mapDomainArrayToIds(self)
    }
}
