//
//  ProfileArgument.swift
//  SwiftUI-Template
//
//  Created by Shahriar Rahman Shaon on 28/8/25.
//

import Foundation

/// Arguments for profile screens
public struct ProfileArgument: BaseArgument {
    public let userId: String?
    public let isCurrentUser: Bool
    public let editMode: Bool
    public let selectedTab: Int?
    
    public init(
        userId: String? = nil,
        isCurrentUser: Bool = true,
        editMode: Bool = false,
        selectedTab: Int? = nil
    ) {
        self.userId = userId
        self.isCurrentUser = isCurrentUser
        self.editMode = editMode
        self.selectedTab = selectedTab
    }
}
