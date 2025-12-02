//
//  MovieRepositoryImpl.swift
//  Data
//
//  Created by Shahriar Rahman Shaon on 28/8/25.
//

import Foundation
import Combine
import domain_layer

/// Implementation of MovieRepositoryProtocol - calls service and maps to domain
public final class MovieRepositoryImpl: MovieRepositoryProtocol, RepositoryProtocol {
    
    // MARK: - Properties
    private let movieService: MovieServiceProtocol
    
    // MARK: - Initialization
    public init(movieService: MovieServiceProtocol) {
        self.movieService = movieService
        Logger.info("MovieRepositoryImpl initialized")
    }
    
    // MARK: - MovieRepositoryProtocol Implementation
    
    public func getMovieList() -> AnyPublisher<[domain_layer.Movie], domain_layer.DataError> {
        return movieService.getPopularMovies(page: 1, language: nil, region: nil)
            .map { response in
                return MovieMapper.mapResponseArrayToDomain(response.data?.movies ?? [])
            }
            .eraseToAnyPublisher()
    }
    
    public func searchMovies(query: String) -> AnyPublisher<[domain_layer.Movie], domain_layer.DataError> {
        guard !query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            return Just([]).setFailureType(to: domain_layer.DataError.self).eraseToAnyPublisher()
        }
        
        return movieService.searchMovies(
            query: query,
            page: 1,
            includeAdult: false,
            language: nil,
            region: nil,
            year: nil,
            primaryReleaseYear: nil
        )
        .map { response in
            return MovieMapper.mapResponseArrayToDomain(response.data?.movies ?? [])
        }
        .eraseToAnyPublisher()
    }
    
    public func getMoviesByGenre(genre: domain_layer.Genre) -> AnyPublisher<[domain_layer.Movie], domain_layer.DataError> {
        guard let genreId = genre.genreId else {
            return Fail(error: domain_layer.DataError.parsing("Invalid genre ID for \(genre.displayName)"))
                .eraseToAnyPublisher()
        }
        
        return movieService.getMoviesByGenre(
            genreIds: [genreId],
            page: 1,
            language: nil,
            sortBy: "popularity.desc",
            includeAdult: false,
            includeVideo: false
        )
        .map { response in
            return MovieMapper.mapResponseArrayToDomain(response.data?.movies ?? [])
        }
        .eraseToAnyPublisher()
    }
    
    public func getMovieDetails(movieId: String) -> AnyPublisher<domain_layer.MovieDetails, domain_layer.DataError> {
        return movieService.getMovieDetails(
            movieId: movieId,
            language: nil,
            appendToResponse: ["credits", "videos", "images", "similar", "recommendations"]
        )
        .map { response in
            return MovieMapper.mapDetailsResponseToDomain(response.data!)
        }
        .eraseToAnyPublisher()
    }
    
    public func getMoviesGroupedByGenre() -> AnyPublisher<[domain_layer.MovieListByGenre], domain_layer.DataError> {
        return movieService.getMoviesGroupedByGenre(language: nil, region: nil)
            .map { response in
                return MovieMapper.mapGenreMoviesResponseToDomain(response)
            }
            .eraseToAnyPublisher()
    }
    
    public func getTrendingMovies() -> AnyPublisher<[domain_layer.Movie], domain_layer.DataError> {
        return movieService.getTrendingMovies(timeWindow: "week", page: 1)
            .map { response in
                return MovieMapper.mapResponseArrayToDomain(response.data?.movies ?? [])
            }
            .eraseToAnyPublisher()
    }
    
    public func getTopRatedMovies() -> AnyPublisher<[domain_layer.Movie], domain_layer.DataError> {
        return movieService.getTopRatedMovies(page: 1, language: nil, region: nil)
            .map { response in
                return MovieMapper.mapResponseArrayToDomain(response.data?.movies ?? [])
            }
            .eraseToAnyPublisher()
    }
    
    public func getUpcomingMovies() -> AnyPublisher<[domain_layer.Movie], domain_layer.DataError> {
        return movieService.getUpcomingMovies(page: 1, language: nil, region: nil)
            .map { response in
                return MovieMapper.mapResponseArrayToDomain(response.data?.movies ?? [])
            }
            .eraseToAnyPublisher()
    }
    
    public func getRecommendations(for movieId: String) -> AnyPublisher<[domain_layer.Movie], domain_layer.DataError> {
        return movieService.getMovieRecommendations(movieId: movieId, page: 1, language: nil)
            .map { response in
                return MovieMapper.mapResponseArrayToDomain(response.data?.movies ?? [])
            }
            .eraseToAnyPublisher()
    }
    
    public func addToFavorites(movieId: String) -> AnyPublisher<Bool, domain_layer.DataError> {
        return movieService.addToFavorites(movieId: movieId)
            .map { response in
                return response.success
            }
            .eraseToAnyPublisher()
    }
    
    public func removeFromFavorites(movieId: String) -> AnyPublisher<Bool, domain_layer.DataError> {
        return movieService.removeFromFavorites(movieId: movieId)
            .map { response in
                return response.success
            }
            .eraseToAnyPublisher()
    }
    
    public func getFavoriteMovies() -> AnyPublisher<[domain_layer.Movie], domain_layer.DataError> {
        return movieService.getFavoriteMovies(page: 1, language: nil, sortBy: "created_at.desc")
            .map { response in
                return MovieMapper.mapResponseArrayToDomain(response.data?.movies ?? [])
            }
            .eraseToAnyPublisher()
    }
    
    public func isFavorite(movieId: String) -> AnyPublisher<Bool, domain_layer.DataError> {
        return getFavoriteMovies()
            .map { favoriteMovies in
                return favoriteMovies.contains { $0.movieId == movieId }
            }
            .eraseToAnyPublisher()
    }
}