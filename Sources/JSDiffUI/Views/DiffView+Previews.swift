import SwiftUI
import JSDiff

// MARK: - Sample Data

private let shortChanges: [Change] = [
    Change(value: "Hello world\n", added: false, removed: false, count: 1),
    Change(value: "This is the old line\n", added: false, removed: true, count: 1),
    Change(value: "This is the new line\n", added: true, removed: false, count: 1),
    Change(value: "Unchanged context\n", added: false, removed: false, count: 1)
]

private let longLine = "This is a very long line of text that keeps going far beyond the visible width so that it must wrap onto multiple visual rows when wrapping is enabled."

private let longChanges: [Change] = [
    Change(value: "Short unchanged line\n", added: false, removed: false, count: 1),
    Change(value: longLine + "\n", added: false, removed: true, count: 1),
    Change(value: "A modified version of the long line — " + longLine + "\n", added: true, removed: false, count: 1),
    Change(value: "Another unchanged line at the end", added: false, removed: false, count: 1)
]

private let noNewlineChanges: [Change] = [
    Change(value: "Added text without trailing newline", added: true, removed: false, count: 1),
    Change(value: "Removed text without trailing newline", added: false, removed: true, count: 1)
]

// MARK: - Inline Style

#Preview("Inline · Default") {
    DiffView(changes: shortChanges, displayStyle: .inline)
        .frame(width: 600, height: 300)
}

#Preview("Inline · Wrapped") {
    DiffView(changes: longChanges, displayStyle: .inline)
        .wrapLines(true)
        .frame(width: 500, height: 400)
}

#Preview("Inline · Wrapped, No Line Numbers") {
    DiffView(changes: longChanges, displayStyle: .inline)
        .wrapLines(true)
        .showLineNumbers(false)
        .frame(width: 500, height: 400)
}

#Preview("Inline · Wrapped, Custom Marker") {
    DiffView(changes: longChanges, displayStyle: .inline)
        .wrapLines(true, marker: "… ")
        .frame(width: 450, height: 400)
}

// MARK: - Side by Side

#Preview("Side by Side · Default") {
    DiffView(changes: shortChanges, displayStyle: .sideBySide)
        .frame(width: 800, height: 300)
}

#Preview("Side by Side · Wrapped") {
    DiffView(changes: longChanges, displayStyle: .sideBySide)
        .wrapLines(true)
        .frame(width: 700, height: 450)
}

#Preview("Side by Side · Wrapped, Narrow Columns") {
    DiffView(changes: longChanges, displayStyle: .sideBySide)
        .wrapLines(true)
        .showLineNumbers(false)
        .frame(width: 520, height: 450)
}

#Preview("Side by Side · Wrapped, Dark Style") {
    DiffView(changes: longChanges, displayStyle: .sideBySide)
        .diffStyle(.dark)
        .wrapLines(true)
        .frame(width: 700, height: 450)
        .preferredColorScheme(.dark)
}

// MARK: - Unified

#Preview("Unified · Default") {
    DiffView(changes: shortChanges, displayStyle: .unified)
        .frame(width: 600, height: 300)
}

#Preview("Unified · Wrapped") {
    DiffView(changes: longChanges, displayStyle: .unified)
        .wrapLines(true)
        .frame(width: 550, height: 450)
}

#Preview("Unified · Wrapped, Small Measurement Font") {
    DiffView(changes: longChanges, displayStyle: .unified)
        .wrapLines(true)
        .wrapFontSize(11)
        .font(.system(size: 11, design: .monospaced))
        .frame(width: 550, height: 400)
}

#Preview("Unified · Wrapped, Colorful Style") {
    DiffView(changes: longChanges, displayStyle: .unified)
        .diffStyle(.colorful)
        .wrapLines(true)
        .frame(width: 550, height: 450)
}

#Preview("Unified · Wrapped, Minimal Style") {
    DiffView(changes: longChanges, displayStyle: .unified)
        .diffStyle(.minimal)
        .wrapLines(true)
        .frame(width: 550, height: 400)
}

// MARK: - Edge Cases

#Preview("Wrapped · No Trailing Newline") {
    DiffView(changes: noNewlineChanges, displayStyle: .unified)
        .wrapLines(true)
        .frame(width: 300, height: 300)
}

#Preview("Wrapped · Very Narrow (Hard Splits)") {
    DiffView(changes: longChanges, displayStyle: .unified)
        .wrapLines(true)
        .showLineNumbers(false)
        .frame(width: 160, height: 450)
}

#Preview("Wrapped · Single Long Word") {
    let changes: [Change] = [
        Change(value: "Short\n", added: false, removed: false, count: 1),
        Change(value: String(repeating: "supercalifragilistic", count: 6), added: true, removed: false, count: 1)
    ]
    DiffView(changes: changes, displayStyle: .unified)
        .wrapLines(true)
        .frame(width: 350, height: 350)
}

// MARK: - Patch Views

#Preview("Patch View · Wrapped") {
    let patch = StructuredPatch(
        oldFileName: "original.txt",
        newFileName: "modified.txt",
        oldHeader: "",
        newHeader: "",
        hunks: [
            Hunk(
                oldStart: 1, oldLines: 3, newStart: 1, newLines: 4,
                lines: [
                    " " + longLine,
                    "-" + longLine,
                    "+" + longLine + " (changed)",
                    "+Added tail line"
                ]
            )
        ]
    )
    PatchView(patch: patch)
        .wrapLines(true)
        .frame(width: 600, height: 400)
}
