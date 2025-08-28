//
//  MovieRequest.swift
//  Data
//
//  Created by Shahriar Rahman Shaon on 28/8/25.
//

import Foundation

// MARK: - Movie Search Request
public struct MovieSearchRequest: BaseRequest {
    public let query: String
    public let page: Int?
    public let includeAdult: Bool?
    public let language: String?
    public let region: String?
    public let year: Int?
    public let primaryReleaseYear: Int?
    
    public init(
        query: String,
        page: Int? = nil,
        includeAdult: Bool? = nil,
        language: String? = nil,
        region: String? = nil,
        year: Int? = nil,
        primaryReleaseYear: Int? = nil
    ) {
        self.query = query
        self.page = page
        self.includeAdult = includeAdult
        self.language = language
        self.region = region
        self.year = year
        self.primaryReleaseYear = primaryReleaseYear
    }
}

// MARK: - Movies by Genre Request
public struct MoviesByGenreRequest: BaseRequest {
    public let genreIds: [Int]
    public let page: Int?
    public let language: String?
    public let sortBy: String?
    public let includeAdult: Bool?
    public let includeVideo: Bool?
    public let minRating: Double?
    public let maxRating: Double?
    public let minVotes: Int?
    public let releaseDateGte: String?
    public let releaseDateLte: String?
    
    public init(
        genreIds: [Int],
        page: Int? = nil,
        language: String? = nil,
        sortBy: String? = nil,
        includeAdult: Bool? = nil,
        includeVideo: Bool? = nil,
        minRating: Double? = nil,
        maxRating: Double? = nil,
        minVotes: Int? = nil,
        releaseDateGte: String? = nil,
        releaseDateLte: String? = nil
    ) {
        self.genreIds = genreIds
        self.page = page
        self.language = language
        self.sortBy = sortBy
        self.includeAdult = includeAdult
        self.includeVideo = includeVideo
        self.minRating = minRating
        self.maxRating = maxRating
        self.minVotes = minVotes
        self.releaseDateGte = releaseDateGte
        self.releaseDateLte = releaseDateLte
    }
}

// MARK: - Movie List Request (Generic)
public struct MovieListRequest: Codable {
    public let page: Int?
    public let language: String?
    public let region: String?
    public let sortBy: String?
    public let orderBy: String?
    
    public init(
        page: Int? = nil,
        language: String? = nil,
        region: String? = nil,
        sortBy: String? = nil,
        orderBy: String? = nil
    ) {
        self.page = page
        self.language = language
        self.region = region
        self.sortBy = sortBy
        self.orderBy = orderBy
    }
}

// MARK: - Movie Details Request
public struct MovieDetailsRequest: Codable {
    public let movieId: String
    public let language: String?
    public let appendToResponse: [String]?
    
    public init(movieId: String, language: String? = nil, appendToResponse: [String]? = nil) {
        self.movieId = movieId
        self.language = language
        self.appendToResponse = appendToResponse
    }
}

// MARK: - Trending Movies Request
public struct TrendingMoviesRequest: Codable {
    public let timeWindow: String? // "day" or "week"
    public let page: Int?
    public let language: String?
    
    public init(timeWindow: String? = nil, page: Int? = nil, language: String? = nil) {
        self.timeWindow = timeWindow
        self.page = page
        self.language = language
    }
}

// MARK: - Add/Remove Favorites Request
public struct FavoriteActionRequest: BaseRequest {
    public let movieId: String
    public let action: FavoriteAction
    
    public init(movieId: String, action: FavoriteAction) {
        self.movieId = movieId
        self.action = action
    }
    
    public enum FavoriteAction: String, Codable {
        case add = "add"
        case remove = "remove"
    }
}

// MARK: - Rate Movie Request
public struct RateMovieRequest: Codable {
    public let movieId: String
    public let rating: Double // 0.5 to 10.0
    
    public init(movieId: String, rating: Double) {
        self.movieId = movieId
        self.rating = rating
    }
}

// MARK: - Add to Watchlist Request
public struct WatchlistActionRequest: Codable {
    public let movieId: String
    public let action: WatchlistAction
    
    public init(movieId: String, action: WatchlistAction) {
        self.movieId = movieId
        self.action = action
    }
    
    public enum WatchlistAction: String, Codable {
        case add = "add"
        case remove = "remove"
    }
}

// MARK: - Movie Filter Request
public struct MovieFilterRequest: Codable {
    public let genres: [Int]?
    public let year: Int?
    public let minRating: Double?
    public let maxRating: Double?
    public let sortBy: String?
    public let page: Int?
    public let language: String?
    
    public init(
        genres: [Int]? = nil,
        year: Int? = nil,
        minRating: Double? = nil,
        maxRating: Double? = nil,
        sortBy: String? = nil,
        page: Int? = nil,
        language: String? = nil
    ) {
        self.genres = genres
        self.year = year
        self.minRating = minRating
        self.maxRating = maxRating
        self.sortBy = sortBy
        self.page = page
        self.language = language
    }
}

// MARK: - Movie Review Request
public struct MovieReviewRequest: Codable {
    public let movieId: String
    public let content: String
    public let rating: Double?
    
    public init(movieId: String, content: String, rating: Double? = nil) {
        self.movieId = movieId
        self.content = content
        self.rating = rating
    }
}
