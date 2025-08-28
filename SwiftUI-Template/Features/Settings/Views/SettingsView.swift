//
//  SettingsView.swift
//  SwiftUI-Template
//
//  Created by Shahriar Rahman Shaon on 28/8/25.
//

import SwiftUI

struct SettingsView: View {
    var body: some View {
        VStack(spacing: 20) {
            Text("Settings")
                .font(.largeTitle)
                .fontWeight(.bold)
            
            Text("App settings and preferences")
                .foregroundColor(.secondary)
        }
        .navigationTitle("Settings")
    }
}
