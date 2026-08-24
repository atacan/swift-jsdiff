import SwiftUI
import JSDiff

public struct DiffStyle: Sendable {
    public var addedBackground: Color
    public var addedText: Color
    public var removedBackground: Color
    public var removedText: Color
    public var unchangedBackground: Color
    public var unchangedText: Color
    public var addedLineBackground: Color
    public var removedLineBackground: Color
    public var lineNumberBackground: Color
    public var lineNumberText: Color
    public var font: Font
    var lineSpacing: CGFloat
    public var showLineNumbers: Bool
    public var addedPrefix: String
    public var removedPrefix: String
    public var contextLinesToShow: Int
    public var maxLineWidth: CGFloat?
    public var minLineHeight: CGFloat
    public var wrapLongLines: Bool
    public var wrapMarker: String
    /// Font size used for pixel-perfect wrap measurement (TextKit). `nil` uses the platform body size.
    public var wrapFontSize: CGFloat?
    
    public init(
        addedBackground: Color = Color.green.opacity(0.2),
        addedText: Color = .primary,
        removedBackground: Color = Color.red.opacity(0.2),
        removedText: Color = .primary,
        unchangedBackground: Color = .clear,
        unchangedText: Color = .primary,
        addedLineBackground: Color = Color.green.opacity(0.15),
        removedLineBackground: Color = Color.red.opacity(0.15),
        lineNumberBackground: Color = Color.secondary.opacity(0.1),
        lineNumberText: Color = .secondary,
        font: Font = .system(.body, design: .monospaced),
        lineSpacing: CGFloat = 2,
        showLineNumbers: Bool = true,
        addedPrefix: String = "+",
        removedPrefix: String = "-",
        contextLinesToShow: Int = 3,
        maxLineWidth: CGFloat? = nil,
        minLineHeight: CGFloat = 22,
        wrapLongLines: Bool = false,
        wrapMarker: String = "↪ ",
        wrapFontSize: CGFloat? = nil
    ) {
        self.addedBackground = addedBackground
        self.addedText = addedText
        self.removedBackground = removedBackground
        self.removedText = removedText
        self.unchangedBackground = unchangedBackground
        self.unchangedText = unchangedText
        self.addedLineBackground = addedLineBackground
        self.removedLineBackground = removedLineBackground
        self.lineNumberBackground = lineNumberBackground
        self.lineNumberText = lineNumberText
        self.font = font
        self.lineSpacing = lineSpacing
        self.showLineNumbers = showLineNumbers
        self.addedPrefix = addedPrefix
        self.removedPrefix = removedPrefix
        self.contextLinesToShow = contextLinesToShow
        self.maxLineWidth = maxLineWidth
        self.minLineHeight = minLineHeight
        self.wrapLongLines = wrapLongLines
        self.wrapMarker = wrapMarker
        self.wrapFontSize = wrapFontSize
    }
    
    public static let `default` = DiffStyle()
    
    public static let dark = DiffStyle(
        addedBackground: Color.green.opacity(0.3),
        addedText: .white,
        removedBackground: Color.red.opacity(0.3),
        removedText: .white,
        unchangedBackground: .clear,
        unchangedText: .white,
        addedLineBackground: Color.green.opacity(0.2),
        removedLineBackground: Color.red.opacity(0.2),
        lineNumberBackground: Color.gray.opacity(0.2),
        lineNumberText: .gray
    )
    
    public static let minimal = DiffStyle(
        addedBackground: Color.green.opacity(0.1),
        removedBackground: Color.red.opacity(0.1),
        lineSpacing: 1,
        showLineNumbers: false
    )
    
    public static let colorful = DiffStyle(
        addedBackground: Color(red: 0.2, green: 0.8, blue: 0.2).opacity(0.3),
        addedText: Color(red: 0.1, green: 0.5, blue: 0.1),
        removedBackground: Color(red: 0.9, green: 0.2, blue: 0.2).opacity(0.3),
        removedText: Color(red: 0.6, green: 0.1, blue: 0.1),
        addedLineBackground: Color(red: 0.2, green: 0.8, blue: 0.2).opacity(0.15),
        removedLineBackground: Color(red: 0.9, green: 0.2, blue: 0.2).opacity(0.15)
    )
    
    public func withShowLineNumbers(_ show: Bool) -> DiffStyle {
        var copy = self
        copy.showLineNumbers = show
        return copy
    }
    
    public func withFont(_ newFont: Font) -> DiffStyle {
        var copy = self
        copy.font = newFont
        return copy
    }
    
    public func withLineSpacing(_ spacing: CGFloat) -> DiffStyle {
        var copy = self
        copy.lineSpacing = spacing
        return copy
    }
    
    public func withAddedColors(background: Color? = nil, text: Color? = nil) -> DiffStyle {
        var copy = self
        if let bg = background { copy.addedBackground = bg }
        if let txt = text { copy.addedText = txt }
        return copy
    }
    
    public func withRemovedColors(background: Color? = nil, text: Color? = nil) -> DiffStyle {
        var copy = self
        if let bg = background { copy.removedBackground = bg }
        if let txt = text { copy.removedText = txt }
        return copy
    }
    
    public func withPrefixes(added: String, removed: String) -> DiffStyle {
        var copy = self
        copy.addedPrefix = added
        copy.removedPrefix = removed
        return copy
    }
    
    public func withContextLines(_ lines: Int) -> DiffStyle {
        var copy = self
        copy.contextLinesToShow = lines
        return copy
    }
    
    public func withWrapLongLines(_ wrap: Bool, marker: String? = nil) -> DiffStyle {
        var copy = self
        copy.wrapLongLines = wrap
        if let marker { copy.wrapMarker = marker }
        return copy
    }
    
    public func withWrapFontSize(_ size: CGFloat?) -> DiffStyle {
        var copy = self
        copy.wrapFontSize = size
        return copy
    }
}