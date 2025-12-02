//
//  HomeView.swift
//  SwiftUI-Template
//
//  Created by Shahriar Rahman Shaon on 28/8/25.
//

import SwiftUI
import Data
import Domain

struct HomeView: View {
    @EnvironmentObject var dataEnvironment: DataEnvironment
    @StateObject private var viewModel: HomeViewModel
    
    init() {
        self._viewModel = StateObject(wrappedValue: HomeViewModel(dataEnvironment: DataEnvironment()))
    }
    
    var body: some View {
        VStack(spacing: 24) {
            Text(viewModel.welcomeMessage)
                .font(.largeTitle)
                .fontWeight(.bold)
                .multilineTextAlignment(.center)
            
            if viewModel.isLoading {
                ProgressView()
            } else {
                VStack(spacing: 16) {
                    Button("View Movies") {
                        viewModel.navigateToMovies()
                    }
                    .buttonStyle(.borderedProminent)
                    
                    Button("My Favorites") {
                        viewModel.navigateToFavorites()
                    }
                    .buttonStyle(.bordered)
                    
                    Button("My Profile") {
                        viewModel.navigateToProfile()
                    }
                    .buttonStyle(.bordered)
                    
                    Button("Settings") {
                        viewModel.navigateToSettings()
                    }
                    .buttonStyle(.bordered)
                }
            }
            
            
            if let error = viewModel.errorMessage {
                Text(error)
                    .foregroundColor(.red)
                    .font(.caption)
            }
        }
        .padding()
        .navigationTitle("Home")
        .onAppear {
            $viewModel.dataEnvironment = dataEnvironment
        }
        .refreshable {
            viewModel.refresh()
        }
    }
}
