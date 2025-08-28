//
//  SplashView.swift
//  SwiftUI-Template
//
//  Created by Shahriar Rahman Shaon on 28/8/25.
//

import SwiftUI
import Data
import Domain

struct SplashView: View {
    @EnvironmentObject var dataEnvironment: DataEnvironment
    
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "film")
                .font(.system(size: 60))
                .foregroundColor(.blue)
            
            Text("Movie App")
                .font(.largeTitle)
                .fontWeight(.bold)
            
            ProgressView()
        }
        .onAppear {
            // Navigate to home after a delay
            DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                dataEnvironment.router.replaceWith(.home)
            }
        }
    }
}
