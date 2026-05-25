import Foundation

public class SensitiveWordFilter {
    public static let shared = SensitiveWordFilter()
    
    private var sensitiveWords: Set<String> = []
    
    private init() {
        loadSensitiveWords()
    }
    
    public func loadSensitiveWords() {
        if let savedWords = UserDefaults.standard.array(forKey: "SensitiveWords") as? [String] {
            sensitiveWords = Set(savedWords)
        }
    }
    
    public func saveSensitiveWords(_ words: [String]) {
        sensitiveWords = Set(words)
        UserDefaults.standard.set(words, forKey: "SensitiveWords")
    }
    
    public func addSensitiveWord(_ word: String) {
        sensitiveWords.insert(word.lowercased())
        saveSensitiveWords(Array(sensitiveWords))
    }
    
    public func removeSensitiveWord(_ word: String) {
        sensitiveWords.remove(word.lowercased())
        saveSensitiveWords(Array(sensitiveWords))
    }
    
    public func getSensitiveWords() -> [String] {
        return Array(sensitiveWords).sorted()
    }
    
    public func containsSensitiveWord(_ content: String) -> Bool {
        let lowercasedContent = content.lowercased()
        for word in sensitiveWords {
            if lowercasedContent.contains(word) {
                return true
            }
        }
        return false
    }
}
