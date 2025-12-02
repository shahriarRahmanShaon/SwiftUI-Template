//
//  MovieListResponse.swift
//  Data
//
//  Created by Shahriar Rahman Shaon on 28/8/25.
//

import Foundation

// MARK: - MovieListResponse
/// Response model for movie list endpoints
public struct MovieListResponse: Codable {
    public let success: Bool
    public let message: String?
    public let data: MovieListData?
    public let pagination: PaginationInfo?
    public let errors: [String]?
    
    public init(
        success: Bool,
        message: String? = nil,
        data: MovieListData? = nil,
        pagination: PaginationInfo? = nil,
        errors: [String]? = nil
    ) {
        self.success = success
        self.message = message
        self.data = data
        self.pagination = pagination
        self.errors = errors
    }
}

// MARK: - MovieListData
/// Movie list data container
public struct MovieListData: Codable {
    public let movies: [MovieResponse]
    public let totalCount: Int?
    public let categories: [String]?
    
    public init(movies: [MovieResponse], totalCount: Int? = nil, categories: [String]? = nil) {
        self.movies = movies
        self.totalCount = totalCount
        self.categories = categories
    }
}

// MARK: - MovieResponse
/// Individual movie response model
public struct MovieResponse: Codable {
    public let id: String
    public let title: String
    public let originalTitle: String?
    public let overview: String?
    public let shortDescription: String?
    public let releaseDate: String?
    public let year: Int?
    public let runtime: Int? // in minutes
    public let rating: Double?
    public let voteCount: Int?
    public let popularity: Double?
    public let posterPath: String?
    public let backdropPath: String?
    public let adult: Bool?
    public let video: Bool?
    public let originalLanguage: String?
    public let genres: [GenreResponse]?
    public let genreIds: [Int]?
    public let productionCountries: [CountryResponse]?
    public let spokenLanguages: [LanguageResponse]?
    
    public init(
        id: String,
        title: String,
        originalTitle: String? = nil,
        overview: String? = nil,
        shortDescription: String? = nil,
        releaseDate: String? = nil,
        year: Int? = nil,
        runtime: Int? = nil,
        rating: Double? = nil,
        voteCount: Int? = nil,
        popularity: Double? = nil,
        posterPath: String? = nil,
        backdropPath: String? = nil,
        adult: Bool? = nil,
        video: Bool? = nil,
        originalLanguage: String? = nil,
        genres: [GenreResponse]? = nil,
        genreIds: [Int]? = nil,
        productionCountries: [CountryResponse]? = nil,
        spokenLanguages: [LanguageResponse]? = nil
    ) {
        self.id = id
        self.title = title
        self.originalTitle = originalTitle
        self.overview = overview
        self.shortDescription = shortDescription
        self.releaseDate = releaseDate
        self.year = year
        self.runtime = runtime
        self.rating = rating
        self.voteCount = voteCount
        self.popularity = popularity
        self.posterPath = posterPath
        self.backdropPath = backdropPath
        self.adult = adult
        self.video = video
        self.originalLanguage = originalLanguage
        self.genres = genres
        self.genreIds = genreIds
        self.productionCountries = productionCountries
        self.spokenLanguages = spokenLanguages
    }
    
    /// Computed properties
    public var fullPosterURL: String? {
        guard let posterPath = posterPath else { return nil }
        return "https://image.tmdb.org/t/p/w500\(posterPath)"
    }
    
    public var fullBackdropURL: String? {
        guard let backdropPath = backdropPath else { return nil }
        return "https://image.tmdb.org/t/p/w1280\(backdropPath)"
    }
    
    public var releaseYear: Int? {
        if let year = year {
            return year
        }
        
        guard let releaseDate = releaseDate else { return nil }
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter.date(from: releaseDate).map { Calendar.current.component(.year, from: $0) }
    }
    
    public var formattedRating: String? {
        guard let rating = rating else { return nil }
        return String(format: "%.1f", rating)
    }
    
    public var formattedRuntime: String? {
        guard let runtime = runtime else { return nil }
        let hours = runtime / 60
        let minutes = runtime % 60
        
        if hours > 0 {
            return minutes > 0 ? "\(hours)h \(minutes)m" : "\(hours)h"
        } else {
            return "\(minutes)m"
        }
    }
}

// MARK: - GenreResponse
/// Genre response model
public struct GenreResponse: Codable {
    public let id: Int
    public let name: String
    
    public init(id: Int, name: String) {
        self.id = id
        self.name = name
    }
}

// MARK: - CountryResponse
/// Production country response model
public struct CountryResponse: Codable {
    public let iso31661: String
    public let name: String
    
    private enum CodingKeys: String, CodingKey {
        case iso31661 = "iso_3166_1"
        case name
    }
    
    public init(iso31661: String, name: String) {
        self.iso31661 = iso31661
        self.name = name
    }
}

// MARK: - LanguageResponse
/// Spoken language response model
public struct LanguageResponse: Codable {
    public let iso6391: String
    public let name: String
    public let englishName: String?
    
    private enum CodingKeys: String, CodingKey {
        case iso6391 = "iso_639_1"
        case name
        case englishName = "english_name"
    }
    
    public init(iso6391: String, name: String, englishName: String? = nil) {
        self.iso6391 = iso6391
        self.name = name
        self.englishName = englishName
    }
}

// MARK: - PaginationInfo
/// Pagination information for movie lists
public struct PaginationInfo: Codable {
    public let page: Int
    public let totalPages: Int
    public let totalResults: Int
    public let hasNextPage: Bool?
    public let hasPreviousPage: Bool?
    
    public init(
        page: Int,
        totalPages: Int,
        totalResults: Int,
        hasNextPage: Bool? = nil,
        hasPreviousPage: Bool? = nil
    ) {
        self.page = page
        self.totalPages = totalPages
        self.totalResults = totalResults
        self.hasNextPage = hasNextPage ?? (page < totalPages)
        self.hasPreviousPage = hasPreviousPage ?? (page > 1)
    }
}

// MARK: - MoviesByGenreResponse
/// Response model for movies grouped by genre
public struct MoviesByGenreResponse: Codable {
    public let success: Bool
    public let message: String?
    public let data: [GenreMoviesData]?
    public let errors: [String]?
    
    public init(
        success: Bool,
        message: String? = nil,
        data: [GenreMoviesData]? = nil,
        errors: [String]? = nil
    ) {
        self.success = success
        self.message = message
        self.data = data
        self.errors = errors
    }
}

// MARK: - GenreMoviesData
/// Movies data for a specific genre
public struct GenreMoviesData: Codable {
    public let genre: GenreResponse
    public let movies: [MovieResponse]
    public let totalCount: Int?
    
    public init(genre: GenreResponse, movies: [MovieResponse], totalCount: Int? = nil) {
        self.genre = genre
        self.movies = movies
        self.totalCount = totalCount
    }
}
