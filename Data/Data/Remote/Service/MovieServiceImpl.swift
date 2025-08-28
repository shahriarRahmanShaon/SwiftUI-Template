//
//  MovieServiceImpl.swift
//  Data
//
//  Created by Shahriar Rahman Shaon on 28/8/25.
//

import Foundation
import Combine

/// Implementation of MovieServiceProtocol - simple API calls only
public final class MovieServiceImpl: MovieServiceProtocol {
    
    // MARK: - Properties
    private let apiClient: ApiClientProtocol
    
    // MARK: - Initialization
    public init(apiClient: ApiClientProtocol) {
        self.apiClient = apiClient
        Logger.info("MovieServiceImpl initialized")
    }
    
    // MARK: - MovieServiceProtocol Implementation
    
    public func getPopularMovies(page: Int?, language: String?, region: String?) -> AnyPublisher<MovieListResponse, DataError> {
        let parameters = buildCommonParameters(page: page, language: language, region: region)
        return apiClient.get<MovieListResponse>(APIEndpoints.Movies.popular, parameters: parameters, isAuthenticationRequired: true)
    }
    
    public func getTrendingMovies(timeWindow: String?, page: Int?) -> AnyPublisher<MovieListResponse, DataError> {
        var parameters: [String: Any] = [:]
        if let page = page {
            parameters[APIEndpoints.CommonParameters.page] = page
        }
        if let timeWindow = timeWindow {
            parameters["time_window"] = timeWindow
        }
        return apiClient.get<MovieListResponse>(APIEndpoints.Movies.trending, parameters: parameters, isAuthenticationRequired: true)
    }
    
    public func getTopRatedMovies(page: Int?, language: String?, region: String?) -> AnyPublisher<MovieListResponse, DataError> {
        let parameters = buildCommonParameters(page: page, language: language, region: region)
        return apiClient.get<MovieListResponse>(APIEndpoints.Movies.topRated, parameters: parameters, isAuthenticationRequired: true)
    }
    
    public func getUpcomingMovies(page: Int?, language: String?, region: String?) -> AnyPublisher<MovieListResponse, DataError> {
        let parameters = buildCommonParameters(page: page, language: language, region: region)
        return apiClient.get<MovieListResponse>(APIEndpoints.Movies.upcoming, parameters: parameters, isAuthenticationRequired: true)
    }
    
    public func getNowPlayingMovies(page: Int?, language: String?, region: String?) -> AnyPublisher<MovieListResponse, DataError> {
        let parameters = buildCommonParameters(page: page, language: language, region: region)
        return apiClient.get<MovieListResponse>(APIEndpoints.Movies.nowPlaying, parameters: parameters, isAuthenticationRequired: true)
    }
    
    public func searchMovies(
        query: String,
        page: Int?,
        includeAdult: Bool?,
        language: String?,
        region: String?,
        year: Int?,
        primaryReleaseYear: Int?
    ) -> AnyPublisher<MovieListResponse, DataError> {
        let request = MovieSearchRequest(
            query: query,
            page: page,
            includeAdult: includeAdult,
            language: language,
            region: region,
            year: year,
            primaryReleaseYear: primaryReleaseYear
        )
        let parameters = request.toParameters()
        return apiClient.get<MovieListResponse>(APIEndpoints.Movies.search, parameters: parameters, isAuthenticationRequired: true)
    }
    
    public func getMoviesByGenre(
        genreIds: [Int],
        page: Int?,
        language: String?,
        sortBy: String?,
        includeAdult: Bool?,
        includeVideo: Bool?
    ) -> AnyPublisher<MovieListResponse, DataError> {
        let request = MoviesByGenreRequest(
            genreIds: genreIds,
            page: page,
            language: language,
            sortBy: sortBy,
            includeAdult: includeAdult,
            includeVideo: includeVideo
        )
        let parameters = request.toParameters()
        return apiClient.get<MovieListResponse>(APIEndpoints.Movies.byGenre, parameters: parameters, isAuthenticationRequired: true)
    }
    
    public func getMoviesGroupedByGenre(language: String?, region: String?) -> AnyPublisher<MoviesByGenreResponse, DataError> {
        let parameters = buildCommonParameters(page: nil, language: language, region: region)
        return apiClient.get<MoviesByGenreResponse>(APIEndpoints.Movies.byGenreGrouped, parameters: parameters, isAuthenticationRequired: true)
    }
    
