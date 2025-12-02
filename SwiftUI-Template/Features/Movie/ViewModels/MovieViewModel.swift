//
//  MovieViewModel.swift
//  SwiftUI-Template
//
//  Created by Shahriar Rahman Shaon on 28/8/25.
//

import SwiftUI
import Combine
import Data
import Domain

@MainActor
public class MovieViewModel: ObservableObject {
    
    // MARK: - Published Properties
    @Published public var isLoading = false
    @Published public var errorMessage: String?
    @Published public var movies: [MovieItem] = []
    
    // Movie details properties
    @Published public var movieId: String?
    @Published public var movieTitle: String?
    @Published public var genre: String?
    @Published public var rating: Double?
    @Published public var listType: MovieArgument.MovieListType?
    
    // MARK: - Dependencies
    public var dataEnvironment: DataEnvironment
    private var cancellables = Set<AnyCancellable>()
    
    // MARK: - Initialization
    public init(dataEnvironment: DataEnvironment, arguments: MovieArgument? = nil) {
        self.dataEnvironment = dataEnvironment
        
        if let args = arguments {
            self.movieId = args.movieId
            self.movieTitle = args.movieTitle
            self.genre = args.genre
            self.rating = args.rating
            self.listType = args.listType
        }
        
        loadMovies()
    }
    
    // MARK: - Public Methods
    
    /// Load movies list
    public func loadMovies() {
        isLoading = true
        errorMessage = nil
        
        // Simulate loading movies
        DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
            self.movies = [
                MovieItem(id: "1", title: "Avengers", genre: "Action", rating: 8.5),
                MovieItem(id: "2", title: "Inception", genre: "Sci-Fi", rating: 8.8),
                MovieItem(id: "3", title: "The Dark Knight", genre: "Action", rating: 9.0)
            ]
            self.isLoading = false
        }
    }
    
    /// Navigate to movie details
    public func navigateToMovieDetails(movie: MovieItem) {
        let movieArgs = MovieArgument(
            movieId: movie.id,
            movieTitle: movie.title,
            genre: movie.genre,
            rating: movie.rating
        )
        dataEnvironment.navigateTo(.movieDetails, arguments: movieArgs)
    }
    
    /// Navigate to movie details with specific ID
    public func navigateToMovieDetails(movieId: String, title: String) {
        let movieArgs = MovieArgument(
            movieId: movieId,
            movieTitle: title,
            genre: "Action",
            rating: 8.5
        )
        dataEnvironment.navigateTo(.movieDetails, arguments: movieArgs)
    }
    
    /// Navigate back
    public func navigateBack() {
        dataEnvironment.navigateBack()
    }
    
    /// Refresh movies
    public func refresh() {
        loadMovies()
    }
    
    // MARK: - Computed Properties
    
    public var displayTitle: String {
        if let title = movieTitle {
            return title
        }
        
        if let listType = listType {
            switch listType {
            case .popular:
                return "Popular Movies"
            case .topRated:
                return "Top Rated Movies"
            case .nowPlaying:
                return "Now Playing"
            case .favorites:
                return "My Favorites"
            }
        }
        
        return "Movies"
    }
    
    public var hasMovieData: Bool {
        return movieId != nil && movieTitle != nil
    }
    
    public var formattedRating: String {
        guard let rating = rating else { return "N/A" }
        return String(format: "%.1f", rating)
    }
}

// MARK: - Supporting Models

public struct MovieItem: Identifiable, Hashable {
    public let id: String
    public let title: String
    public let genre: String
    public let rating: Double
    
    public init(id: String, title: String, genre: String, rating: Double) {
        self.id = id
        self.title = title
        self.genre = genre
        self.rating = rating
    }
}
