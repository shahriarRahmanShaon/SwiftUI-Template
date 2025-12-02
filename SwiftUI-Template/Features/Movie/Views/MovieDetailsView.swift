//
//  MovieDetailsView.swift
//  SwiftUI-Template
//
//  Created by Shahriar Rahman Shaon on 28/8/25.
//

import SwiftUI
import Data
import Domain

struct MovieDetailsView: View {
    @EnvironmentObject var dataEnvironment: DataEnvironment
    @StateObject private var viewModel: MovieViewModel
    let arguments: MovieArgument?
    
    init(arguments: MovieArgument?) {
        self.arguments = arguments
        self._viewModel = StateObject(wrappedValue: MovieViewModel(dataEnvironment: DataEnvironment(), arguments: arguments))
    }
    
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                Text("Movie Details")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                
                if viewModel.hasMovieData {
                    VStack(alignment: .leading, spacing: 16) {
                        if let title = viewModel.movieTitle {
                            DetailRow(title: "Title", value: title)
                        }
                        
                        if let id = viewModel.movieId {
                            DetailRow(title: "ID", value: id)
                        }
                        
                        if let genre = viewModel.genre {
                            DetailRow(title: "Genre", value: genre)
                        }
                        
                        DetailRow(title: "Rating", value: "⭐ \(viewModel.formattedRating)")
                    }
                    .padding()
                    .background(Color(.systemGray6))
                    .cornerRadius(12)
                } else {
                    Text("No movie data provided")
                        .foregroundColor(.secondary)
                        .font(.body)
                }
                
                Button("Go Back") {
                    viewModel.navigateBack()
                }
                .buttonStyle(.bordered)
            }
            .padding()
        }
        .navigationTitle(viewModel.movieTitle ?? "Movie Details")
        .navigationBarTitleDisplayMode(.large)
        .onAppear {
            viewModel.dataEnvironment = dataEnvironment
        }
    }
}

struct DetailRow: View {
    let title: String
    let value: String
    
    var body: some View {
        HStack {
            Text(title)
                .font(.headline)
                .foregroundColor(.primary)
            
            Spacer()
            
            Text(value)
                .font(.body)
                .foregroundColor(.secondary)
        }
    }
}
