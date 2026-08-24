import SwiftUI

/// Renders a diff line's content, optionally splitting it into wrapped
/// visual rows when `charactersPerLine` is non-nil (i.e. `wrapLongLines` enabled).
///
/// `makeAttributed` receives `(segmentContent, isFirstVisualRow)` so callers can
/// control prefix rendering and reuse their own styling.
struct DiffWrappedContentView: View {
    let lineItem: DiffLineItem
    let style: DiffStyle
    let charactersPerLine: Int?
    let makeAttributed: (String, Bool) -> AttributedString
    
    var body: some View {
        if let limit = charactersPerLine {
            VStack(alignment: .leading, spacing: 1) {
                ForEach(DiffLineWrapper.wrap(lineItem.content, limit: limit, marker: style.wrapMarker)) { segment in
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
}
