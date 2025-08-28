//
//  UserRequest.swift
//  Data
//
//  Created by Shahriar Rahman Shaon on 28/8/25.
//

import Foundation

// MARK: - User Profile Update Request
public struct UserProfileUpdateRequest: BaseRequest {
    public let personalInfo: PersonalInfo
    public let preferences: UserPreferences
    public let contactInfo: ContactInfo
    public let privacySettings: PrivacySettings?
    
    public init(
        personalInfo: PersonalInfo,
        preferences: UserPreferences,
        contactInfo: ContactInfo,
        privacySettings: PrivacySettings? = nil
    ) {
        self.personalInfo = personalInfo
        self.preferences = preferences
        self.contactInfo = contactInfo
        self.privacySettings = privacySettings
    }
    
    public struct PersonalInfo: Codable {
        public let firstName: String
        public let lastName: String
        public let dateOfBirth: String?
        public let gender: Gender?
        public let bio: String?
        public let profilePicture: String? // URL or base64
        
        public init(
            firstName: String,
            lastName: String,
            dateOfBirth: String? = nil,
            gender: Gender? = nil,
            bio: String? = nil,
            profilePicture: String? = nil
        ) {
            self.firstName = firstName
            self.lastName = lastName
            self.dateOfBirth = dateOfBirth
            self.gender = gender
            self.bio = bio
            self.profilePicture = profilePicture
        }
        
        public enum Gender: String, Codable {
            case male = "male"
            case female = "female"
            case other = "other"
            case preferNotToSay = "prefer_not_to_say"
        }
    }
    
    public struct UserPreferences: Codable {
        public let language: String
        public let theme: String
        public let notifications: NotificationSettings
        public let movieGenres: [String]
        public let contentRating: ContentRating
        
        public init(
            language: String,
            theme: String,
            notifications: NotificationSettings,
            movieGenres: [String],
            contentRating: ContentRating
        ) {
            self.language = language
            self.theme = theme
            self.notifications = notifications
            self.movieGenres = movieGenres
            self.contentRating = contentRating
        }
        
        public struct NotificationSettings: Codable {
            public let email: Bool
            public let push: Bool
            public let sms: Bool
            public let marketing: Bool
            
            public init(email: Bool, push: Bool, sms: Bool, marketing: Bool) {
                self.email = email
                self.push = push
                self.sms = sms
                self.marketing = marketing
            }
        }
        
        public enum ContentRating: String, Codable {
            case all = "all"
            case pg = "pg"
            case pg13 = "pg13"
            case r = "r"
            case nc17 = "nc17"
        }
    }
    
    public struct ContactInfo: Codable {
        public let email: String
        public let phoneNumber: String?
        public let address: Address?
        public let socialMedia: [SocialMediaAccount]
        
        public init(
            email: String,
            phoneNumber: String? = nil,
            address: Address? = nil,
            socialMedia: [SocialMediaAccount] = []
        ) {
            self.email = email
            self.phoneNumber = phoneNumber
            self.address = address
            self.socialMedia = socialMedia
        }
        
        public struct Address: Codable {
            public let street: String
            public let city: String
            public let state: String
            public let zipCode: String
            public let country: String
            
            public init(street: String, city: String, state: String, zipCode: String, country: String) {
                self.street = street
                self.city = city
                self.state = state
                self.zipCode = zipCode
                self.country = country
            }
        }
        
        public struct SocialMediaAccount: Codable {
            public let platform: String
            public let username: String
            public let url: String?
            
            public init(platform: String, username: String, url: String? = nil) {
                self.platform = platform
                self.username = username
                self.url = url
            }
        }
    }
    
    public struct PrivacySettings: Codable {
        public let profileVisibility: ProfileVisibility
        public let showEmail: Bool
        public let showPhoneNumber: Bool
        public let allowFriendRequests: Bool
        public let dataSharing: DataSharingSettings
        
        public init(
            profileVisibility: ProfileVisibility,
            showEmail: Bool,
            showPhoneNumber: Bool,
            allowFriendRequests: Bool,
            dataSharing: DataSharingSettings
        ) {
            self.profileVisibility = profileVisibility
            self.showEmail = showEmail
            self.showPhoneNumber = showPhoneNumber
            self.allowFriendRequests = allowFriendRequests
            self.dataSharing = dataSharing
        }
        
        public enum ProfileVisibility: String, Codable {
            case public_ = "public"
            case friends = "friends"
            case private_ = "private"
        }
        
        public struct DataSharingSettings: Codable {
            public let analytics: Bool
            public let marketing: Bool
            public let thirdParty: Bool
            
            public init(analytics: Bool, marketing: Bool, thirdParty: Bool) {
                self.analytics = analytics
                self.marketing = marketing
                self.thirdParty = thirdParty
            }
        }
    }
}

// MARK: - Bulk Action Request
public struct BulkActionRequest<T: Codable>: BaseRequest {
    public let action: BulkAction
    public let items: [T]
    public let options: BulkOptions?
    
