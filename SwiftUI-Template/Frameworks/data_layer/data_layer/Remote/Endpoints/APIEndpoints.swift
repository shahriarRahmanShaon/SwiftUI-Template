//
//  APIEndpoints.swift
//  Data
//
//  Created by Shahriar Rahman Shaon on 28/8/25.
//

import Foundation

/// API endpoints configuration
public struct APIEndpoints {
    
    // MARK: - Base Configuration
    public static let baseURL: String = {
        guard let infoPlist = Bundle.main.infoDictionary else {
            Logger.warning("Could not find Info.plist")
            return defaultBaseURL
        }
        
        // Try to get from Info.plist first
        if let baseURL = infoPlist["API_BASE_URL"] as? String, !baseURL.isEmpty {
            return baseURL
        }
        
        return defaultBaseURL
    }()
    
    private static let defaultBaseURL: String = {
        #if DEBUG
        return "https://api-dev.example.com"
        #elseif STAGING
        return "https://api-staging.example.com"
        #else
        return "https://api.example.com"
        #endif
    }()
    
    // MARK: - Authentication Endpoints
    public enum Auth {
        public static let login = "/auth/login"
        public static let register = "/auth/register"
        public static let logout = "/auth/logout"
        public static let refresh = "/auth/refresh"
        public static let profile = "/auth/profile"
        public static let changePassword = "/auth/change-password"
        public static let forgotPassword = "/auth/forgot-password"
        public static let resetPassword = "/auth/reset-password"
        public static let verifyEmail = "/auth/verify-email"
        public static let resendVerification = "/auth/resend-verification"
    }
    
    // MARK: - Movie Endpoints
    public enum Movies {
        public static let popular = "/movies/popular"
        public static let trending = "/movies/trending"
        public static let topRated = "/movies/top-rated"
        public static let upcoming = "/movies/upcoming"
        public static let nowPlaying = "/movies/now-playing"
        public static let search = "/movies/search"
        public static let byGenre = "/movies/genre"
        public static let byGenreGrouped = "/movies/by-genre"
        public static let favorites = "/movies/favorites"
        
        public static func details(_ movieId: String) -> String {
            return "/movies/\(movieId)"
        }
        
        public static func recommendations(_ movieId: String) -> String {
            return "/movies/\(movieId)/recommendations"
        }
        
        public static func similar(_ movieId: String) -> String {
            return "/movies/\(movieId)/similar"
        }
        
        public static func videos(_ movieId: String) -> String {
            return "/movies/\(movieId)/videos"
        }
        
        public static func images(_ movieId: String) -> String {
            return "/movies/\(movieId)/images"
        }
        
        public static func reviews(_ movieId: String) -> String {
            return "/movies/\(movieId)/reviews"
        }
        
        public static func credits(_ movieId: String) -> String {
            return "/movies/\(movieId)/credits"
        }
    }
    
    // MARK: - Genre Endpoints
    public enum Genres {
        public static let list = "/genres"
        public static let movies = "/genres/movies"
        
        public static func byId(_ genreId: Int) -> String {
            return "/genres/\(genreId)"
        }
    }
    
    // MARK: - User Endpoints
    public enum User {
        public static let profile = "/user/profile"
        public static let preferences = "/user/preferences"
        public static let favorites = "/user/favorites"
        public static let watchlist = "/user/watchlist"
        public static let ratings = "/user/ratings"
        public static let reviews = "/user/reviews"
        public static let history = "/user/history"
        
        public static func addToFavorites(_ movieId: String) -> String {
            return "/user/favorites/\(movieId)"
        }
        
        public static func removeFromFavorites(_ movieId: String) -> String {
            return "/user/favorites/\(movieId)"
        }
        
        public static func addToWatchlist(_ movieId: String) -> String {
            return "/user/watchlist/\(movieId)"
        }
        
        public static func removeFromWatchlist(_ movieId: String) -> String {
            return "/user/watchlist/\(movieId)"
        }
        
        public static func rateMovie(_ movieId: String) -> String {
            return "/user/ratings/\(movieId)"
        }
    }
    
