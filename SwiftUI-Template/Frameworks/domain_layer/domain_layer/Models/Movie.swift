//
//  Movie.swift
//  Domain
//
//  Created by Shahriar Rahman Shaon on 28/8/25.
//

import Foundation

/// Represents a movie in the domain layer
public struct Movie: Codable, Equatable, Identifiable {
    
    // MARK: - Properties
    public let id: String
    public let movieId: String
    public let title: String
    public let year: Int
    public let rating: Double
    public let poster: String
    public let genres: [Genre]
    public let shortDescription: String?
    
    // MARK: - Initialization
    public init(
        movieId: String,
        title: String,
        year: Int,
        rating: Double,
        poster: String,
        genres: [Genre] = [],
        shortDescription: String? = nil
    ) {
        self.id = movieId
        self.movieId = movieId
        self.title = title
        self.year = year
        self.rating = rating
        self.poster = poster
        self.genres = genres
        self.shortDescription = shortDescription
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
    
    /// Check if movie is highly rated (8.0+)
    public var isHighlyRated: Bool {
        return rating >= 8.0
    }
    
    /// Check if movie is recent (within last 5 years)
    public var isRecent: Bool {
        let currentYear = Calendar.current.component(.year, from: Date())
        return (currentYear - year) <= 5
    }
}

// MARK: - Comparable
extension Movie: Comparable {
    public static func < (lhs: Movie, rhs: Movie) -> Bool {
        // Sort by rating first, then by year, then by title
        if lhs.rating != rhs.rating {
            return lhs.rating > rhs.rating // Higher rating first
        }
        if lhs.year != rhs.year {
            return lhs.year > rhs.year // Newer year first
        }
        return lhs.title < rhs.title // Alphabetical by title
    }
}

// MARK: - CustomStringConvertible
extension Movie: CustomStringConvertible {
    public var description: String {
        return "Movie(title: \(title), year: \(year), rating: \(formattedRating))"
    }
}

// MARK: - MovieListByGenre
/// Represents a list of movies grouped by genre
public struct MovieListByGenre: Codable, Equatable, Identifiable {
    public let id: String
    public let genre: Genre
    public let movies: [Movie]
    
    public init(genre: Genre, movies: [Movie]) {
        self.id = genre.rawValue
        self.genre = genre
        self.movies = movies
    }
    
    /// Number of movies in this genre
    public var movieCount: Int {
        return movies.count
    }
    
    /// Top-rated movie in this genre
    public var topRatedMovie: Movie? {
        return movies.max(by: { $0.rating < $1.rating })
    }
}
