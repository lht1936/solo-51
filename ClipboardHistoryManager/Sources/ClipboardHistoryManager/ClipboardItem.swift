import AppKit

enum ClipboardType: String, Codable {
    case text
    case image
    case file
    case link
    case code
    case email
    case phone
}

struct ClipboardItem: Codable, Identifiable {
    let id: UUID
    let content: String
    let type: ClipboardType
    let timestamp: Date
    var isPinned: Bool
    var imageData: Data?
    
    init(id: UUID = UUID(), content: String, type: ClipboardType, timestamp: Date = Date(), isPinned: Bool = false, imageData: Data? = nil) {
        self.id = id
        self.content = content
        self.type = type
        self.timestamp = timestamp
        self.isPinned = isPinned
        self.imageData = imageData
    }
}
