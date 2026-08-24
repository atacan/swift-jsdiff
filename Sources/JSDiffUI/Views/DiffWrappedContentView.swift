import SwiftUI
import JSDiff

/// Renders a diff line's content, optionally splitting it into wrapped
/// visual rows when `availableWidth` is non-nil (i.e. `wrapLongLines` enabled).
///
/// On UIKit/AppKit platforms, break points are computed with TextKit layout
/// (`DiffLineBreaker`) using the actual measurement font and available width,
/// so segments match the real visual rows pixel-perfectly. Elsewhere it falls
/// back to character-count estimation (`DiffLineWrapper`).
///
/// `makeAttributed` receives `(segmentContent, isFirstVisualRow)` so callers can
/// control prefix rendering and reuse their own styling.
struct DiffWrappedContentView: View {
    let lineItem: DiffLineItem
    let style: DiffStyle
    /// Usable content width in points; `nil` disables wrapping.
    let availableWidth: CGFloat?
    let makeAttributed: (String, Bool) -> AttributedString
    
    var body: some View {
        if let width = availableWidth {
            VStack(alignment: .leading, spacing: 1) {
                ForEach(segments(forWidth: width)) { segment in
                    HStack(alignment: .top, spacing: 0) {
                        if segment.isContinuation {
                            Text(style.wrapMarker)
                                .font(.system(.caption2, design: .monospaced))
                                .foregroundColor(.secondary)
                                .padding(.trailing, 2)
                        }
                        Text(makeAttributed(segment.text, !segment.isContinuation))
                            .font(style.font)
                            .opacity(segment.isContinuation ? 0.75 : 1)
                    }
                }
            }
        } else {
            Text(makeAttributed(lineItem.content, true))
                .font(style.font)
        }
    }
    
    private func segments(forWidth width: CGFloat) -> [WrappedLineSegment] {
        #if canImport(UIKit) || canImport(AppKit)
        let font = DiffMetrics.monospacedFont(size: style.wrapFontSize ?? DiffMetrics.defaultBodyFontSize)
        let markerWidth = DiffLineBreaker.measure(style.wrapMarker, font: font)
        return DiffLineBreaker.segments(
            lineItem.content,
            width: width,
            font: font,
            markerWidth: markerWidth
        )
        #else
        return DiffLineWrapper.wrap(lineItem.content, limit: max(10, Int(width / 10)), marker: style.wrapMarker)
        #endif
    }
}
