//
//  MovieArgument.swift
//  SwiftUI-Template
//
//  Created by Shahriar Rahman Shaon on 28/8/25.
//

import Foundation

/// Arguments for movie-related screens
public struct MovieArgument: BaseArgument {
    public let movieId: String?
    public let movieTitle: String?
    public let genre: String?
    public let rating: Double?
    public let listType: MovieListType?
    
    public enum MovieListType: String, Codable {
        case popular = "popular"
        case topRated = "topRated"
        case nowPlaying = "nowPlaying"
        case favorites = "favorites"
    }
    
    public init(
        movieId: String? = nil,
        movieTitle: String? = nil,
        genre: String? = nil,
        rating: Double? = nil,
        listType: MovieListType? = nil
    ) {
        self.movieId = movieId
        self.movieTitle = movieTitle
        self.genre = genre
        self.rating = rating
        self.listType = listType
    }
}
