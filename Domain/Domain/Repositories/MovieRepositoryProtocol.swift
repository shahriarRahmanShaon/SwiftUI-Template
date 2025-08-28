//
//  MovieRepositoryProtocol.swift
//  Domain
//
//  Created by Shahriar Rahman Shaon on 28/8/25.
//

import Foundation
import Combine

/// Protocol defining movie repository interface
public protocol MovieRepositoryProtocol {
    /// Get list of popular movies
    /// - Returns: Publisher emitting array of Movie or DataError
    func getMovieList() -> AnyPublisher<[Movie], DataError>
    
    /// Search movies by query string
    /// - Parameter query: Search query
    /// - Returns: Publisher emitting array of Movie or DataError
    func searchMovies(query: String) -> AnyPublisher<[Movie], DataError>
    
    /// Get movies by specific genre
    /// - Parameter genre: Movie genre
    /// - Returns: Publisher emitting array of Movie or DataError
    func getMoviesByGenre(genre: Genre) -> AnyPublisher<[Movie], DataError>
    
    /// Get detailed information about a specific movie
    /// - Parameter movieId: Movie identifier
    /// - Returns: Publisher emitting MovieDetails or DataError
    func getMovieDetails(movieId: String) -> AnyPublisher<MovieDetails, DataError>
    
    /// Get movies grouped by genre
    /// - Returns: Publisher emitting array of MovieListByGenre or DataError
    func getMoviesGroupedByGenre() -> AnyPublisher<[MovieListByGenre], DataError>
    
    /// Get trending movies
    /// - Returns: Publisher emitting array of Movie or DataError
    func getTrendingMovies() -> AnyPublisher<[Movie], DataError>
    
    /// Get top-rated movies
    /// - Returns: Publisher emitting array of Movie or DataError
    func getTopRatedMovies() -> AnyPublisher<[Movie], DataError>
    
    /// Get upcoming movies
    /// - Returns: Publisher emitting array of Movie or DataError
    func getUpcomingMovies() -> AnyPublisher<[Movie], DataError>
    
    /// Get movie recommendations based on a movie
    /// - Parameter movieId: Base movie identifier
    /// - Returns: Publisher emitting array of Movie or DataError
    func getRecommendations(for movieId: String) -> AnyPublisher<[Movie], DataError>
    
    /// Add movie to favorites
    /// - Parameter movieId: Movie identifier
    /// - Returns: Publisher emitting success status or DataError
    func addToFavorites(movieId: String) -> AnyPublisher<Bool, DataError>
    
    /// Remove movie from favorites
    /// - Parameter movieId: Movie identifier
    /// - Returns: Publisher emitting success status or DataError
    func removeFromFavorites(movieId: String) -> AnyPublisher<Bool, DataError>
    
    /// Get user's favorite movies
    /// - Returns: Publisher emitting array of Movie or DataError
    func getFavoriteMovies() -> AnyPublisher<[Movie], DataError>
    
    /// Check if movie is in favorites
    /// - Parameter movieId: Movie identifier
    /// - Returns: Publisher emitting favorite status or DataError
    func isFavorite(movieId: String) -> AnyPublisher<Bool, DataError>
}
