//
//  MovieDetails.swift
//  Domain
//
//  Created by Shahriar Rahman Shaon on 28/8/25.
//

import Foundation

/// Represents detailed information about a movie
public struct MovieDetails: Codable, Equatable, Identifiable {
    
    // MARK: - Properties
    public let id: String
    public let movieId: String
    public let title: String
    public let fullDescription: String
    public let imageUrl: String
    public let rating: Double
    public let genres: [Genre]
    public let releaseYear: Int
    public let duration: Int? // in minutes
    public let director: String?
    public let cast: [String]
    public let language: String?
    public let country: String?
    public let budget: Double?
    public let boxOffice: Double?
    public let imdbId: String?
    public let tmdbId: String?
    
    // MARK: - Initialization
    public init(
        movieId: String,
        title: String,
        fullDescription: String,
        imageUrl: String,
        rating: Double,
        genres: [Genre],
        releaseYear: Int,
        duration: Int? = nil,
        director: String? = nil,
        cast: [String] = [],
        language: String? = nil,
        country: String? = nil,
        budget: Double? = nil,
        boxOffice: Double? = nil,
        imdbId: String? = nil,
        tmdbId: String? = nil
    ) {
        self.id = movieId
        self.movieId = movieId
        self.title = title
        self.fullDescription = fullDescription
        self.imageUrl = imageUrl
        self.rating = rating
        self.genres = genres
        self.releaseYear = releaseYear
        self.duration = duration
        self.director = director
        self.cast = cast
        self.language = language
        self.country = country
        self.budget = budget
        self.boxOffice = boxOffice
        self.imdbId = imdbId
        self.tmdbId = tmdbId
    }
    
    // MARK: - Computed Properties
    
    /// Formatted rating string
    public var formattedRating: String {
        return String(format: "%.1f", rating)
    }
    
    /// Rating out of 5 stars
    public var ratingOutOfFive: Double {
        return (rating / 10.0) * 5.0
    }
    
    /// Formatted duration string
    public var formattedDuration: String? {
        guard let duration = duration else { return nil }
        let hours = duration / 60
        let minutes = duration % 60
        
        if hours > 0 {
            return minutes > 0 ? "\(hours)h \(minutes)m" : "\(hours)h"
        } else {
            return "\(minutes)m"
        }
    }
    
    /// Primary genre (first in the list)
    public var primaryGenre: Genre? {
        return genres.first
    }
    
    /// Genres as display names
    public var genreDisplayNames: [String] {
        return genres.map { $0.displayName }
    }
    
    /// Genres as comma-separated string
    public var genresString: String {
        return genreDisplayNames.joined(separator: ", ")
    }
    
    /// Main cast members (first 5)
    public var mainCast: [String] {
        return Array(cast.prefix(5))
    }
    
    /// Cast as comma-separated string
    public var castString: String {
        return mainCast.joined(separator: ", ")
    }
    
    /// Formatted budget string
    public var formattedBudget: String? {
        guard let budget = budget else { return nil }
        return formatCurrency(budget)
    }
    
    /// Formatted box office string
    public var formattedBoxOffice: String? {
        guard let boxOffice = boxOffice else { return nil }
        return formatCurrency(boxOffice)
    }
    
    /// Check if movie is highly rated (8.0+)
    public var isHighlyRated: Bool {
        return rating >= 8.0
    }
    
    /// Check if movie is recent (within last 5 years)
    public var isRecent: Bool {
        let currentYear = Calendar.current.component(.year, from: Date())
        return (currentYear - releaseYear) <= 5
    }
    
    /// Check if movie was profitable (box office > budget)
    public var wasProfitable: Bool? {
        guard let budget = budget, let boxOffice = boxOffice else { return nil }
        return boxOffice > budget
    }
    
    /// Profit/loss amount
    public var profitLoss: Double? {
        guard let budget = budget, let boxOffice = boxOffice else { return nil }
        return boxOffice - budget
    }
    
    /// Convert to basic Movie object
    public func toMovie() -> Movie {
        return Movie(
            movieId: movieId,
            title: title,
            year: releaseYear,
            rating: rating,
            poster: imageUrl,
            genres: genres,
            shortDescription: String(fullDescription.prefix(200))
        )
    }
    
    // MARK: - Private Methods
    
    private func formatCurrency(_ amount: Double) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "USD"
        formatter.maximumFractionDigits = 0
        
        // Format in millions or billions
        if amount >= 1_000_000_000 {
            formatter.multiplier = 0.000000001
            return (formatter.string(from: NSNumber(value: amount)) ?? "$0") + "B"
        } else if amount >= 1_000_000 {
            formatter.multiplier = 0.000001
            return (formatter.string(from: NSNumber(value: amount)) ?? "$0") + "M"
        } else {
            return formatter.string(from: NSNumber(value: amount)) ?? "$0"
        }
    }
}

// MARK: - CustomStringConvertible
extension MovieDetails: CustomStringConvertible {
    public var description: String {
        return "MovieDetails(title: \(title), year: \(releaseYear), rating: \(formattedRating))"
    }
}
