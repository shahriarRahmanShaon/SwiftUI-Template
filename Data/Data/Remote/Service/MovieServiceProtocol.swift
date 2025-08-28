//
//  MovieServiceProtocol.swift
//  Data
//
//  Created by Shahriar Rahman Shaon on 28/8/25.
//

import Foundation
import Combine

/// Protocol for movie service
public protocol MovieServiceProtocol {
    /// Get popular movies
    /// - Parameters:
    ///   - page: Page number
    ///   - language: Language code
    ///   - region: Region code
    /// - Returns: Publisher emitting MovieListResponse or DataError
    func getPopularMovies(page: Int?, language: String?, region: String?) -> AnyPublisher<MovieListResponse, DataError>
    
    /// Get trending movies
    /// - Parameters:
    ///   - timeWindow: Time window (day/week)
    ///   - page: Page number
    /// - Returns: Publisher emitting MovieListResponse or DataError
    func getTrendingMovies(timeWindow: String?, page: Int?) -> AnyPublisher<MovieListResponse, DataError>
    
    /// Get top rated movies
    /// - Parameters:
    ///   - page: Page number
    ///   - language: Language code
    ///   - region: Region code
    /// - Returns: Publisher emitting MovieListResponse or DataError
    func getTopRatedMovies(page: Int?, language: String?, region: String?) -> AnyPublisher<MovieListResponse, DataError>
    
    /// Get upcoming movies
    /// - Parameters:
    ///   - page: Page number
    ///   - language: Language code
    ///   - region: Region code
    /// - Returns: Publisher emitting MovieListResponse or DataError
    func getUpcomingMovies(page: Int?, language: String?, region: String?) -> AnyPublisher<MovieListResponse, DataError>
    
    /// Get now playing movies
    /// - Parameters:
    ///   - page: Page number
    ///   - language: Language code
    ///   - region: Region code
    /// - Returns: Publisher emitting MovieListResponse or DataError
    func getNowPlayingMovies(page: Int?, language: String?, region: String?) -> AnyPublisher<MovieListResponse, DataError>
    
    /// Search movies
    /// - Parameters:
    ///   - query: Search query
    ///   - page: Page number
    ///   - includeAdult: Include adult content
    ///   - language: Language code
    ///   - region: Region code
    ///   - year: Release year
    ///   - primaryReleaseYear: Primary release year
    /// - Returns: Publisher emitting MovieListResponse or DataError
    func searchMovies(
        query: String,
        page: Int?,
        includeAdult: Bool?,
        language: String?,
        region: String?,
        year: Int?,
        primaryReleaseYear: Int?
    ) -> AnyPublisher<MovieListResponse, DataError>
    
    /// Get movies by genre
    /// - Parameters:
    ///   - genreIds: Genre IDs
    ///   - page: Page number
    ///   - language: Language code
    ///   - sortBy: Sort criteria
    ///   - includeAdult: Include adult content
    ///   - includeVideo: Include video content
    /// - Returns: Publisher emitting MovieListResponse or DataError
    func getMoviesByGenre(
        genreIds: [Int],
        page: Int?,
        language: String?,
        sortBy: String?,
        includeAdult: Bool?,
        includeVideo: Bool?
    ) -> AnyPublisher<MovieListResponse, DataError>
    
    /// Get movies grouped by genre
    /// - Parameters:
    ///   - language: Language code
    ///   - region: Region code
    /// - Returns: Publisher emitting MoviesByGenreResponse or DataError
    func getMoviesGroupedByGenre(language: String?, region: String?) -> AnyPublisher<MoviesByGenreResponse, DataError>
    
    /// Get movie details
    /// - Parameters:
    ///   - movieId: Movie ID
    ///   - language: Language code
    ///   - appendToResponse: Additional data to include
    /// - Returns: Publisher emitting MovieDetailsResponse or DataError
    func getMovieDetails(
        movieId: String,
        language: String?,
        appendToResponse: [String]?
    ) -> AnyPublisher<MovieDetailsResponse, DataError>
    
    /// Get movie recommendations
    /// - Parameters:
    ///   - movieId: Movie ID
    ///   - page: Page number
    ///   - language: Language code
    /// - Returns: Publisher emitting MovieListResponse or DataError
    func getMovieRecommendations(movieId: String, page: Int?, language: String?) -> AnyPublisher<MovieListResponse, DataError>
    
