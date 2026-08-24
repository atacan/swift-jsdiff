import SwiftUI
import JSDiff

public struct DiffView: View {
    let changes: [Change]
    var displayStyle: DiffDisplayStyle
    var style: DiffStyle
    
    public init(
        changes: [Change],
        displayStyle: DiffDisplayStyle = .inline,
        style: DiffStyle = .default
    ) {
        self.changes = changes
        self.displayStyle = displayStyle
        self.style = style
    }
    
    public var body: some View {
        Group {
            switch displayStyle {
            case .inline:
                InlineDiffView(changes: changes, style: style)
            case .sideBySide:
                SideBySideDiffView(changes: changes, style: style)
            case .unified:
                UnifiedDiffView(changes: changes, style: style)
            }
        }
    }
    
    public func displayStyle(_ style: DiffDisplayStyle) -> DiffView {
        var copy = self
        copy.displayStyle = style
        return copy
    }
    
    public func diffStyle(_ style: DiffStyle) -> DiffView {
        var copy = self
        copy.style = style
        return copy
    }
    
    public func showLineNumbers(_ show: Bool) -> DiffView {
        var copy = self
        copy.style = copy.style.withShowLineNumbers(show)
        return copy
    }
    
    /// Enables wrapping of long lines instead of letting the text truncate or overflow.
    public func wrapLines(_ wrap: Bool, marker: String? = nil) -> DiffView {
        var copy = self
        copy.style = copy.style.withWrapLongLines(wrap, marker: marker)
        return copy
    }
    
    /// Font size used by TextKit when measuring line breaks for wrapped lines.
    /// Leave `nil` to use the platform default body size.
    public func wrapFontSize(_ size: CGFloat?) -> DiffView {
        var copy = self
        copy.style = copy.style.withWrapFontSize(size)
        return copy
    }
    
    public func font(_ font: Font) -> DiffView {
        var copy = self
        copy.style = copy.style.withFont(font)
        return copy
    }
}

public struct PatchView: View {
    let patch: StructuredPatch
    var style: DiffStyle
    
    public init(patch: StructuredPatch, style: DiffStyle = .default) {
        self.patch = patch
        self.style = style
    }
    
    public var body: some View {
        UnifiedPatchView(patch: patch, style: style)
    }
    
    public func diffStyle(_ style: DiffStyle) -> PatchView {
        var copy = self
        copy.style = style
        return copy
    }
    
    public func wrapLines(_ wrap: Bool, marker: String? = nil) -> PatchView {
        var copy = self
        copy.style = copy.style.withWrapLongLines(wrap, marker: marker)
        return copy
    }
}

public struct PatchesView: View {
    let patches: [StructuredPatch]
    var style: DiffStyle
    
    public init(patches: [StructuredPatch], style: DiffStyle = .default) {
        self.patches = patches
        self.style = style
    }
    
    public var body: some View {
        UnifiedPatchesView(patches: patches, style: style)
    }
    
    public func diffStyle(_ style: DiffStyle) -> PatchesView {
        var copy = self
        copy.style = style
        return copy
    }
    
    public func wrapLines(_ wrap: Bool, marker: String? = nil) -> PatchesView {
        var copy = self
        copy.style = copy.style.withWrapLongLines(wrap, marker: marker)
        return copy
    }
}

public struct DiffStylePicker: View {
    @Binding var displayStyle: DiffDisplayStyle
    
    public init(displayStyle: Binding<DiffDisplayStyle>) {
        self._displayStyle = displayStyle
    }
    
    public var body: some View {
        Picker("Display Style", selection: $displayStyle) {
            ForEach(DiffDisplayStyle.allCases) { style in
                Label(style.displayName, systemImage: style.icon)
                    .tag(style)
            }
        }
        .pickerStyle(.segmented)
    }
}

#Preview("Diff View - Inline") {
    let changes: [Change] = [
        Change(value: "Hello ", added: false, removed: false, count: 1),
        Change(value: "world", added: false, removed: true, count: 1),
        Change(value: "Swift", added: true, removed: false, count: 1),
        Change(value: "!\n", added: false, removed: false, count: 1),
        Change(value: "This is a test line.\n", added: false, removed: false, count: 1),
        Change(value: "Old line to remove\n", added: false, removed: true, count: 1),
        Change(value: "New line added here\n", added: true, removed: false, count: 1),
        Change(value: "End of text", added: false, removed: false, count: 1)
    ]
    
    DiffView(changes: changes, displayStyle: .inline)
        .frame(width: 600, height: 400)
}

#Preview("Diff View - Side by Side") {
    let changes: [Change] = [
        Change(value: "Hello world\n", added: false, removed: false, count: 1),
        Change(value: "Old line\n", added: false, removed: true, count: 1),
        Change(value: "New line\n", added: true, removed: false, count: 1),
        Change(value: "Unchanged\n", added: false, removed: false, count: 1)
    ]
    
    DiffView(changes: changes, displayStyle: .sideBySide)
        .frame(width: 700, height: 400)
}

#Preview("Diff View - Unified") {
    let changes: [Change] = [
        Change(value: "Hello world\n", added: false, removed: false, count: 1),
        Change(value: "Old line\n", added: false, removed: true, count: 1),
        Change(value: "New line\n", added: true, removed: false, count: 1),
        Change(value: "Unchanged\n", added: false, removed: false, count: 1)
    ]
    
    DiffView(changes: changes, displayStyle: .unified)
        .frame(width: 500, height: 400)
}

#Preview("Diff View - Wrapped Lines") {
    let longLine = "This is a very long line of text that will wrap onto multiple visual rows when wrapping is enabled."
    let changes: [Change] = [
        Change(value: "Short unchanged line\n", added: false, removed: false, count: 1),
        Change(value: longLine + "\n", added: false, removed: true, count: 1),
        Change(value: "A modified " + longLine + "\n", added: true, removed: false, count: 1)
    ]
    
    DiffView(changes: changes, displayStyle: .unified)
        .wrapLines(true)
        .frame(width: 500, height: 400)
}