//
//  MovieDetailsResponse.swift
//  Data
//
//  Created by Shahriar Rahman Shaon on 28/8/25.
//

import Foundation

// MARK: - MovieDetailsResponse
/// Response model for movie details endpoint
public struct MovieDetailsResponse: Codable {
    public let success: Bool
    public let message: String?
    public let data: MovieDetailsData?
    public let errors: [String]?
    
    public init(
        success: Bool,
        message: String? = nil,
        data: MovieDetailsData? = nil,
        errors: [String]? = nil
    ) {
        self.success = success
        self.message = message
        self.data = data
        self.errors = errors
    }
}

// MARK: - MovieDetailsData
/// Detailed movie information
public struct MovieDetailsData: Codable {
    public let id: String
    public let imdbId: String?
    public let tmdbId: String?
    public let title: String
    public let originalTitle: String?
    public let tagline: String?
    public let overview: String
    public let releaseDate: String?
    public let year: Int?
    public let runtime: Int? // in minutes
    public let status: String? // Released, Post Production, etc.
    public let rating: Double?
    public let voteCount: Int?
    public let popularity: Double?
    public let budget: Double?
    public let revenue: Double?
    public let posterPath: String?
    public let backdropPath: String?
    public let homepage: String?
    public let adult: Bool?
    public let video: Bool?
    public let originalLanguage: String?
    
    // Related data
    public let genres: [GenreResponse]?
    public let productionCompanies: [ProductionCompanyResponse]?
    public let productionCountries: [CountryResponse]?
    public let spokenLanguages: [LanguageResponse]?
    public let cast: [CastMemberResponse]?
    public let crew: [CrewMemberResponse]?
    public let videos: [VideoResponse]?
    public let images: MovieImagesResponse?
    public let similar: [MovieResponse]?
    public let recommendations: [MovieResponse]?
    public let reviews: [ReviewResponse]?
    
    public init(
        id: String,
        imdbId: String? = nil,
        tmdbId: String? = nil,
        title: String,
        originalTitle: String? = nil,
        tagline: String? = nil,
        overview: String,
        releaseDate: String? = nil,
        year: Int? = nil,
        runtime: Int? = nil,
        status: String? = nil,
        rating: Double? = nil,
        voteCount: Int? = nil,
        popularity: Double? = nil,
        budget: Double? = nil,
        revenue: Double? = nil,
        posterPath: String? = nil,
        backdropPath: String? = nil,
        homepage: String? = nil,
        adult: Bool? = nil,
        video: Bool? = nil,
        originalLanguage: String? = nil,
        genres: [GenreResponse]? = nil,
        productionCompanies: [ProductionCompanyResponse]? = nil,
        productionCountries: [CountryResponse]? = nil,
        spokenLanguages: [LanguageResponse]? = nil,
        cast: [CastMemberResponse]? = nil,
        crew: [CrewMemberResponse]? = nil,
        videos: [VideoResponse]? = nil,
        images: MovieImagesResponse? = nil,
        similar: [MovieResponse]? = nil,
        recommendations: [MovieResponse]? = nil,
        reviews: [ReviewResponse]? = nil
    ) {
        self.id = id
        self.imdbId = imdbId
        self.tmdbId = tmdbId
        self.title = title
        self.originalTitle = originalTitle
        self.tagline = tagline
        self.overview = overview
        self.releaseDate = releaseDate
        self.year = year
        self.runtime = runtime
        self.status = status
        self.rating = rating
        self.voteCount = voteCount
        self.popularity = popularity
        self.budget = budget
        self.revenue = revenue
        self.posterPath = posterPath
        self.backdropPath = backdropPath
        self.homepage = homepage
        self.adult = adult
        self.video = video
        self.originalLanguage = originalLanguage
        self.genres = genres
        self.productionCompanies = productionCompanies
        self.productionCountries = productionCountries
        self.spokenLanguages = spokenLanguages
        self.cast = cast
        self.crew = crew
        self.videos = videos
        self.images = images
        self.similar = similar
        self.recommendations = recommendations
        self.reviews = reviews
    }
    
    // MARK: - Computed Properties
    
    public var fullPosterURL: String? {
        guard let posterPath = posterPath else { return nil }
        return "https://image.tmdb.org/t/p/w500\(posterPath)"
    }
    
    public var fullBackdropURL: String? {
        guard let backdropPath = backdropPath else { return nil }
        return "https://image.tmdb.org/t/p/w1280\(backdropPath)"
    }
    
    public var releaseYear: Int? {
        if let year = year {
            return year
        }
        
        guard let releaseDate = releaseDate else { return nil }
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter.date(from: releaseDate).map { Calendar.current.component(.year, from: $0) }
    }
    
    public var formattedRating: String? {
        guard let rating = rating else { return nil }
        return String(format: "%.1f", rating)
    }
    
