//
//  AppEnums.swift
//  Domain
//
//  Created by Shahriar Rahman Shaon on 28/8/25.
//

import Foundation

// MARK: - Genre
public enum Genre: String, CaseIterable, Codable {
    case action = "action"
    case adventure = "adventure"
    case animation = "animation"
    case biography = "biography"
    case comedy = "comedy"
    case crime = "crime"
    case documentary = "documentary"
    case drama = "drama"
    case family = "family"
    case fantasy = "fantasy"
    case history = "history"
    case horror = "horror"
    case music = "music"
    case mystery = "mystery"
    case romance = "romance"
    case scienceFiction = "science_fiction"
    case sport = "sport"
    case thriller = "thriller"
    case war = "war"
    case western = "western"
    
    public var displayName: String {
        switch self {
        case .action:
            return "Action"
        case .adventure:
            return "Adventure"
        case .animation:
            return "Animation"
        case .biography:
            return "Biography"
        case .comedy:
            return "Comedy"
        case .crime:
            return "Crime"
        case .documentary:
            return "Documentary"
        case .drama:
            return "Drama"
        case .family:
            return "Family"
        case .fantasy:
            return "Fantasy"
        case .history:
            return "History"
        case .horror:
            return "Horror"
        case .music:
            return "Music"
        case .mystery:
            return "Mystery"
        case .romance:
            return "Romance"
        case .scienceFiction:
            return "Science Fiction"
        case .sport:
            return "Sport"
        case .thriller:
            return "Thriller"
        case .war:
            return "War"
        case .western:
            return "Western"
        }
    }
}

// MARK: - AppLanguage
public enum AppLanguage: String, CaseIterable, Codable {
    case english = "en"
    case spanish = "es"
    case french = "fr"
    case german = "de"
    case italian = "it"
    case portuguese = "pt"
    case russian = "ru"
    case japanese = "ja"
    case korean = "ko"
    case chinese = "zh"
    case arabic = "ar"
    case hindi = "hi"
    
    public var displayName: String {
        switch self {
        case .english:
            return "English"
        case .spanish:
            return "Español"
        case .french:
            return "Français"
        case .german:
            return "Deutsch"
        case .italian:
            return "Italiano"
        case .portuguese:
            return "Português"
        case .russian:
            return "Русский"
        case .japanese:
            return "日本語"
        case .korean:
            return "한국어"
        case .chinese:
            return "中文"
        case .arabic:
            return "العربية"
        case .hindi:
            return "हिन्दी"
        }
    }
    
    public var localeIdentifier: String {
        return rawValue
    }
}

// MARK: - AppThemeMode
public enum AppThemeMode: String, CaseIterable, Codable {
    case light = "light"
    case dark = "dark"
    case system = "system"
    
    public var displayName: String {
        switch self {
        case .light:
            return "Light"
        case .dark:
            return "Dark"
        case .system:
            return "System"
        }
    }
}

// MARK: - AppPlatform
public enum AppPlatform: String, CaseIterable, Codable {
    case iOS = "ios"
    case macOS = "macos"
    
    public var displayName: String {
        switch self {
        case .iOS:
            return "iOS"
        case .macOS:
            return "macOS"
        }
    }
    
    public static var current: AppPlatform {
        #if os(iOS)
        return .iOS
        #elseif os(macOS)
        return .macOS
        #else
        return .iOS
        #endif
    }
}
