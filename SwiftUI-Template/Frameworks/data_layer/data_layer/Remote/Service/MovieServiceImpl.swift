//
//  MovieServiceImpl.swift
//  Data
//
//  Created by Shahriar Rahman Shaon on 28/8/25.
//

import Foundation
import Combine
import domain_layer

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
    
    public func getPopularMovies(page: Int?, language: String?, region: String?) -> AnyPublisher<MovieListResponse, domain_layer.DataError> {
        let parameters = buildCommonParameters(page: page, language: language, region: region)
        let publisher: AnyPublisher<MovieListResponse, domain_layer.DataError> = apiClient.get(APIEndpoints.Movies.popular, parameters: parameters, isAuthenticationRequired: true)
        return publisher
    }
    
    public func getTrendingMovies(timeWindow: String?, page: Int?) -> AnyPublisher<MovieListResponse, domain_layer.DataError> {
        var parameters: [String: Any] = [:]
        if let page = page {
            parameters[APIEndpoints.CommonParameters.page] = page
        }
        if let timeWindow = timeWindow {
            parameters["time_window"] = timeWindow
        }
        let publisher: AnyPublisher<MovieListResponse, domain_layer.DataError> = apiClient.get(APIEndpoints.Movies.trending, parameters: parameters, isAuthenticationRequired: true)
        return publisher
    }
    
    public func getTopRatedMovies(page: Int?, language: String?, region: String?) -> AnyPublisher<MovieListResponse, domain_layer.DataError> {
        let parameters = buildCommonParameters(page: page, language: language, region: region)
        let publisher: AnyPublisher<MovieListResponse, domain_layer.DataError> = apiClient.get(APIEndpoints.Movies.topRated, parameters: parameters, isAuthenticationRequired: true)
        return publisher
    }
    
    public func getUpcomingMovies(page: Int?, language: String?, region: String?) -> AnyPublisher<MovieListResponse, domain_layer.DataError> {
        let parameters = buildCommonParameters(page: page, language: language, region: region)
        let publisher: AnyPublisher<MovieListResponse, domain_layer.DataError> = apiClient.get(APIEndpoints.Movies.upcoming, parameters: parameters, isAuthenticationRequired: true)
        return publisher
    }
    
    public func getNowPlayingMovies(page: Int?, language: String?, region: String?) -> AnyPublisher<MovieListResponse, domain_layer.DataError> {
        let parameters = buildCommonParameters(page: page, language: language, region: region)
        let publisher: AnyPublisher<MovieListResponse, domain_layer.DataError> = apiClient.get(APIEndpoints.Movies.nowPlaying, parameters: parameters, isAuthenticationRequired: true)
        return publisher
    }
    
    public func searchMovies(
        query: String,
        page: Int?,
        includeAdult: Bool?,
        language: String?,
        region: String?,
        year: Int?,
        primaryReleaseYear: Int?
    ) -> AnyPublisher<MovieListResponse, domain_layer.DataError> {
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
        let publisher: AnyPublisher<MovieListResponse, domain_layer.DataError> = apiClient.get(APIEndpoints.Movies.search, parameters: parameters, isAuthenticationRequired: true)
        return publisher
    }
    
    public func getMoviesByGenre(
        genreIds: [Int],
        page: Int?,
        language: String?,
        sortBy: String?,
        includeAdult: Bool?,
        includeVideo: Bool?
    ) -> AnyPublisher<MovieListResponse, domain_layer.DataError> {
        let request = MoviesByGenreRequest(
            genreIds: genreIds,
            page: page,
            language: language,
            sortBy: sortBy,
            includeAdult: includeAdult,
            includeVideo: includeVideo
        )
        let parameters = request.toParameters()
        let publisher: AnyPublisher<MovieListResponse, domain_layer.DataError> = apiClient.get(APIEndpoints.Movies.byGenre, parameters: parameters, isAuthenticationRequired: true)
        return publisher
    }
    
    public func getMoviesGroupedByGenre(language: String?, region: String?) -> AnyPublisher<MoviesByGenreResponse, domain_layer.DataError> {
        let parameters = buildCommonParameters(page: nil, language: language, region: region)
        let publisher: AnyPublisher<MoviesByGenreResponse, domain_layer.DataError> = apiClient.get(APIEndpoints.Movies.byGenreGrouped, parameters: parameters, isAuthenticationRequired: true)
        return publisher
    }
    
    public func getMovieDetails(
        movieId: String,
        language: String?,
        appendToResponse: [String]?
    ) -> AnyPublisher<MovieDetailsResponse, domain_layer.DataError> {
        var parameters: [String: Any] = [:]
        if let language = language {
            parameters[APIEndpoints.CommonParameters.language] = language
        }
        if let appendToResponse = appendToResponse, !appendToResponse.isEmpty {
            parameters["append_to_response"] = appendToResponse.joined(separator: ",")
        }
        
        let publisher: AnyPublisher<MovieDetailsResponse, domain_layer.DataError> = apiClient.get(APIEndpoints.Movies.details(movieId), parameters: parameters, isAuthenticationRequired: true)
        return publisher
    }
    
    public func getMovieRecommendations(movieId: String, page: Int?, language: String?) -> AnyPublisher<MovieListResponse, domain_layer.DataError> {
        let parameters = buildCommonParameters(page: page, language: language, region: nil)
        let publisher: AnyPublisher<MovieListResponse, domain_layer.DataError> = apiClient.get(APIEndpoints.Movies.recommendations(movieId), parameters: parameters, isAuthenticationRequired: true)
        return publisher
    }
    
    public func getSimilarMovies(movieId: String, page: Int?, language: String?) -> AnyPublisher<MovieListResponse, domain_layer.DataError> {
        let parameters = buildCommonParameters(page: page, language: language, region: nil)
        let publisher: AnyPublisher<MovieListResponse, domain_layer.DataError> = apiClient.get(APIEndpoints.Movies.similar(movieId), parameters: parameters, isAuthenticationRequired: true)
        return publisher
    }
    
    public func getMovieVideos(movieId: String, language: String?) -> AnyPublisher<VideosResponse, domain_layer.DataError> {
        var parameters: [String: Any] = [:]
        if let language = language {
            parameters[APIEndpoints.CommonParameters.language] = language
        }
        let publisher: AnyPublisher<VideosResponse, domain_layer.DataError> = apiClient.get(APIEndpoints.Movies.videos(movieId), parameters: parameters, isAuthenticationRequired: true)
        return publisher
    }
    
    public func getMovieImages(movieId: String, language: String?) -> AnyPublisher<ImagesResponse, domain_layer.DataError> {
        var parameters: [String: Any] = [:]
        if let language = language {
            parameters[APIEndpoints.CommonParameters.language] = language
        }
        let publisher: AnyPublisher<ImagesResponse, domain_layer.DataError> = apiClient.get(APIEndpoints.Movies.images(movieId), parameters: parameters, isAuthenticationRequired: true)
        return publisher
    }
    
    public func getMovieReviews(movieId: String, page: Int?, language: String?) -> AnyPublisher<ReviewsResponse, domain_layer.DataError> {
        let parameters = buildCommonParameters(page: page, language: language, region: nil)
        let publisher: AnyPublisher<ReviewsResponse, domain_layer.DataError> = apiClient.get(APIEndpoints.Movies.reviews(movieId), parameters: parameters, isAuthenticationRequired: true)
        return publisher
    }
    
    public func getMovieCredits(movieId: String, language: String?) -> AnyPublisher<CreditsResponse, domain_layer.DataError> {
        var parameters: [String: Any] = [:]
        if let language = language {
            parameters[APIEndpoints.CommonParameters.language] = language
        }
        let publisher: AnyPublisher<CreditsResponse, domain_layer.DataError> = apiClient.get(APIEndpoints.Movies.credits(movieId), parameters: parameters, isAuthenticationRequired: true)
        return publisher
    }
    
    public func addToFavorites(movieId: String) -> AnyPublisher<AuthResponse, domain_layer.DataError> {
        let request = FavoriteActionRequest(movieId: movieId, action: .add)
        let publisher: AnyPublisher<AuthResponse, domain_layer.DataError> = apiClient.post(APIEndpoints.Movies.favorites, body: request, isAuthenticationRequired: true)
        return publisher
    }
    
    public func removeFromFavorites(movieId: String) -> AnyPublisher<AuthResponse, domain_layer.DataError> {
        let request = FavoriteActionRequest(movieId: movieId, action: .remove)
        let publisher: AnyPublisher<AuthResponse, domain_layer.DataError> = apiClient.post(APIEndpoints.Movies.favorites, body: request, isAuthenticationRequired: true)
        return publisher
    }
    
    public func getFavoriteMovies(page: Int?, language: String?, sortBy: String?) -> AnyPublisher<MovieListResponse, domain_layer.DataError> {
        var parameters = buildCommonParameters(page: page, language: language, region: nil)
        if let sortBy = sortBy {
            parameters[APIEndpoints.CommonParameters.sortBy] = sortBy
        }
        let publisher: AnyPublisher<MovieListResponse, domain_layer.DataError> = apiClient.get(APIEndpoints.Movies.favorites, parameters: parameters, isAuthenticationRequired: true)
        return publisher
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