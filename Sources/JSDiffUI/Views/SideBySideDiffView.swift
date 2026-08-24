import SwiftUI
import JSDiff

public struct SideBySideDiffView: View {
    let changes: [Change]
    let style: DiffStyle
    
    public init(changes: [Change], style: DiffStyle = .default) {
        self.changes = changes
        self.style = style
    }
    
    public var body: some View {
        let lineItems = DiffLineProcessor.processChanges(changes)
        let (leftLines, rightLines) = splitIntoColumns(from: lineItems)
        
        HStack(spacing: 1) {
            DiffColumnView(
                title: "Original",
                lines: leftLines,
                style: style,
                highlightAdded: false,
                highlightRemoved: true
            )
            
            Divider()
            
            DiffColumnView(
                title: "New",
                lines: rightLines,
                style: style,
                highlightAdded: true,
                highlightRemoved: false
            )
        }
        .background(Color.primary.opacity(0.05))
    }
    
    private func splitIntoColumns(from items: [DiffLineItem]) -> (left: [DiffLineItem], right: [DiffLineItem]) {
        var left: [DiffLineItem] = []
        var right: [DiffLineItem] = []
        
        for item in items {
            switch item.changeType {
            case .added:
                left.append(DiffLineItem(
                    oldLineNumber: nil,
                    newLineNumber: nil,
                    content: "",
                    changeType: .unchanged
                ))
                right.append(item)
            case .removed:
                left.append(item)
                right.append(DiffLineItem(
                    oldLineNumber: nil,
                    newLineNumber: nil,
                    content: "",
                    changeType: .unchanged
                ))
            case .unchanged:
                left.append(item)
                right.append(item)
            case .header:
                left.append(item)
                right.append(item)
            }
        }
        
        return (left, right)
    }
}

struct DiffColumnView: View {
    let title: String
    let lines: [DiffLineItem]
    let style: DiffStyle
    let highlightAdded: Bool
    let highlightRemoved: Bool
    
    var body: some View {
        GeometryReader { geo in
            VStack(spacing: 0) {
                headerView
                
                Divider()
                
                let charsPerLine = charactersPerLine(in: geo.size.width)
                
                VStack(spacing: style.lineSpacing) {
                    ForEach(lines) { line in
                        DiffColumnLineView(
                            line: line,
                            style: style,
                            highlightAdded: highlightAdded,
                            highlightRemoved: highlightRemoved,
                            showLineNumbers: style.showLineNumbers,
                            charactersPerLine: charsPerLine
                        )
                    }
                }
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
    }
    
    private func charactersPerLine(in width: CGFloat) -> Int? {
        guard style.wrapLongLines else { return nil }
        let gutterWidth: CGFloat = style.showLineNumbers ? 44 : 0
        return DiffMetrics.charactersPerLine(forWidth: width - 16 - gutterWidth)
    }
    
    private var headerView: some View {
        HStack {
            Text(title)
                .font(.system(.subheadline, design: .rounded).weight(.semibold))
                .foregroundColor(.secondary)
            Spacer()
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(Color.primary.opacity(0.05))
    }
}

struct DiffColumnLineView: View {
    let line: DiffLineItem
    let style: DiffStyle
    let highlightAdded: Bool
    let highlightRemoved: Bool
    let showLineNumbers: Bool
    var charactersPerLine: Int? = nil
    
    var body: some View {
        HStack(alignment: .top, spacing: 0) {
            if showLineNumbers {
                lineNumberView
            }
            
            DiffWrappedContentView(
                lineItem: line,
                style: style,
                charactersPerLine: charactersPerLine
            ) { content, isFirstRow in
                attributedContent(content, isFirstRow: isFirstRow)
            }
            .foregroundColor(foregroundColor)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.leading, 4)
        }
        .frame(minHeight: style.minLineHeight)
        .background(backgroundColor)
    }
    
    @ViewBuilder
    private var lineNumberView: some View {
        let number: Int? = line.oldLineNumber ?? line.newLineNumber
        ZStack {
            style.lineNumberBackground
                .frame(width: 44)
            
            if let number {
                Text("\(number)")
                    .font(.system(.caption, design: .monospaced))
                    .foregroundColor(style.lineNumberText)
                    .frame(width: 38, alignment: .trailing)
            }
        }
    }
    
    private func attributedContent(_ content: String, isFirstRow: Bool) -> AttributedString {
        var result = AttributedString()
        
        if isFirstRow {
            if line.isAdded && highlightAdded {
                var prefix = AttributedString(style.addedPrefix)
                prefix.foregroundColor = .green
                result.append(prefix)
            } else if line.isRemoved && highlightRemoved {
                var prefix = AttributedString(style.removedPrefix)
                prefix.foregroundColor = .red
                result.append(prefix)
            } else if !content.isEmpty {
                result.append(AttributedString(" "))
            }
        }
        
        result.append(AttributedString(content))
        return result
    }
    
    private var backgroundColor: Color {
        if line.isAdded && highlightAdded {
            return style.addedLineBackground
        } else if line.isRemoved && highlightRemoved {
            return style.removedLineBackground
        }
        return .clear
    }
    
    private var foregroundColor: Color {
        if line.isAdded && highlightAdded {
            return style.addedText
        } else if line.isRemoved && highlightRemoved {
            return style.removedText
        }
        return style.unchangedText
    }
}

#Preview {
    let changes: [Change] = [
        Change(value: "Hello world\n", added: false, removed: false, count: 1),
        Change(value: "This is a test\n", added: false, removed: true, count: 1),
        Change(value: "This is an example\n", added: true, removed: false, count: 1),
        Change(value: "Goodbye!\n", added: false, removed: false, count: 1)
    ]
    
    SideBySideDiffView(changes: changes)
        .frame(width: 700, height: 400)
}