    public var formattedRuntime: String? {
        guard let runtime = runtime else { return nil }
        let hours = runtime / 60
        let minutes = runtime % 60
        
        if hours > 0 {
            return minutes > 0 ? "\(hours)h \(minutes)m" : "\(hours)h"
        } else {
            return "\(minutes)m"
        }
    }
    
    public var formattedBudget: String? {
        guard let budget = budget else { return nil }
        return formatCurrency(budget)
    }
    
    public var formattedRevenue: String? {
        guard let revenue = revenue else { return nil }
        return formatCurrency(revenue)
    }
    
    public var director: CrewMemberResponse? {
        return crew?.first { $0.job?.lowercased() == "director" }
    }
    
    public var mainCast: [CastMemberResponse] {
        return Array((cast ?? []).prefix(10))
    }
    
    public var trailerVideo: VideoResponse? {
        return videos?.first { video in
            video.type?.lowercased() == "trailer" && video.site?.lowercased() == "youtube"
        }
    }
    
    public var wasProfitable: Bool? {
        guard let budget = budget, let revenue = revenue, budget > 0 else { return nil }
        return revenue > budget
    }
    
    public var profitLoss: Double? {
        guard let budget = budget, let revenue = revenue else { return nil }
        return revenue - budget
    }
    
    // MARK: - Private Methods
    
    private func formatCurrency(_ amount: Double) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "USD"
        formatter.maximumFractionDigits = 0
        
        if amount >= 1_000_000_000 {
            formatter.multiplier = 0.000000001
            return (formatter.string(from: NSNumber(value: amount)) ?? "$0") + "B"
        } else if amount >= 1_000_000 {
            formatter.multiplier = 0.000001
            return (formatter.string(from: NSNumber(value: amount)) ?? "$0") + "M"
        } else {
            return formatter.string(from: NSNumber(value: amount)) ?? "$0"
        }
    }
}

// MARK: - ProductionCompanyResponse
/// Production company response model
public struct ProductionCompanyResponse: Codable {
    public let id: Int
    public let name: String
    public let logoPath: String?
    public let originCountry: String?
    
    private enum CodingKeys: String, CodingKey {
        case id, name
        case logoPath = "logo_path"
        case originCountry = "origin_country"
    }
    
    public init(id: Int, name: String, logoPath: String? = nil, originCountry: String? = nil) {
        self.id = id
        self.name = name
        self.logoPath = logoPath
        self.originCountry = originCountry
    }
    
    public var fullLogoURL: String? {
        guard let logoPath = logoPath else { return nil }
        return "https://image.tmdb.org/t/p/w200\(logoPath)"
    }
}

// MARK: - CastMemberResponse
/// Cast member response model
public struct CastMemberResponse: Codable {
    public let id: Int
    public let name: String
    public let character: String?
    public let order: Int?
    public let profilePath: String?
    public let adult: Bool?
    public let gender: Int?
    public let knownForDepartment: String?
    public let originalName: String?
    public let popularity: Double?
    public let castId: Int?
    public let creditId: String?
    
    private enum CodingKeys: String, CodingKey {
        case id, name, character, order, adult, gender, popularity
        case profilePath = "profile_path"
        case knownForDepartment = "known_for_department"
        case originalName = "original_name"
        case castId = "cast_id"
        case creditId = "credit_id"
    }
    
    public init(
        id: Int,
        name: String,
        character: String? = nil,
        order: Int? = nil,
        profilePath: String? = nil,
        adult: Bool? = nil,
        gender: Int? = nil,
        knownForDepartment: String? = nil,
        originalName: String? = nil,
        popularity: Double? = nil,
        castId: Int? = nil,
        creditId: String? = nil
    ) {
        self.id = id
        self.name = name
        self.character = character
        self.order = order
        self.profilePath = profilePath
        self.adult = adult
        self.gender = gender
        self.knownForDepartment = knownForDepartment
        self.originalName = originalName
        self.popularity = popularity
        self.castId = castId
        self.creditId = creditId
    }
    
    public var fullProfileURL: String? {
        guard let profilePath = profilePath else { return nil }
        return "https://image.tmdb.org/t/p/w200\(profilePath)"
    }
}

// MARK: - CrewMemberResponse
/// Crew member response model
public struct CrewMemberResponse: Codable {
    public let id: Int
    public let name: String
    public let job: String?
    public let department: String?
    public let profilePath: String?
    public let adult: Bool?
    public let gender: Int?
    public let knownForDepartment: String?
    public let originalName: String?
    public let popularity: Double?
    public let creditId: String?
    
    private enum CodingKeys: String, CodingKey {
        case id, name, job, department, adult, gender, popularity
        case profilePath = "profile_path"
        case knownForDepartment = "known_for_department"
        case originalName = "original_name"
        case creditId = "credit_id"
    }
    
