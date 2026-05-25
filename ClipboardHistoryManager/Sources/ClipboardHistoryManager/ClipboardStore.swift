import AppKit

public class ClipboardStore: ObservableObject {
    public static let shared = ClipboardStore()
    
    @Published public var items: [ClipboardItem] = []
    private let maxItems = 200
    private let pasteboard = NSPasteboard.general
    private var lastChangeCount: Int = 0
    private var timer: Timer?
    
    private init() {
        loadItems()
        startMonitoring()
    }
    
    public func startMonitoring() {
        lastChangeCount = pasteboard.changeCount
        timer = Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true) { [weak self] _ in
            self?.checkPasteboard()
        }
    }
    
    public func stopMonitoring() {
        timer?.invalidate()
        timer = nil
    }
    
    private func checkPasteboard() {
        guard pasteboard.changeCount != lastChangeCount else { return }
        lastChangeCount = pasteboard.changeCount
        
        if let fileURLs = pasteboard.pasteboardItems?.compactMap({ $0.string(forType: .fileURL) }) {
            for url in fileURLs {
                addItem(content: url, type: .file)
            }
            return
        }
        
        if let image = pasteboard.pasteboardItems?.first,
           let imageData = image.data(forType: .tiff) {
            addItem(content: "Image", type: .image, imageData: imageData)
            return
        }
        
        if let string = pasteboard.string(forType: .string) {
            let type = ContentClassifier.shared.classify(content: string)
            addItem(content: string, type: type)
        }
    }
    
    private func addItem(content: String, type: ClipboardType, imageData: Data? = nil) {
        if SensitiveWordFilter.shared.containsSensitiveWord(content) {
            return
        }
        
        if let existingIndex = items.firstIndex(where: { $0.content == content && $0.type == type }) {
            var existingItem = items[existingIndex]
            items.remove(at: existingIndex)
            existingItem.isPinned = true
            items.insert(existingItem, at: 0)
            saveItems()
            return
        }
        
        let item = ClipboardItem(content: content, type: type, imageData: imageData)
        
        if items.count >= maxItems {
            let unpinnedItems = items.filter { !$0.isPinned }
            if let lastUnpinned = unpinnedItems.last, let index = items.firstIndex(where: { $0.id == lastUnpinned.id }) {
                items.remove(at: index)
            }
        }
        
        items.insert(item, at: 0)
        saveItems()
    }
    
    public func pinItem(_ item: ClipboardItem) {
        if let index = items.firstIndex(where: { $0.id == item.id }) {
            items[index].isPinned.toggle()
            saveItems()
        }
    }
    
    public func deleteItem(_ item: ClipboardItem) {
        items.removeAll { $0.id == item.id }
        saveItems()
    }
    
    public func clearAll() {
        items.removeAll { !$0.isPinned }
        saveItems()
    }
    
    public func copyToPasteboard(_ item: ClipboardItem) {
        pasteboard.clearContents()
        
        if let imageData = item.imageData {
            pasteboard.setData(imageData, forType: .tiff)
        } else if item.type == .file {
            pasteboard.setString(item.content, forType: .fileURL)
        } else {
            pasteboard.setString(item.content, forType: .string)
        }
    }
    
    public func searchItems(query: String) -> [ClipboardItem] {
        guard !query.isEmpty else { return items }
        return items.filter { $0.content.lowercased().contains(query.lowercased()) }
    }
    
    public func filterByType(_ type: ClipboardType?) -> [ClipboardItem] {
        guard let type = type else { return items }
        return items.filter { $0.type == type }
    }
    
    private func saveItems() {
        let encoder = JSONEncoder()
        if let encoded = try? encoder.encode(items) {
            UserDefaults.standard.set(encoded, forKey: "ClipboardItems")
        }
    }
    
    private func loadItems() {
        if let data = UserDefaults.standard.data(forKey: "ClipboardItems") {
            let decoder = JSONDecoder()
            if let decoded = try? decoder.decode([ClipboardItem].self, from: data) {
                items = decoded
            }
        }
    }
}
