import SwiftUI
import JSDiff

public struct UnifiedDiffView: View {
    let changes: [Change]
    let style: DiffStyle
    
    public init(changes: [Change], style: DiffStyle = .default) {
        self.changes = changes
        self.style = style
    }
    
    public var body: some View {
        let lineItems = DiffLineProcessor.processChanges(changes)
        
        GeometryReader { geo in
            VStack(spacing: style.lineSpacing) {
                ForEach(lineItems) { item in
                    UnifiedLineView(
                        lineItem: item,
                        style: style,
                        showLineNumbers: style.showLineNumbers,
                        charactersPerLine: Self.charactersPerLine(in: geo.size.width, style: style)
                    )
                }
            }
            .padding(8)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
    
    static func charactersPerLine(in width: CGFloat, style: DiffStyle) -> Int? {
        guard style.wrapLongLines else { return nil }
        let gutterWidth: CGFloat = style.showLineNumbers ? 100 : 0
        return DiffMetrics.charactersPerLine(forWidth: width - 16 - gutterWidth)
    }
}

public struct UnifiedPatchView: View {
    let patch: StructuredPatch
    let style: DiffStyle
    
    public init(patch: StructuredPatch, style: DiffStyle = .default) {
        self.patch = patch
        self.style = style
    }
    
    public var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            fileHeaderView
            
            Divider()
            
            let lineItems = DiffLineProcessor.processHunks(patch.hunks)
            
            GeometryReader { geo in
                VStack(spacing: style.lineSpacing) {
                    ForEach(lineItems) { item in
                        UnifiedLineView(
                            lineItem: item,
                            style: style,
                            showLineNumbers: style.showLineNumbers,
                            charactersPerLine: UnifiedDiffView.charactersPerLine(in: geo.size.width, style: style)
                        )
                    }
                }
                .padding(8)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
    }
    
    private var fileHeaderView: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Image(systemName: "doc.text")
                    .foregroundColor(.secondary)
                Text("--- \(patch.oldFileName)")
                    .font(.system(.subheadline, design: .monospaced))
                    .foregroundColor(.red)
            }
            HStack {
                Image(systemName: "doc.text.fill")
                    .foregroundColor(.secondary)
                Text("+++ \(patch.newFileName)")
                    .font(.system(.subheadline, design: .monospaced))
                    .foregroundColor(.green)
            }
        }
        .padding(12)
        .background(Color.primary.opacity(0.05))
    }
}

public struct UnifiedPatchesView: View {
    let patches: [StructuredPatch]
    let style: DiffStyle
    
    public init(patches: [StructuredPatch], style: DiffStyle = .default) {
        self.patches = patches
        self.style = style
    }
    
    public var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                ForEach(patches) { patch in
                    UnifiedPatchView(patch: patch, style: style)
                }
            }
            .padding()
        }
    }
}

struct UnifiedLineView: View {
    let lineItem: DiffLineItem
    let style: DiffStyle
    let showLineNumbers: Bool
    var charactersPerLine: Int? = nil
    
    var body: some View {
        HStack(alignment: .top, spacing: 0) {
            if showLineNumbers {
                HStack(spacing: 0) {
                    LineNumberView(
                        number: lineItem.oldLineNumber,
                        background: style.lineNumberBackground,
                        text: style.lineNumberText
                    )
                    LineNumberView(
                        number: lineItem.newLineNumber,
                        background: style.lineNumberBackground,
                        text: style.lineNumberText
                    )
                }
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
        .background(lineBackground)
    }
    
    private var lineBackground: Color {
        switch lineItem.changeType {
        case .added:
            return style.addedLineBackground
        case .removed:
            return style.removedLineBackground
        case .unchanged:
            return .clear
        case .header:
            return style.lineNumberBackground
        }
    }
}

#Preview {
    let changes: [Change] = [
        Change(value: "Hello world\n", added: false, removed: false, count: 1),
        Change(value: "This is old text\n", added: false, removed: true, count: 1),
        Change(value: "This is new text\n", added: true, removed: false, count: 1),
        Change(value: "Goodbye!\n", added: false, removed: false, count: 1)
    ]
    
    UnifiedDiffView(changes: changes)
        .frame(width: 500, height: 300)
}