    public init(action: BulkAction, items: [T], options: BulkOptions? = nil) {
        self.action = action
        self.items = items
        self.options = options
    }
    
    public enum BulkAction: String, Codable {
        case create = "create"
        case update = "update"
        case delete = "delete"
        case archive = "archive"
        case restore = "restore"
    }
    
    public struct BulkOptions: Codable {
        public let validateOnly: Bool
        public let continueOnError: Bool
        public let batchSize: Int?
        
        public init(validateOnly: Bool = false, continueOnError: Bool = false, batchSize: Int? = nil) {
            self.validateOnly = validateOnly
            self.continueOnError = continueOnError
            self.batchSize = batchSize
        }
    }
}

// MARK: - Advanced Search Request
public struct AdvancedSearchRequest: BaseRequest {
    public let query: String?
    public let filters: [SearchFilter]
    public let sorting: [SortCriteria]
    public let pagination: PaginationOptions
    public let facets: [String]?
    public let highlighting: HighlightOptions?
    
    public init(
        query: String? = nil,
        filters: [SearchFilter] = [],
        sorting: [SortCriteria] = [],
        pagination: PaginationOptions = PaginationOptions(),
        facets: [String]? = nil,
        highlighting: HighlightOptions? = nil
    ) {
        self.query = query
        self.filters = filters
        self.sorting = sorting
        self.pagination = pagination
        self.facets = facets
        self.highlighting = highlighting
    }
    
    public struct SearchFilter: Codable {
        public let field: String
        public let operator: FilterOperator
        public let value: FilterValue
        public let boost: Double?
        
        public init(field: String, operator: FilterOperator, value: FilterValue, boost: Double? = nil) {
            self.field = field
            self.operator = `operator`
            self.value = value
            self.boost = boost
        }
    }
    
    public struct SortCriteria: Codable {
        public let field: String
        public let direction: SortDirection
        public let nullsFirst: Bool?
        
        public init(field: String, direction: SortDirection, nullsFirst: Bool? = nil) {
            self.field = field
            self.direction = direction
            self.nullsFirst = nullsFirst
        }
        
        public enum SortDirection: String, Codable {
            case asc = "asc"
            case desc = "desc"
        }
    }
    
    public struct PaginationOptions: Codable {
        public let page: Int
        public let size: Int
        public let offset: Int?
        
        public init(page: Int = 1, size: Int = 20, offset: Int? = nil) {
            self.page = page
            self.size = size
            self.offset = offset
        }
    }
    
    public struct HighlightOptions: Codable {
        public let fields: [String]
        public let preTag: String
        public let postTag: String
        public let fragmentSize: Int?
        
        public init(fields: [String], preTag: String = "<em>", postTag: String = "</em>", fragmentSize: Int? = nil) {
            self.fields = fields
            self.preTag = preTag
            self.postTag = postTag
            self.fragmentSize = fragmentSize
        }
    }
}

// MARK: - Usage Examples in Comments

/*
 
 // Example 1: Simple request usage
 let loginRequest = LoginRequest(
     email: "user@example.com",
     password: "password123",
     rememberMe: true,
     deviceInfo: DeviceInfo.current()
 )
 
 // Example 2: Complex nested request
 let profileRequest = UserProfileUpdateRequest(
     personalInfo: UserProfileUpdateRequest.PersonalInfo(
         firstName: "John",
         lastName: "Doe",
         dateOfBirth: "1990-01-01",
         gender: .male
     ),
     preferences: UserProfileUpdateRequest.UserPreferences(
         language: "en",
         theme: "dark",
         notifications: UserProfileUpdateRequest.UserPreferences.NotificationSettings(
             email: true,
             push: true,
             sms: false,
             marketing: false
         ),
         movieGenres: ["action", "comedy", "drama"],
         contentRating: .pg13
     ),
     contactInfo: UserProfileUpdateRequest.ContactInfo(
         email: "john.doe@example.com",
         phoneNumber: "+1234567890"
     )
 )
 
 // Example 3: Bulk action request
 let bulkRequest = BulkActionRequest(
     action: .update,
     items: [movie1, movie2, movie3],
     options: BulkActionRequest.BulkOptions(
         continueOnError: true,
         batchSize: 10
     )
 )
 
 // Example 4: Advanced search
 let searchRequest = AdvancedSearchRequest(
     query: "action movies",
     filters: [
         AdvancedSearchRequest.SearchFilter(
             field: "genre",
             operator: .in,
             value: .array(["action", "thriller"])
         ),
         AdvancedSearchRequest.SearchFilter(
             field: "rating",
             operator: .greaterThanOrEqual,
             value: .double(7.0)
         )
     ],
     sorting: [
         AdvancedSearchRequest.SortCriteria(
             field: "popularity",
             direction: .desc
         )
     ],
     pagination: AdvancedSearchRequest.PaginationOptions(
         page: 1,
         size: 20
     )
 )
 
 // Usage in service:
 return apiClient.post<UserResponse>(
     APIEndpoints.User.updateProfile,
     body: profileRequest,
     isAuthenticationRequired: true
 )
 
 */
