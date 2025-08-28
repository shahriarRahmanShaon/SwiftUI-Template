//
//  MovieRepositoryImpl.swift
//  Data
//
//  Created by Shahriar Rahman Shaon on 28/8/25.
//

import Foundation
import Combine

/// Implementation of MovieRepositoryProtocol - calls service and maps to domain
public final class MovieRepositoryImpl: MovieRepositoryProtocol, RepositoryProtocol {
    
    // MARK: - Properties
    private let movieService: MovieServiceProtocol
    private let localStorage: LocalStorageProtocol
    
    // MARK: - Cache Keys
    private enum CacheKeys {
        static let popularMovies = "popular_movies"
        static let trendingMovies = "trending_movies"
        static let topRatedMovies = "top_rated_movies"
        static let upcomingMovies = "upcoming_movies"
        static let favoriteMovies = "favorite_movies"
        static let moviesByGenre = "movies_by_genre"
        
        static func movieDetails(_ movieId: String) -> String {
            return "movie_details_\(movieId)"
        }
        
        static func moviesByGenre(_ genre: Genre) -> String {
            return "movies_genre_\(genre.rawValue)"
        }
        
        static func searchResults(_ query: String) -> String {
            return "search_\(query.lowercased().replacingOccurrences(of: " ", with: "_"))"
        }
        
        static func recommendations(_ movieId: String) -> String {
            return "recommendations_\(movieId)"
        }
    }
    
    // MARK: - Cache Duration (in seconds)
    private let cacheExpirationTime: TimeInterval = 300 // 5 minutes
    
    // MARK: - Initialization
    public init(
        movieService: MovieServiceProtocol,
        localStorage: LocalStorageProtocol
    ) {
        self.movieService = movieService
        self.localStorage = localStorage
        
        Logger.info("MovieRepositoryImpl initialized")
    }
    
    // MARK: - MovieRepositoryProtocol Implementation
    
    public func getMovieList() -> AnyPublisher<[Movie], DataError> {
        return fetchMoviesWithCache(
            serviceCall: { [weak self] in
                self?.movieService.getPopularMovies(page: 1, language: nil, region: nil) ?? 
                Fail(error: DataError.storage("Repository deallocated")).eraseToAnyPublisher()
            },
            cacheKey: CacheKeys.popularMovies
        )
    }
    
    public func searchMovies(query: String) -> AnyPublisher<[Movie], DataError> {
        guard !query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            return Just([]).setFailureType(to: DataError.self).eraseToAnyPublisher()
        }
        
        let cacheKey = CacheKeys.searchResults(query)
        