    public init(
        id: Int,
        name: String,
        job: String? = nil,
        department: String? = nil,
        profilePath: String? = nil,
        adult: Bool? = nil,
        gender: Int? = nil,
        knownForDepartment: String? = nil,
        originalName: String? = nil,
        popularity: Double? = nil,
        creditId: String? = nil
    ) {
        self.id = id
        self.name = name
        self.job = job
        self.department = department
        self.profilePath = profilePath
        self.adult = adult
        self.gender = gender
        self.knownForDepartment = knownForDepartment
        self.originalName = originalName
        self.popularity = popularity
        self.creditId = creditId
    }
    
    public var fullProfileURL: String? {
        guard let profilePath = profilePath else { return nil }
        return "https://image.tmdb.org/t/p/w200\(profilePath)"
    }
}

// MARK: - VideoResponse
/// Video response model (trailers, teasers, etc.)
public struct VideoResponse: Codable {
    public let id: String
    public let key: String
    public let name: String
    public let site: String?
    public let type: String?
    public let size: Int?
    public let official: Bool?
    public let publishedAt: String?
    
    private enum CodingKeys: String, CodingKey {
        case id, key, name, site, type, size, official
        case publishedAt = "published_at"
    }
    
    public init(
        id: String,
        key: String,
        name: String,
        site: String? = nil,
        type: String? = nil,
        size: Int? = nil,
        official: Bool? = nil,
        publishedAt: String? = nil
    ) {
        self.id = id
        self.key = key
        self.name = name
        self.site = site
        self.type = type
        self.size = size
        self.official = official
        self.publishedAt = publishedAt
    }
    
    public var youTubeURL: String? {
        guard site?.lowercased() == "youtube" else { return nil }
        return "https://www.youtube.com/watch?v=\(key)"
    }
    
    public var youTubeThumbnailURL: String? {
        guard site?.lowercased() == "youtube" else { return nil }
        return "https://img.youtube.com/vi/\(key)/hqdefault.jpg"
    }
}

// MARK: - MovieImagesResponse
/// Movie images response model
public struct MovieImagesResponse: Codable {
    public let backdrops: [ImageResponse]?
    public let posters: [ImageResponse]?
    public let logos: [ImageResponse]?
    
    public init(backdrops: [ImageResponse]? = nil, posters: [ImageResponse]? = nil, logos: [ImageResponse]? = nil) {
        self.backdrops = backdrops
        self.posters = posters
        self.logos = logos
    }
}

// MARK: - ImageResponse
/// Individual image response model
public struct ImageResponse: Codable {
    public let aspectRatio: Double?
    public let height: Int?
    public let width: Int?
    public let filePath: String
    public let voteAverage: Double?
    public let voteCount: Int?
    public let iso6391: String?
    
    private enum CodingKeys: String, CodingKey {
        case height, width, voteCount
        case aspectRatio = "aspect_ratio"
        case filePath = "file_path"
        case voteAverage = "vote_average"
        case iso6391 = "iso_639_1"
    }
    
    public init(
        aspectRatio: Double? = nil,
        height: Int? = nil,
        width: Int? = nil,
        filePath: String,
        voteAverage: Double? = nil,
        voteCount: Int? = nil,
        iso6391: String? = nil
    ) {
        self.aspectRatio = aspectRatio
        self.height = height
        self.width = width
        self.filePath = filePath
        self.voteAverage = voteAverage
        self.voteCount = voteCount
        self.iso6391 = iso6391
    }
    
    public var fullImageURL: String {
        return "https://image.tmdb.org/t/p/original\(filePath)"
    }
}

// MARK: - ReviewResponse
/// Movie review response model
public struct ReviewResponse: Codable {
    public let id: String
    public let author: String
    public let authorDetails: AuthorDetailsResponse?
    public let content: String
    public let createdAt: String?
    public let updatedAt: String?
    public let url: String?
    
    private enum CodingKeys: String, CodingKey {
        case id, author, content, url
        case authorDetails = "author_details"
        case createdAt = "created_at"
        case updatedAt = "updated_at"
    }
    
    public init(
        id: String,
        author: String,
        authorDetails: AuthorDetailsResponse? = nil,
        content: String,
        createdAt: String? = nil,
        updatedAt: String? = nil,
        url: String? = nil
    ) {
        self.id = id
        self.author = author
        self.authorDetails = authorDetails
        self.content = content
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.url = url
    }
}

// MARK: - AuthorDetailsResponse
/// Review author details response model
public struct AuthorDetailsResponse: Codable {
    public let name: String?
    public let username: String?
    public let avatarPath: String?
    public let rating: Double?
    
    private enum CodingKeys: String, CodingKey {
        case name, username, rating
        case avatarPath = "avatar_path"
    }
    
    public init(name: String? = nil, username: String? = nil, avatarPath: String? = nil, rating: Double? = nil) {
        self.name = name
        self.username = username
        self.avatarPath = avatarPath
        self.rating = rating
    }
    
    public var fullAvatarURL: String? {
        guard let avatarPath = avatarPath else { return nil }
        return "https://image.tmdb.org/t/p/w200\(avatarPath)"
    }
}
