//
//  CommonRequest.swift
//  Data
//
//  Created by Shahriar Rahman Shaon on 28/8/25.
//

import Foundation

// MARK: - Base Request Protocol
public protocol BaseRequest: Codable {
    /// Convert request to dictionary for API parameters
    func toParameters() -> [String: Any]
}

// MARK: - Default Implementation
public extension BaseRequest {
    func toParameters() -> [String: Any] {
        do {
            let data = try JSONEncoder().encode(self)
            let dictionary = try JSONSerialization.jsonObject(with: data) as? [String: Any] ?? [:]
            return dictionary.compactMapValues { value in
                // Remove null values
                if let stringValue = value as? String, stringValue.isEmpty {
                    return nil
                }
                return value
            }
        } catch {
            Logger.error("Failed to convert request to parameters: \(error.localizedDescription)")
            return [:]
        }
    }
}

// MARK: - Pagination Request
public struct PaginationRequest: BaseRequest {
    public let page: Int?
    public let limit: Int?
    public let offset: Int?
    
    public init(page: Int? = nil, limit: Int? = nil, offset: Int? = nil) {
        self.page = page
        self.limit = limit
        self.offset = offset
    }
}

// MARK: - Search Request
public struct SearchRequest: BaseRequest {
    public let query: String
    public let filters: [String: Any]?
    public let sortBy: String?
    public let orderBy: String?
    public let page: Int?
    public let limit: Int?
    
    public init(
        query: String,
        filters: [String: Any]? = nil,
        sortBy: String? = nil,
        orderBy: String? = nil,
        page: Int? = nil,
        limit: Int? = nil
    ) {
        self.query = query
        self.filters = filters
        self.sortBy = sortBy
        self.orderBy = orderBy
        self.page = page
        self.limit = limit
    }
    
    // Custom encoding to handle filters dictionary
    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(query, forKey: .query)
        try container.encodeIfPresent(sortBy, forKey: .sortBy)
        try container.encodeIfPresent(orderBy, forKey: .orderBy)
        try container.encodeIfPresent(page, forKey: .page)
        try container.encodeIfPresent(limit, forKey: .limit)
        
        // Handle filters separately if needed
        if let filters = filters {
            for (key, value) in filters {
                // You can add custom encoding logic for filters here
                // For now, we'll skip encoding filters in the main structure
            }
        }
    }
    
    private enum CodingKeys: String, CodingKey {
        case query, sortBy, orderBy, page, limit
    }
}

// MARK: - Filter Request
public struct FilterRequest: BaseRequest {
    public let filters: [Filter]
    public let sortBy: String?
    public let orderBy: String?
    public let page: Int?
    public let limit: Int?
    
    public init(
        filters: [Filter],
        sortBy: String? = nil,
        orderBy: String? = nil,
        page: Int? = nil,
        limit: Int? = nil
    ) {
        self.filters = filters
        self.sortBy = sortBy
        self.orderBy = orderBy
        self.page = page
        self.limit = limit
    }
    
    public struct Filter: Codable {
        public let field: String
        public let `operator`: FilterOperator
        public let value: FilterValue
        
        public init(field: String, operator: FilterOperator, value: FilterValue) {
            self.field = field
            self.operator = `operator`
            self.value = value
        }
    }
    
    public enum FilterOperator: String, Codable {
        case equals = "eq"
        case notEquals = "ne"
        case greaterThan = "gt"
        case greaterThanOrEqual = "gte"
        case lessThan = "lt"
        case lessThanOrEqual = "lte"
        case contains = "contains"
        case startsWith = "startsWith"
        case endsWith = "endsWith"
        case `in` = "in"
        case notIn = "notIn"
        case between = "between"
    }
    
    public enum FilterValue: Codable {
        case string(String)
        case int(Int)
        case double(Double)
        case bool(Bool)
        case array([String])
        case dateRange(start: String, end: String)
        
        public func encode(to encoder: Encoder) throws {
            var container = encoder.singleValueContainer()
            switch self {
            case .string(let value):
                try container.encode(value)
            case .int(let value):
                try container.encode(value)
            case .double(let value):
                try container.encode(value)
            case .bool(let value):
                try container.encode(value)
            case .array(let value):
                try container.encode(value)
            case .dateRange(let start, let end):
                try container.encode(["start": start, "end": end])
            }
        }
        
        public init(from decoder: Decoder) throws {
            let container = try decoder.singleValueContainer()
            
            if let stringValue = try? container.decode(String.self) {
                self = .string(stringValue)
            } else if let intValue = try? container.decode(Int.self) {
                self = .int(intValue)
            } else if let doubleValue = try? container.decode(Double.self) {
                self = .double(doubleValue)
            } else if let boolValue = try? container.decode(Bool.self) {
                self = .bool(boolValue)
            } else if let arrayValue = try? container.decode([String].self) {
                self = .array(arrayValue)
            } else if let dictValue = try? container.decode([String: String].self),
                      let start = dictValue["start"],
                      let end = dictValue["end"] {
                self = .dateRange(start: start, end: end)
            } else {
                throw DecodingError.dataCorrupted(
                    DecodingError.Context(codingPath: decoder.codingPath, debugDescription: "Invalid filter value")
                )
            }
        }
    }
}

// MARK: - Sort Request
public struct SortRequest: BaseRequest {
    public let sortBy: String
    public let orderBy: SortOrder
    
    public init(sortBy: String, orderBy: SortOrder = .ascending) {
        self.sortBy = sortBy
        self.orderBy = orderBy
    }
    
    public enum SortOrder: String, Codable {
        case ascending = "asc"
        case descending = "desc"
    }
}

// MARK: - Date Range Request
public struct DateRangeRequest: BaseRequest {
    public let startDate: String
    public let endDate: String
    public let dateFormat: String?
    
    public init(startDate: String, endDate: String, dateFormat: String? = nil) {
        self.startDate = startDate
        self.endDate = endDate
        self.dateFormat = dateFormat
    }
    
    /// Create with Date objects
    public init(startDate: Date, endDate: Date, formatter: DateFormatter = DateFormatter.iso8601) {
        self.startDate = formatter.string(from: startDate)
        self.endDate = formatter.string(from: endDate)
        self.dateFormat = nil
    }
}

// MARK: - Location Request
public struct LocationRequest: BaseRequest {
    public let latitude: Double
    public let longitude: Double
    public let radius: Double? // in kilometers
    
    public init(latitude: Double, longitude: Double, radius: Double? = nil) {
        self.latitude = latitude
        self.longitude = longitude
        self.radius = radius
    }
    
    /// Create from Location domain model
    public init(from location: Location, radius: Double? = nil) {
        self.latitude = location.latitude
        self.longitude = location.longitude
        self.radius = radius
    }
}

// MARK: - File Upload Request
public struct FileUploadRequest: BaseRequest {
    public let fileName: String
    public let fileType: String
    public let fileSize: Int?
    public let description: String?
    
    public init(fileName: String, fileType: String, fileSize: Int? = nil, description: String? = nil) {
        self.fileName = fileName
        self.fileType = fileType
        self.fileSize = fileSize
        self.description = description
    }
}

// MARK: - Extensions
extension DateFormatter {
    static let iso8601: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ss.SSSZ"
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.timeZone = TimeZone(secondsFromGMT: 0)
        return formatter
    }()
    
    static let dateOnly: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter
    }()
}
