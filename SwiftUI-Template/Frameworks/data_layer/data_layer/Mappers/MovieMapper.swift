//
//  MovieMapper.swift
//  Data
//
//  Created by Shahriar Rahman Shaon on 28/8/25.
//

import Foundation
import domain_layer

/// Mapper for converting movie response models to domain models
public struct MovieMapper {
    
    // MARK: - Movie Response to Domain
    
    /// Map MovieResponse to Movie domain model
    /// - Parameter response: MovieResponse from API
    /// - Returns: Movie domain model
    public static func mapResponseToDomain(_ response: MovieResponse) -> Movie {
        return Movie(
            movieId: response.id,
            title: response.title,
            year: response.releaseYear ?? 0,
            rating: response.rating ?? 0.0,
            poster: response.fullPosterURL ?? response.posterPath ?? "",
            genres: mapGenreResponsesToDomain(response.genres ?? []),
            shortDescription: response.shortDescription ?? response.overview
        )
    }
    
    /// Map MovieDetailsData to MovieDetails domain model
    /// - Parameter response: MovieDetailsData from API
    /// - Returns: MovieDetails domain model
    public static func mapDetailsResponseToDomain(_ response: MovieDetailsData) -> MovieDetails {
        return MovieDetails(
            movieId: response.id,
            title: response.title,
            fullDescription: response.overview,
            imageUrl: response.fullPosterURL ?? response.posterPath ?? "",
            rating: response.rating ?? 0.0,
            genres: mapGenreResponsesToDomain(response.genres ?? []),
            releaseYear: response.releaseYear ?? 0,
            duration: response.runtime,
            director: response.director?.name,
            cast: response.mainCast.map { $0.name },
            language: response.originalLanguage,
            country: response.productionCountries?.first?.name,
            budget: response.budget,
            boxOffice: response.revenue,
            imdbId: response.imdbId,
            tmdbId: response.tmdbId
        )
    }
    
    /// Map array of MovieResponse to array of Movie domain models
    /// - Parameter responses: Array of MovieResponse
    /// - Returns: Array of Movie domain models
    public static func mapResponseArrayToDomain(_ responses: [MovieResponse]) -> [Movie] {
        return responses.map { mapResponseToDomain($0) }
    }
    
    /// Map MoviesByGenreResponse to MovieListByGenre domain models
    /// - Parameter response: MoviesByGenreResponse from API
    /// - Returns: Array of MovieListByGenre domain models
    public static func mapGenreMoviesResponseToDomain(_ response: MoviesByGenreResponse) -> [MovieListByGenre] {
        guard let data = response.data else { return [] }
        
        return data.compactMap { genreData in
            guard let genre = GenreMapper.mapResponseToDomain(genreData.genre) else { return nil }
            let movies = mapResponseArrayToDomain(genreData.movies)
            return MovieListByGenre(genre: genre, movies: movies)
        }
    }
    
    // MARK: - Private Helper Methods
    
    /// Map array of GenreResponse to array of Genre domain models
    /// - Parameter responses: Array of GenreResponse
    /// - Returns: Array of Genre domain models
    private static func mapGenreResponsesToDomain(_ responses: [GenreResponse]) -> [Genre] {
        return responses.compactMap { GenreMapper.mapResponseToDomain($0) }
    }
}

// MARK: - Extensions for Response Models
extension MovieResponse {
    /// Convert to domain Movie model
    public func toDomainModel() -> Movie {
        return MovieMapper.mapResponseToDomain(self)
    }
}

extension MovieDetailsData {
    /// Convert to domain MovieDetails model
    public func toDomainModel() -> MovieDetails {
        return MovieMapper.mapDetailsResponseToDomain(self)
    }
}

extension Array where Element == MovieResponse {
    /// Convert array to domain Movie models
    public func toDomainModels() -> [Movie] {
        return MovieMapper.mapResponseArrayToDomain(self)
    }
}

extension MoviesByGenreResponse {
    /// Convert to domain MovieListByGenre models
    public func toDomainModels() -> [MovieListByGenre] {
        return MovieMapper.mapGenreMoviesResponseToDomain(self)
    }
}
