import AppKit

public enum ClipboardType: String, Codable, CaseIterable {
    case text
    case image
    case file
    case link
    case code
    case email
    case phone
}

public struct ClipboardItem: Codable, Identifiable {
    public let id: UUID
    public let content: String
    public let type: ClipboardType
    public let timestamp: Date
    public var isPinned: Bool
    public var imageData: Data?
    
    public init(id: UUID = UUID(), content: String, type: ClipboardType, timestamp: Date = Date(), isPinned: Bool = false, imageData: Data? = nil) {
        self.id = id
        self.content = content
        self.type = type
        self.timestamp = timestamp
        self.isPinned = isPinned
        self.imageData = imageData
    }
}