    // MARK: - Search Endpoints
    public enum Search {
        public static let movies = "/search/movies"
        public static let people = "/search/people"
        public static let companies = "/search/companies"
        public static let collections = "/search/collections"
        public static let keywords = "/search/keywords"
        public static let multi = "/search/multi"
    }
    
    // MARK: - Configuration Endpoints
    public enum Configuration {
        public static let api = "/configuration"
        public static let countries = "/configuration/countries"
        public static let languages = "/configuration/languages"
        public static let timezones = "/configuration/timezones"
    }
    
    // MARK: - Helper Methods
    
    /// Build full URL from endpoint
    /// - Parameter endpoint: The endpoint path
    /// - Returns: Full URL string
    public static func fullURL(for endpoint: String) -> String {
        let cleanEndpoint = endpoint.hasPrefix("/") ? String(endpoint.dropFirst()) : endpoint
        return "\(baseURL)/\(cleanEndpoint)"
    }
    
    /// Build URL with query parameters
    /// - Parameters:
    ///   - endpoint: The endpoint path
    ///   - parameters: Query parameters
    /// - Returns: Full URL with parameters
    public static func urlWithParameters(endpoint: String, parameters: [String: Any]) -> String? {
        guard var urlComponents = URLComponents(string: fullURL(for: endpoint)) else {
            return nil
        }
        
        if !parameters.isEmpty {
            urlComponents.queryItems = parameters.compactMap { key, value in
                URLQueryItem(name: key, value: String(describing: value))
            }
        }
        
        return urlComponents.url?.absoluteString
    }
}

// MARK: - API Versions
extension APIEndpoints {
    public enum Version {
        case v1
        case v2
        case v3
        
        public var path: String {
            switch self {
            case .v1:
                return "/v1"
            case .v2:
                return "/v2"
            case .v3:
                return "/v3"
            }
        }
    }
    
    /// Get versioned endpoint
    /// - Parameters:
    ///   - endpoint: Base endpoint
    ///   - version: API version
    /// - Returns: Versioned endpoint
    public static func versioned(_ endpoint: String, version: Version) -> String {
        return "\(version.path)\(endpoint)"
    }
}

// MARK: - HTTP Methods
extension APIEndpoints {
    public enum HTTPMethod: String {
        case GET = "GET"
        case POST = "POST"
        case PUT = "PUT"
        case DELETE = "DELETE"
        case PATCH = "PATCH"
        case HEAD = "HEAD"
        case OPTIONS = "OPTIONS"
    }
}

// MARK: - Common Parameters
extension APIEndpoints {
    public struct CommonParameters {
        public static let page = "page"
        public static let limit = "limit"
        public static let query = "query"
        public static let language = "language"
        public static let region = "region"
        public static let sortBy = "sort_by"
        public static let orderBy = "order_by"
        public static let includeAdult = "include_adult"
        public static let includeVideo = "include_video"
        public static let primaryReleaseYear = "primary_release_year"
        public static let year = "year"
        public static let genre = "genre"
        public static let genreIds = "with_genres"
        public static let withoutGenres = "without_genres"
        public static let minRating = "vote_average.gte"
        public static let maxRating = "vote_average.lte"
        public static let minVotes = "vote_count.gte"
        public static let releaseDateGte = "release_date.gte"
        public static let releaseDateLte = "release_date.lte"
    }
}

// MARK: - Response Status Codes
extension APIEndpoints {
    public struct StatusCodes {
        public static let success = 200
        public static let created = 201
        public static let accepted = 202
        public static let noContent = 204
        public static let badRequest = 400
        public static let unauthorized = 401
        public static let forbidden = 403
        public static let notFound = 404
        public static let methodNotAllowed = 405
        public static let conflict = 409
        public static let unprocessableEntity = 422
        public static let tooManyRequests = 429
        public static let internalServerError = 500
        public static let badGateway = 502
        public static let serviceUnavailable = 503
        public static let gatewayTimeout = 504
    }
}