    public func getMovieDetails(
        movieId: String,
        language: String?,
        appendToResponse: [String]?
    ) -> AnyPublisher<MovieDetailsResponse, DataError> {
        var parameters: [String: Any] = [:]
        if let language = language {
            parameters[APIEndpoints.CommonParameters.language] = language
        }
        if let appendToResponse = appendToResponse, !appendToResponse.isEmpty {
            parameters["append_to_response"] = appendToResponse.joined(separator: ",")
        }
        
        return apiClient.get<MovieDetailsResponse>(APIEndpoints.Movies.details(movieId), parameters: parameters, isAuthenticationRequired: true)
    }
    
    public func getMovieRecommendations(movieId: String, page: Int?, language: String?) -> AnyPublisher<MovieListResponse, DataError> {
        let parameters = buildCommonParameters(page: page, language: language, region: nil)
        return apiClient.get<MovieListResponse>(APIEndpoints.Movies.recommendations(movieId), parameters: parameters, isAuthenticationRequired: true)
    }
    
    public func getSimilarMovies(movieId: String, page: Int?, language: String?) -> AnyPublisher<MovieListResponse, DataError> {
        let parameters = buildCommonParameters(page: page, language: language, region: nil)
        return apiClient.get<MovieListResponse>(APIEndpoints.Movies.similar(movieId), parameters: parameters, isAuthenticationRequired: true)
    }
    
    public func getMovieVideos(movieId: String, language: String?) -> AnyPublisher<VideosResponse, DataError> {
        var parameters: [String: Any] = [:]
        if let language = language {
            parameters[APIEndpoints.CommonParameters.language] = language
        }
        return apiClient.get<VideosResponse>(APIEndpoints.Movies.videos(movieId), parameters: parameters, isAuthenticationRequired: true)
    }
    
    public func getMovieImages(movieId: String, language: String?) -> AnyPublisher<ImagesResponse, DataError> {
        var parameters: [String: Any] = [:]
        if let language = language {
            parameters[APIEndpoints.CommonParameters.language] = language
        }
        return apiClient.get<ImagesResponse>(APIEndpoints.Movies.images(movieId), parameters: parameters, isAuthenticationRequired: true)
    }
    
    public func getMovieReviews(movieId: String, page: Int?, language: String?) -> AnyPublisher<ReviewsResponse, DataError> {
        let parameters = buildCommonParameters(page: page, language: language, region: nil)
        return apiClient.get<ReviewsResponse>(APIEndpoints.Movies.reviews(movieId), parameters: parameters, isAuthenticationRequired: true)
    }
    
    public func getMovieCredits(movieId: String, language: String?) -> AnyPublisher<CreditsResponse, DataError> {
        var parameters: [String: Any] = [:]
        if let language = language {
            parameters[APIEndpoints.CommonParameters.language] = language
        }
        return apiClient.get<CreditsResponse>(APIEndpoints.Movies.credits(movieId), parameters: parameters, isAuthenticationRequired: true)
    }
    
    public func addToFavorites(movieId: String) -> AnyPublisher<AuthResponse, DataError> {
        let request = FavoriteActionRequest(movieId: movieId, action: .add)
        return apiClient.post<AuthResponse>(APIEndpoints.Movies.favorites, body: request, isAuthenticationRequired: true)
    }
    
    public func removeFromFavorites(movieId: String) -> AnyPublisher<AuthResponse, DataError> {
        let request = FavoriteActionRequest(movieId: movieId, action: .remove)
        return apiClient.post<AuthResponse>(APIEndpoints.Movies.favorites, body: request, isAuthenticationRequired: true)
    }
    
    public func getFavoriteMovies(page: Int?, language: String?, sortBy: String?) -> AnyPublisher<MovieListResponse, DataError> {
        var parameters = buildCommonParameters(page: page, language: language, region: nil)
        if let sortBy = sortBy {
            parameters[APIEndpoints.CommonParameters.sortBy] = sortBy
        }
        return apiClient.get<MovieListResponse>(APIEndpoints.Movies.favorites, parameters: parameters, isAuthenticationRequired: true)
    }
    
    // MARK: - Helper Methods
    
    private func buildCommonParameters(page: Int?, language: String?, region: String?) -> [String: Any] {
        var parameters: [String: Any] = [:]
        
        if let page = page {
            parameters[APIEndpoints.CommonParameters.page] = page
        }
        if let language = language {
            parameters[APIEndpoints.CommonParameters.language] = language
        }
        if let region = region {
            parameters[APIEndpoints.CommonParameters.region] = region
        }
        
        return parameters
    }
}