    /// Get similar movies
    /// - Parameters:
    ///   - movieId: Movie ID
    ///   - page: Page number
    ///   - language: Language code
    /// - Returns: Publisher emitting MovieListResponse or DataError
    func getSimilarMovies(movieId: String, page: Int?, language: String?) -> AnyPublisher<MovieListResponse, DataError>
    
    /// Get movie videos
    /// - Parameters:
    ///   - movieId: Movie ID
    ///   - language: Language code
    /// - Returns: Publisher emitting VideosResponse or DataError
    func getMovieVideos(movieId: String, language: String?) -> AnyPublisher<VideosResponse, DataError>
    
    /// Get movie images
    /// - Parameters:
    ///   - movieId: Movie ID
    ///   - language: Language code
    /// - Returns: Publisher emitting ImagesResponse or DataError
    func getMovieImages(movieId: String, language: String?) -> AnyPublisher<ImagesResponse, DataError>
    
    /// Get movie reviews
    /// - Parameters:
    ///   - movieId: Movie ID
    ///   - page: Page number
    ///   - language: Language code
    /// - Returns: Publisher emitting ReviewsResponse or DataError
    func getMovieReviews(movieId: String, page: Int?, language: String?) -> AnyPublisher<ReviewsResponse, DataError>
    
    /// Get movie credits
    /// - Parameters:
    ///   - movieId: Movie ID
    ///   - language: Language code
    /// - Returns: Publisher emitting CreditsResponse or DataError
    func getMovieCredits(movieId: String, language: String?) -> AnyPublisher<CreditsResponse, DataError>
    
    /// Add movie to favorites
    /// - Parameter movieId: Movie ID
    /// - Returns: Publisher emitting AuthResponse or DataError
    func addToFavorites(movieId: String) -> AnyPublisher<AuthResponse, DataError>
    
    /// Remove movie from favorites
    /// - Parameter movieId: Movie ID
    /// - Returns: Publisher emitting AuthResponse or DataError
    func removeFromFavorites(movieId: String) -> AnyPublisher<AuthResponse, DataError>
    
    /// Get favorite movies
    /// - Parameters:
    ///   - page: Page number
    ///   - language: Language code
    ///   - sortBy: Sort criteria
    /// - Returns: Publisher emitting MovieListResponse or DataError
    func getFavoriteMovies(page: Int?, language: String?, sortBy: String?) -> AnyPublisher<MovieListResponse, DataError>
}

// MARK: - Additional Response Models for Movie Service

/// Videos response model
public struct VideosResponse: Codable {
    public let success: Bool
    public let data: [VideoResponse]?
    public let errors: [String]?
    
    public init(success: Bool, data: [VideoResponse]? = nil, errors: [String]? = nil) {
        self.success = success
        self.data = data
        self.errors = errors
    }
}

/// Images response model
public struct ImagesResponse: Codable {
    public let success: Bool
    public let data: MovieImagesResponse?
    public let errors: [String]?
    
    public init(success: Bool, data: MovieImagesResponse? = nil, errors: [String]? = nil) {
        self.success = success
        self.data = data
        self.errors = errors
    }
}

/// Reviews response model
public struct ReviewsResponse: Codable {
    public let success: Bool
    public let data: [ReviewResponse]?
    public let pagination: PaginationInfo?
    public let errors: [String]?
    
    public init(success: Bool, data: [ReviewResponse]? = nil, pagination: PaginationInfo? = nil, errors: [String]? = nil) {
        self.success = success
        self.data = data
        self.pagination = pagination
        self.errors = errors
    }
}

/// Credits response model
public struct CreditsResponse: Codable {
    public let success: Bool
    public let data: CreditsData?
    public let errors: [String]?
    
    public init(success: Bool, data: CreditsData? = nil, errors: [String]? = nil) {
        self.success = success
        self.data = data
        self.errors = errors
    }
}

/// Credits data model
public struct CreditsData: Codable {
    public let cast: [CastMemberResponse]?
    public let crew: [CrewMemberResponse]?
    
    public init(cast: [CastMemberResponse]? = nil, crew: [CrewMemberResponse]? = nil) {
        self.cast = cast
        self.crew = crew
    }
}
