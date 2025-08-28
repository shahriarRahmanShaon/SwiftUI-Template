//
//  SwiftUI_TemplateApp.swift
//  SwiftUI-Template
//
//  Created by Shahriar Rahman Shaon on 28/8/25.
//

import SwiftUI
import Data
import Domain

@main
struct SwiftUI_TemplateApp: App {
    
    // MARK: - Dependencies
    
    /// Data environment containing all repositories and navigation
    @StateObject private var dataEnvironment = DataEnvironment()
    
    // MARK: - App Lifecycle
    
    var body: some Scene {
        WindowGroup {
            // Use the router's root view which integrates navigation and DI
            dataEnvironment.router.createRootView()
                .task {
                    // Initialize dependencies when app starts
                    await setupDependencies()
                }
        }
    }
    
    // MARK: - Private Methods
    
    /// Setup all dependencies when the app starts
    private func setupDependencies() async {
        // Register all dependencies
        DataModule.registerDependencies()
        
        // Refresh repositories in DataEnvironment
        await MainActor.run {
            dataEnvironment.refreshRepositories()
        }
        
        Logger.info("SwiftUI_TemplateApp dependencies initialized")
    }
}