        return fetchMoviesWithCache(
            serviceCall: { [weak self] in
                self?.movieService.searchMovies(
                    query: query,
                    page: 1,
                    includeAdult: false,
                    language: nil,
                    region: nil,
                    year: nil,
                    primaryReleaseYear: nil
                ) ?? Fail(error: DataError.storage("Repository deallocated")).eraseToAnyPublisher()
            },
            cacheKey: cacheKey,
            cacheDuration: 60
        )
    }
    
    public func getMoviesByGenre(genre: Genre) -> AnyPublisher<[Movie], DataError> {
        let cacheKey = CacheKeys.moviesByGenre(genre)
        
        return fetchMoviesWithCache(
            serviceCall: { [weak self] in
                guard let genreId = genre.genreId else {
                    return Fail(error: DataError.parsing("Invalid genre ID for \(genre.displayName)"))
                        .eraseToAnyPublisher()
                }
                
                return self?.movieService.getMoviesByGenre(
                    genreIds: [genreId],
                    page: 1,
                    language: nil,
                    sortBy: "popularity.desc",
                    includeAdult: false,
                    includeVideo: false
                ) ?? Fail(error: DataError.storage("Repository deallocated")).eraseToAnyPublisher()
            },
            cacheKey: cacheKey
        )
    }
    
    public func getMovieDetails(movieId: String) -> AnyPublisher<MovieDetails, DataError> {
        let cacheKey = CacheKeys.movieDetails(movieId)
        
        return getCachedMovieDetails(cacheKey: cacheKey)
            .catch { [weak self] _ -> AnyPublisher<MovieDetails, DataError> in
                guard let self = self else {
                    return Fail(error: DataError.storage("Repository deallocated"))
                        .eraseToAnyPublisher()
                }
                
                return self.movieService.getMovieDetails(
                    movieId: movieId,
                    language: nil,
                    appendToResponse: ["credits", "videos", "images", "similar", "recommendations"]
                )
                .map { response in
                    return MovieMapper.mapDetailsResponseToDomain(response.data!)
                }
                .flatMap { movieDetails in
                    return self.cacheMovieDetails(movieDetails, cacheKey: cacheKey)
                        .map { _ in movieDetails }
                        .catch { _ in Just(movieDetails) }
                        .eraseToAnyPublisher()
                }
                .eraseToAnyPublisher()
            }
            .eraseToAnyPublisher()
    }
    
    public func getMoviesGroupedByGenre() -> AnyPublisher<[MovieListByGenre], DataError> {
        let cacheKey = CacheKeys.moviesByGenre
        
        return getCachedMoviesByGenre(cacheKey: cacheKey)
            .catch { [weak self] _ -> AnyPublisher<[MovieListByGenre], DataError> in
                guard let self = self else {
                    return Fail(error: DataError.storage("Repository deallocated"))
                        .eraseToAnyPublisher()
                }
                
                return self.movieService.getMoviesGroupedByGenre(language: nil, region: nil)
                    .map { response in
                        return MovieMapper.mapGenreMoviesResponseToDomain(response)
                    }
                    .flatMap { moviesByGenre in
                        return self.cacheMoviesByGenre(moviesByGenre, cacheKey: cacheKey)
                            .map { _ in moviesByGenre }
                            .catch { _ in Just(moviesByGenre) }
                            .eraseToAnyPublisher()
                    }
                    .eraseToAnyPublisher()
            }
            .eraseToAnyPublisher()
    }
    
    public func getTrendingMovies() -> AnyPublisher<[Movie], DataError> {
        return fetchMoviesWithCache(
            serviceCall: { [weak self] in
                self?.movieService.getTrendingMovies(timeWindow: "week", page: 1) ?? 
                Fail(error: DataError.storage("Repository deallocated")).eraseToAnyPublisher()
            },
            cacheKey: CacheKeys.trendingMovies
        )
    }
    
    public func getTopRatedMovies() -> AnyPublisher<[Movie], DataError> {
        return fetchMoviesWithCache(
            serviceCall: { [weak self] in
                self?.movieService.getTopRatedMovies(page: 1, language: nil, region: nil) ?? 
                Fail(error: DataError.storage("Repository deallocated")).eraseToAnyPublisher()
            },
            cacheKey: CacheKeys.topRatedMovies
        )
    }
    
    public func getUpcomingMovies() -> AnyPublisher<[Movie], DataError> {
        return fetchMoviesWithCache(
            serviceCall: { [weak self] in
                self?.movieService.getUpcomingMovies(page: 1, language: nil, region: nil) ?? 
                Fail(error: DataError.storage("Repository deallocated")).eraseToAnyPublisher()
            },
            cacheKey: CacheKeys.upcomingMovies
        )
    }
    
    public func getRecommendations(for movieId: String) -> AnyPublisher<[Movie], DataError> {
        let cacheKey = CacheKeys.recommendations(movieId)
        
        return fetchMoviesWithCache(
            serviceCall: { [weak self] in
                self?.movieService.getMovieRecommendations(movieId: movieId, page: 1, language: nil) ?? 
                Fail(error: DataError.storage("Repository deallocated")).eraseToAnyPublisher()
            },
            cacheKey: cacheKey,
            cacheDuration: 600
        )
    }
    
    public func addToFavorites(movieId: String) -> AnyPublisher<Bool, DataError> {
        return movieService.addToFavorites(movieId: movieId)
            .map { response in
                return response.success
            }
            .flatMap { [weak self] success -> AnyPublisher<Bool, DataError> in
                guard let self = self else {
                    return Just(success).setFailureType(to: DataError.self).eraseToAnyPublisher()
                }
                
                return self.clearCache(key: CacheKeys.favoriteMovies)
                    .map { _ in success }
                    .catch { _ in Just(success) }
                    .eraseToAnyPublisher()
            }
            .eraseToAnyPublisher()
    }
    
    public func removeFromFavorites(movieId: String) -> AnyPublisher<Bool, DataError> {
        return movieService.removeFromFavorites(movieId: movieId)
            .map { response in
                return response.success
            }
            .flatMap { [weak self] success -> AnyPublisher<Bool, DataError> in
                guard let self = self else {
                    return Just(success).setFailureType(to: DataError.self).eraseToAnyPublisher()
                }
                
                return self.clearCache(key: CacheKeys.favoriteMovies)
                    .map { _ in success }
                    .catch { _ in Just(success) }
                    .eraseToAnyPublisher()
            }
            .eraseToAnyPublisher()
    }
    
    public func getFavoriteMovies() -> AnyPublisher<[Movie], DataError> {
        return fetchMoviesWithCache(
            serviceCall: { [weak self] in
                self?.movieService.getFavoriteMovies(page: 1, language: nil, sortBy: "created_at.desc") ?? 
                Fail(error: DataError.storage("Repository deallocated")).eraseToAnyPublisher()
            },
            cacheKey: CacheKeys.favoriteMovies,
            cacheDuration: 60
        )
    }
    
    public func isFavorite(movieId: String) -> AnyPublisher<Bool, DataError> {
        return getFavoriteMovies()
            .map { favoriteMovies in
                return favoriteMovies.contains { $0.movieId == movieId }
            }
            .eraseToAnyPublisher()
    }
    
    // MARK: - Private Helper Methods
    
    private func fetchMoviesWithCache(
        serviceCall: @escaping () -> AnyPublisher<MovieListResponse, DataError>,
        cacheKey: String,
        cacheDuration: TimeInterval? = nil
    ) -> AnyPublisher<[Movie], DataError> {
        
        let duration = cacheDuration ?? cacheExpirationTime
        
        return getCachedMovies(cacheKey: cacheKey, maxAge: duration)
            .catch { [weak self] _ -> AnyPublisher<[Movie], DataError> in
                guard let self = self else {
                    return Fail(error: DataError.storage("Repository deallocated"))
                        .eraseToAnyPublisher()
                }
                
                return serviceCall()
                    .map { response in
                        return MovieMapper.mapResponseArrayToDomain(response.data!.movies)
                    }
                    .flatMap { movies in
                        return self.cacheMovies(movies, cacheKey: cacheKey)
                            .map { _ in movies }
                            .catch { _ in Just(movies) }
                            .eraseToAnyPublisher()
                    }
                    .eraseToAnyPublisher()
            }
            .eraseToAnyPublisher()
    }
    
    // MARK: - Cache Management
    
    private func cacheMovies(_ movies: [Movie], cacheKey: String) -> AnyPublisher<Void, DataError> {
        let cacheData = CachedMovies(movies: movies, timestamp: Date())
        return localStorage.save(cacheData, forKey: cacheKey)
    }
    
    private func getCachedMovies(cacheKey: String, maxAge: TimeInterval) -> AnyPublisher<[Movie], DataError> {
        return localStorage.retrieve(CachedMovies.self, forKey: cacheKey)
            .tryMap { cachedData in
                guard let cachedData = cachedData else {
                    throw DataError.storage("No cached data found")
                }
                
                let age = Date().timeIntervalSince(cachedData.timestamp)
                if age > maxAge {
                    throw DataError.storage("Cache expired")
                }
                
                return cachedData.movies
            }
            .mapError { error in
                if let dataError = error as? DataError {
                    return dataError
                }
                return DataError.storage(error.localizedDescription)
            }
            .eraseToAnyPublisher()
    }
    
    private func cacheMovieDetails(_ movieDetails: MovieDetails, cacheKey: String) -> AnyPublisher<Void, DataError> {
        let cacheData = CachedMovieDetails(movieDetails: movieDetails, timestamp: Date())
        return localStorage.save(cacheData, forKey: cacheKey)
    }
    
    private func getCachedMovieDetails(cacheKey: String) -> AnyPublisher<MovieDetails, DataError> {
        return localStorage.retrieve(CachedMovieDetails.self, forKey: cacheKey)
            .tryMap { cachedData in
                guard let cachedData = cachedData else {
                    throw DataError.storage("No cached data found")
                }
                
                let age = Date().timeIntervalSince(cachedData.timestamp)
                if age > self.cacheExpirationTime {
                    throw DataError.storage("Cache expired")
                }
                
                return cachedData.movieDetails
            }
            .mapError { error in
                if let dataError = error as? DataError {
                    return dataError
                }
                return DataError.storage(error.localizedDescription)
            }
            .eraseToAnyPublisher()
    }
    
    private func cacheMoviesByGenre(_ moviesByGenre: [MovieListByGenre], cacheKey: String) -> AnyPublisher<Void, DataError> {
        let cacheData = CachedMoviesByGenre(moviesByGenre: moviesByGenre, timestamp: Date())
        return localStorage.save(cacheData, forKey: cacheKey)
    }
    
    private func getCachedMoviesByGenre(cacheKey: String) -> AnyPublisher<[MovieListByGenre], DataError> {
        return localStorage.retrieve(CachedMoviesByGenre.self, forKey: cacheKey)
            .tryMap { cachedData in
                guard let cachedData = cachedData else {
                    throw DataError.storage("No cached data found")
                }
                
                let age = Date().timeIntervalSince(cachedData.timestamp)
                if age > self.cacheExpirationTime {
                    throw DataError.storage("Cache expired")
                }
                
                return cachedData.moviesByGenre
            }
            .mapError { error in
                if let dataError = error as? DataError {
                    return dataError
                }
                return DataError.storage(error.localizedDescription)
            }
            .eraseToAnyPublisher()
    }
    
    private func clearCache(key: String) -> AnyPublisher<Bool, DataError> {
        return localStorage.delete(forKey: key)
    }
}

// MARK: - Cache Data Models

private struct CachedMovies: Codable {
    let movies: [Movie]
    let timestamp: Date
}

private struct CachedMovieDetails: Codable {
    let movieDetails: MovieDetails
    let timestamp: Date
}

private struct CachedMoviesByGenre: Codable {
    let moviesByGenre: [MovieListByGenre]
    let timestamp: Date
}