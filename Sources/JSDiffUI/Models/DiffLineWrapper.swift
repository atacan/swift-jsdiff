import Foundation
#if canImport(UIKit)
import UIKit
#elseif canImport(AppKit)
import AppKit
#endif

/// A single visual segment of a diff line, produced by splitting long content
/// so it can wrap within the available width.
public struct WrappedLineSegment: Identifiable, Sendable {
    public let id: Int
    public let text: String
    /// `true` for continuation rows (i.e. not the first visual row of the logical line).
    public let isContinuation: Bool
    
    public init(id: Int, text: String, isContinuation: Bool) {
        self.id = id
        self.text = text
        self.isContinuation = isContinuation
    }
}

public enum DiffLineWrapper: Sendable {
    /// Splits `text` into segments of at most `limit` characters, breaking at
    /// word boundaries where possible and hard-splitting words longer than the limit.
    ///
    /// - Parameters:
    ///   - text: The logical line content.
    ///   - limit: Maximum characters per visual row (must be >= 1).
    ///   - marker: Marker shown on continuation rows; its length reduces the
    ///     available characters on those rows to keep alignment tidy.
    public static func wrap(_ text: String, limit: Int, marker: String = "↪ ") -> [WrappedLineSegment] {
        let effectiveLimit = max(1, limit)
        
        // Short enough already — no wrapping needed.
        if text.count <= effectiveLimit {
            return [WrappedLineSegment(id: 0, text: text, isContinuation: false)]
        }
        
        let firstLimit = max(1, effectiveLimit)
        let continuationLimit = max(1, effectiveLimit - max(0, marker.count))
        
        var segments: [WrappedLineSegment] = []
        var remaining = Substring(text)
        var isFirstRow = true
        
        while !remaining.isEmpty {
            let rowLimit = isFirstRow ? firstLimit : continuationLimit
            let chunk: String
            
            if remaining.count <= rowLimit {
                // Entire remainder fits on this row.
                chunk = String(remaining)
                remaining = ""
            } else {
                let window = remaining.prefix(rowLimit)
                var cut = rowLimit
                
                // Prefer breaking at the last space so we don't split mid-word.
                if let lastSpace = window.lastIndex(of: " ") {
                    let offset = window.distance(from: window.startIndex, to: lastSpace)
                    if offset > 0 { cut = offset }
                }
                
                chunk = String(window.prefix(cut))
                remaining = remaining.dropFirst(cut)
                // Don't leave a leading space on the next row.
                while let first = remaining.first, first == " " {
                    remaining = remaining.dropFirst()
                }
            }
            
            segments.append(WrappedLineSegment(id: segments.count, text: chunk, isContinuation: !isFirstRow))
            isFirstRow = false
        }
        
        return segments
    }
}

public enum DiffMetrics: Sendable {
    /// Platform-default body font size used as the fallback measurement size.
    public static var defaultBodyFontSize: CGFloat {
        #if canImport(UIKit)
        UIFont.systemFontSize
        #elseif canImport(AppKit)
        NSFont.systemFontSize
        #else
        14
        #endif
    }
    
    /// Monospaced platform font used for pixel-perfect wrap measurement.
    public static func monospacedFont(size: CGFloat) -> PlatformFont {
        #if canImport(UIKit)
        return UIFont.monospacedSystemFont(ofSize: size, weight: .regular)
        #elseif canImport(AppKit)
        return NSFont.monospacedSystemFont(ofSize: size, weight: .regular)
        #else
        fatalError("Not available on this platform")
        #endif
    }
    
    /// Approximate advance width of a character in the default monospaced body font.
    public static var monospaceCharWidth: CGFloat {
        #if canImport(UIKit)
        let font = UIFont.monospacedSystemFont(ofSize: UIFont.systemFontSize, weight: .regular)
        return ("0" as NSString).size(withAttributes: [.font: font]).width
        #elseif canImport(AppKit)
        let font = NSFont.monospacedSystemFont(ofSize: NSFont.systemFontSize, weight: .regular)
        return ("0" as NSString).size(withAttributes: [.font: font]).width
        #else
        return 10
        #endif
    }
    
    /// Number of monospaced characters that fit in the given width.
    public static func charactersPerLine(forWidth width: CGFloat) -> Int {
        max(10, Int(width / monospaceCharWidth))
    }
}
