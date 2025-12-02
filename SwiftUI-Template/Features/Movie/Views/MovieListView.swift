//
//  MovieListView.swift
//  SwiftUI-Template
//
//  Created by Shahriar Rahman Shaon on 28/8/25.
//

import SwiftUI
import Data
import Domain

struct MovieListView: View {
    @EnvironmentObject var dataEnvironment: DataEnvironment
    @StateObject private var viewModel: MovieViewModel
    let arguments: MovieArgument?
    
    init(arguments: MovieArgument?) {
        self.arguments = arguments
        self._viewModel = StateObject(wrappedValue: MovieViewModel(dataEnvironment: DataEnvironment(), arguments: arguments))
    }
    
    var body: some View {
        VStack(spacing: 20) {
            if viewModel.isLoading {
                ProgressView("Loading movies...")
            } else {
                Text(viewModel.displayTitle)
                    .font(.largeTitle)
                    .fontWeight(.bold)
                
                if !viewModel.movies.isEmpty {
                    List(viewModel.movies) { movie in
                        VStack(alignment: .leading, spacing: 8) {
                            Text(movie.title)
                                .font(.headline)
                            
                            HStack {
                                Text(movie.genre)
                                    .foregroundColor(.secondary)
                                
                                Spacer()
                                
                                Text("⭐ \(String(format: "%.1f", movie.rating))")
                                    .foregroundColor(.orange)
                            }
                        }
                        .contentShape(Rectangle())
                        .onTapGesture {
                            viewModel.navigateToMovieDetails(movie: movie)
                        }
                    }
                } else {
                    Button("Load Sample Movie") {
                        viewModel.navigateToMovieDetails(movieId: "movie123", title: "Avengers")
                    }
                    .buttonStyle(.borderedProminent)
                }
            }
            
            if let error = viewModel.errorMessage {
                Text(error)
                    .foregroundColor(.red)
                    .font(.caption)
            }
        }
        .navigationTitle(viewModel.displayTitle)
        .onAppear {
            viewModel.dataEnvironment = dataEnvironment
        }
        .refreshable {
            viewModel.refresh()
        }
    }
}
