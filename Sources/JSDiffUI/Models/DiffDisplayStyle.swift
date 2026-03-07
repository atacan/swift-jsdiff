import SwiftUI

public enum DiffDisplayStyle: String, CaseIterable, Identifiable, Sendable {
    case inline
    case sideBySide
    case unified
    
    public var id: String { rawValue }
    
    public var displayName: String {
        switch self {
        case .inline: return "Inline"
        case .sideBySide: return "Side by Side"
        case .unified: return "Unified"
        }
    }
    
    public var icon: String {
        switch self {
        case .inline: return "text.alignleft"
        case .sideBySide: return "rectangle.split.2x1"
        case .unified: return "doc.text"
        }
    }
}