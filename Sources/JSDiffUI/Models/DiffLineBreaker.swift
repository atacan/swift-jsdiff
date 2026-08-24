import Foundation
#if canImport(UIKit)
import UIKit
public typealias PlatformFont = UIFont
#elseif canImport(AppKit)
import AppKit
public typealias PlatformFont = NSFont
#endif

/// TextKit-based line breaker: computes *actual* visual line-break points for a
/// string laid out with a concrete platform font within a given width, giving
/// pixel-perfect wrapping (unlike character-count estimation).
public enum DiffLineBreaker: Sendable {
    /// Splits `text` into segments matching the exact visual rows TextKit would
    /// produce when laying the text out at `width` with `font`.
    ///
    /// Continuation rows are laid out at `width - markerWidth` so they leave
    /// room for the wrap marker rendered by the view.
    public static func segments(
        _ text: String,
        width: CGFloat,
        font: PlatformFont,
        markerWidth: CGFloat
    ) -> [WrappedLineSegment] {
        guard !text.isEmpty else {
            return [WrappedLineSegment(id: 0, text: "", isContinuation: false)]
        }
        
        var segments: [WrappedLineSegment] = []
        var remaining = Substring(text)
        var isFirstRow = true
        var safety = 0
        
        while !remaining.isEmpty && safety < 10_000 {
            safety += 1
            let availableWidth = isFirstRow ? width : max(1, width - markerWidth)
            
            var chunk = firstVisualLine(of: String(remaining), width: availableWidth, font: font)
            
            // Safety: layout made no progress (e.g. degenerate width) — force one char.
            if chunk.isEmpty { chunk = String(remaining.first!) }
            
            segments.append(WrappedLineSegment(id: segments.count, text: chunk, isContinuation: !isFirstRow))
            isFirstRow = false
            
            remaining = remaining.dropFirst(chunk.count)
            // Don't leave a leading space on the next row.
            while let first = remaining.first, first == " " {
                remaining = remaining.dropFirst()
            }
        }
        
        if segments.isEmpty {
            segments.append(WrappedLineSegment(id: 0, text: text, isContinuation: false))
        }
        return segments
    }
    
    /// Returns the first visual line of `text` as produced by TextKit layout.
    static func firstVisualLine(of text: String, width: CGFloat, font: PlatformFont) -> String {
        guard !text.isEmpty, width > 0 else { return "" }
        
        let attributed = NSAttributedString(string: text, attributes: [.font: font])
        let storage = NSTextStorage(attributedString: attributed)
        let layoutManager = NSLayoutManager()
        storage.addLayoutManager(layoutManager)
        
        let container = NSTextContainer(
            size: CGSize(width: width, height: .greatestFiniteMagnitude)
        )
        container.lineFragmentPadding = 0
        layoutManager.addTextContainer(container)
        
        guard layoutManager.numberOfGlyphs > 0 else { return "" }
        
        // Find the first visual line's glyph range via TextKit layout.
        var firstLineGlyphRange = NSRange(location: 0, length: 0)
        var found = false
        layoutManager.enumerateLineFragments(
            forGlyphRange: NSRange(location: 0, length: layoutManager.numberOfGlyphs)
        ) { _, _, _, glyphRange, stop in
            firstLineGlyphRange = glyphRange
            found = true
            stop.pointee = true
        }
        
        guard found, firstLineGlyphRange.length > 0 else { return "" }
        
        let charRange = layoutManager.characterRange(forGlyphRange: firstLineGlyphRange, actualGlyphRange: nil)
        guard charRange.length > 0 else { return "" }
        
        let nsText = text as NSString
        var line = nsText.substring(with: charRange)
        
        // Trim trailing whitespace that TextKit included in the fragment.
        while let last = line.last, last == " " || last == "\t" {
            line.removeLast()
        }
        return line
    }
    
    /// Measures the rendered width of `text` with `font`.
    public static func measure(_ text: String, font: PlatformFont) -> CGFloat {
        (text as NSString).size(withAttributes: [.font: font]).width
    }
}
