import SwiftUI
import JSDiff

public struct InlineDiffView: View {
    let changes: [Change]
    let style: DiffStyle
    
    public init(changes: [Change], style: DiffStyle = .default) {
        self.changes = changes
        self.style = style
    }
    
    public var body: some View {
        Text(attributedText)
            .font(style.font)
            .textSelection(.enabled)
            .padding()
            .frame(maxWidth: .infinity, alignment: .leading)
    }
    
    private var attributedText: AttributedString {
        AttributedString.buildDiffAttributedString(from: changes, style: style)
    }
}

public struct InlineDiffLineView: View {
    let lineItem: DiffLineItem
    let style: DiffStyle
    let showLineNumbers: Bool
    var charactersPerLine: Int? = nil
    
    public init(
        lineItem: DiffLineItem,
        style: DiffStyle = .default,
        showLineNumbers: Bool = true,
        charactersPerLine: Int? = nil
    ) {
        self.lineItem = lineItem
        self.style = style
        self.showLineNumbers = showLineNumbers
        self.charactersPerLine = charactersPerLine
    }
    
    public var body: some View {
        HStack(alignment: .top, spacing: 0) {
            if showLineNumbers {
                lineNumberViews
            }
            
            DiffWrappedContentView(
                lineItem: lineItem,
                style: style,
                charactersPerLine: charactersPerLine
            ) { content, isFirstRow in
                AttributedString.buildDiffAttributedString(
                    from: lineItem,
                    content: content,
                    style: style,
                    includePrefix: isFirstRow
                )
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .frame(minHeight: style.minLineHeight)
    }
    
    @ViewBuilder
    private var lineNumberViews: some View {
        HStack(spacing: 0) {
            if let oldNum = lineItem.oldLineNumber {
                LineNumberView(
                    number: oldNum,
                    background: style.removedLineBackground,
                    text: style.lineNumberText
                )
            } else {
                LineNumberView(
                    number: nil,
                    background: style.lineNumberBackground,
                    text: style.lineNumberText
                )
            }
            
            if let newNum = lineItem.newLineNumber {
                LineNumberView(
                    number: newNum,
                    background: style.addedLineBackground,
                    text: style.lineNumberText
                )
            } else {
                LineNumberView(
                    number: nil,
                    background: style.lineNumberBackground,
                    text: style.lineNumberText
                )
            }
        }
    }
}

struct LineNumberView: View {
    let number: Int?
    let background: Color
    let text: Color
    
    var body: some View {
        ZStack {
            background
                .frame(width: 50)
            
            if let number {
                Text("\(number)")
                    .font(.system(.caption, design: .monospaced))
                    .foregroundColor(text)
                    .frame(width: 44, alignment: .trailing)
            } else {
                Text("")
                    .frame(width: 44)
            }
        }
    }
}

#Preview {
    let changes: [Change] = [
        Change(value: "Hello ", added: false, removed: false, count: 1),
        Change(value: "world", added: false, removed: true, count: 1),
        Change(value: "Swift", added: true, removed: false, count: 1),
        Change(value: "!\n", added: false, removed: false, count: 1)
    ]
    
    InlineDiffView(changes: changes)
        .frame(width: 500, height: 300)
}