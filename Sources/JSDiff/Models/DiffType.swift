public enum DiffType: String, CaseIterable, Sendable, Codable, Equatable, Identifiable {
    case chars
    case words
    case wordsWithSpace
    case lines
    case sentences
    case css
    case json
    
    public var id: String { rawValue }
    
    public var displayName: String {
        switch self {
        case .chars: return "Characters"
        case .words: return "Words"
        case .wordsWithSpace: return "Words with Space"
        case .lines: return "Lines"
        case .sentences: return "Sentences"
        case .css: return "CSS"
        case .json: return "JSON"
        }
    }
}