import Foundation

public class ContentClassifier {
    public static let shared = ContentClassifier()
    
    private let linkRegex = try! NSRegularExpression(pattern: #"^(https?://|www\.)[^\s/$.?#].[^\s]*$"#, options: .caseInsensitive)
    private let emailRegex = try! NSRegularExpression(pattern: #"^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$"#, options: .caseInsensitive)
    private let phoneRegex = try! NSRegularExpression(pattern: #"^[\d\s\-\+\(\)]{7,20}$"#)
    
    private let codeKeywords = ["func ", "class ", "struct ", "import ", "var ", "let ", "if ", "for ", "while ", "return ", "def ", "function ", "const ", "=>", "{", "}", ";"]
    private let codeFileExtensions = [".swift", ".py", ".js", ".ts", ".java", ".cpp", ".c", ".h", ".rb", ".go", ".rs", ".php"]
    
    public func classify(content: String) -> ClipboardType {
        let trimmed = content.trimmingCharacters(in: .whitespacesAndNewlines)
        
        if isLink(trimmed) {
            return .link
        }
        
        if isEmail(trimmed) {
            return .email
        }
        
        if isPhone(trimmed) {
            return .phone
        }
        
        if isCode(trimmed) {
            return .code
        }
        
        return .text
    }
    
    private func isLink(_ content: String) -> Bool {
        let range = NSRange(location: 0, length: content.utf16.count)
        return linkRegex.firstMatch(in: content, options: [], range: range) != nil
    }
    
    private func isEmail(_ content: String) -> Bool {
        let range = NSRange(location: 0, length: content.utf16.count)
        return emailRegex.firstMatch(in: content, options: [], range: range) != nil
    }
    
    private func isPhone(_ content: String) -> Bool {
        let digits = content.filter { $0.isNumber }
        guard digits.count >= 7 && digits.count <= 15 else { return false }
        let range = NSRange(location: 0, length: content.utf16.count)
        return phoneRegex.firstMatch(in: content, options: [], range: range) != nil
    }
    
    private func isCode(_ content: String) -> Bool {
        let keywordCount = codeKeywords.filter { content.contains($0) }.count
        if keywordCount >= 3 {
            return true
        }
        
        for ext in codeFileExtensions {
            if content.contains(ext) {
                return true
            }
        }
        
        let braceCount = content.filter { $0 == "{" || $0 == "}" }.count
        if braceCount >= 4 {
            return true
        }
        
        return false
    }
}
