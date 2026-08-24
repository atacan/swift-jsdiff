import SwiftUI
import JSDiff

extension AttributedString {
    public static func buildDiffAttributedString(
        from changes: [Change],
        style: DiffStyle
    ) -> AttributedString {
        var result = AttributedString()
        
        for change in changes {
            var attributedValue = AttributedString(change.value)
            
            let backgroundColor: Color
            let foregroundColor: Color
            
            if change.isAdded {
                backgroundColor = style.addedBackground
                foregroundColor = style.addedText
            } else if change.isRemoved {
                backgroundColor = style.removedBackground
                foregroundColor = style.removedText
            } else {
                backgroundColor = style.unchangedBackground
                foregroundColor = style.unchangedText
            }
            
            attributedValue.backgroundColor = backgroundColor
            attributedValue.foregroundColor = foregroundColor
            
            result.append(attributedValue)
        }
        
        return result
    }
    
    public static func buildDiffAttributedString(
        from lineItem: DiffLineItem,
        style: DiffStyle,
        includePrefix: Bool = true
    ) -> AttributedString {
        buildDiffAttributedString(from: lineItem, content: lineItem.content, style: style, includePrefix: includePrefix)
    }
    
    public static func buildDiffAttributedString(
        from lineItem: DiffLineItem,
        content: String,
        style: DiffStyle,
        includePrefix: Bool = true
    ) -> AttributedString {
        var result = AttributedString()
        
        if includePrefix {
            let prefix: String
            let prefixColor: Color
            
            switch lineItem.changeType {
            case .added:
                prefix = style.addedPrefix
                prefixColor = style.addedText
            case .removed:
                prefix = style.removedPrefix
                prefixColor = style.removedText
            case .unchanged, .header:
                prefix = " "
                prefixColor = style.unchangedText
            }
            
            var prefixAttr = AttributedString(prefix)
            prefixAttr.foregroundColor = prefixColor
            result.append(prefixAttr)
        }
        
        var contentAttr = AttributedString(content)
        
        switch lineItem.changeType {
        case .added:
            contentAttr.backgroundColor = style.addedLineBackground
            contentAttr.foregroundColor = style.addedText
        case .removed:
            contentAttr.backgroundColor = style.removedLineBackground
            contentAttr.foregroundColor = style.removedText
        case .unchanged:
            contentAttr.foregroundColor = style.unchangedText
        case .header:
            contentAttr.foregroundColor = style.lineNumberText
            contentAttr.font = .system(.caption, design: .monospaced).bold()
        }
        
        result.append(contentAttr)
        
        return result
    }
}
