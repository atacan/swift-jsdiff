# JSDiff

A Swift wrapper around [jsdiff](https://github.com/kpdecker/jsdiff) using JavaScriptCore. Provides text diffing, patch creation, and patch application capabilities.

## Requirements

- macOS 11.0+ / iOS 12.0+ / tvOS 12.0+ / visionOS 1.0+
- Swift 5.5+ (for actor-based concurrency)

## Installation

### Swift Package Manager

Add the following to your `Package.swift` dependencies:

```swift
dependencies: [
    .package(url: "https://github.com/your-repo/JSDiff.git", from: "1.0.0")
]
```

Or add it directly in Xcode:
1. File → Add Package Dependencies
2. Enter the repository URL
3. Select the version and add to your target

## Usage

### Initialization

```swift
import JSDiff

// JSDiff is an actor, so initialize it in an async context
let diff = await JSDiff()
```

### Character-Level Diff

```swift
let changes = await diff?.diffChars("abc", "adc")

for change in changes ?? [] {
    if change.isAdded {
        print("Added: \(change.value)")
    } else if change.isRemoved {
        print("Removed: \(change.value)")
    } else {
        print("Unchanged: \(change.value)")
    }
}
```

### Word-Level Diff

```swift
let changes = await diff?.diffWords("hello world", "hello there")
```

### Line-Level Diff

```swift
let oldText = """
line1
line2
line3
"""

let newText = """
line1
line2 modified
line3
"""

let changes = await diff?.diffLines(oldText, newText)
```

### Options

Each diff method accepts an options object:

```swift
// Character diff with case insensitivity
let options = DiffCharsOptions(ignoreCase: true)
let changes = await diff?.diffChars("ABC", "abc", options: options)

// Line diff with whitespace ignoring
let lineOptions = DiffLinesOptions(ignoreWhitespace: true, newlineIsToken: true)
let changes = await diff?.diffLines(oldText, newText, options: lineOptions)
```

### JSON Diff

Diff any `Encodable` types:

```swift
struct User: Codable {
    let name: String
    let age: Int
}

let oldUser = User(name: "Alice", age: 30)
let newUser = User(name: "Alice", age: 31)

let changes = try await diff?.diffJson(oldUser, newUser)
```

Or diff JSON strings directly:

```swift
let changes = await diff?.diffJson(#"{"name": "Alice"}"#, #"{"name": "Bob"}"#)
```

### Array Diff

```swift
let oldArray = ["a", "b", "c"]
let newArray = ["a", "x", "c"]

let changes = await diff?.diffArrays(oldArray, newArray)

for change in changes ?? [] {
    print("Value: \(change.value)")  // Array of strings
    print("Count: \(change.count)")
}
```

### Creating Patches

```swift
let patch = await diff?.createPatch(
    fileName: "example.txt",
    old: "old content\nline2",
    new: "new content\nline2"
)

print(patch)
// Output:
// --- example.txt
// +++ example.txt
// @@ -1,2 +1,2 @@
// -old content
// +new content
//  line2
```

Create patches for two different files:

```swift
let patch = await diff?.createTwoFilesPatch(
    oldFileName: "original.txt",
    newFileName: "modified.txt",
    old: oldContent,
    new: newContent
)
```

### Applying Patches

```swift
let original = "old content\nline2"
let patch = await diff?.createPatch(fileName: "file.txt", old: original, new: "new content\nline2")

let result = await diff?.applyPatch(original, patch: patch!)
print(result)  // "new content\nline2"
```

### Structured Patches

For programmatic access to patch data:

```swift
let structured = await diff?.structuredPatch(
    oldFileName: "old.txt",
    newFileName: "new.txt",
    old: oldContent,
    new: newContent
)

print(structured?.hunks.first?.oldStart)  // Starting line in old file
print(structured?.hunks.first?.lines)      // Changed lines
```

### Parsing Patches

```swift
let patchString = """
--- old.txt
+++ new.txt
@@ -1,3 +1,3 @@
 line1
-line2
+line2 modified
 line3
"""

let patches = await diff?.parsePatch(patchString)
```

### Reversing Patches

```swift
let reversed = await diff?.reversePatch(patchString)
```

### Converting Change Output

Convert changes to XML format:

```swift
let changes = await diff?.diffChars("abc", "adc")
let xml = await diff?.convertChangesToXML(changes ?? [])
// Output: <del>a</del><ins>a</ins><span>b</span>...
```

Convert to diff-match-patch format:

```swift
let dmp = await diff?.convertChangesToDMP(changes ?? [])
for change in dmp ?? [] {
    print("Operation: \(change.operation), Value: \(change.value)")
    // operation: 0 = unchanged, 1 = added, -1 = removed
}
```

## Thread Safety

`JSDiff` is implemented as a Swift actor, providing compile-time thread safety. All methods are isolated to the actor's context.

```swift
// Safe to use from multiple concurrent tasks
Task {
    let changes1 = await diff?.diffChars("a", "b")
}

Task {
    let changes2 = await diff?.diffWords("hello", "world")
}
```

## Change Object

```swift
public struct Change: Sendable, Codable, Equatable {
    public let value: String      // The text content
    public let added: Bool        // true if inserted
    public let removed: Bool      // true if deleted
    public let count: Int         // Number of tokens (chars/words/lines)
    
    public var isUnchanged: Bool  // true if neither added nor removed
    public var isAdded: Bool      // convenience property
    public var isRemoved: Bool    // convenience property
}
```

## Available Diff Methods

| Method | Token Type | Use Case |
|--------|------------|----------|
| `diffChars` | Characters | Fine-grained text comparison |
| `diffWords` | Words (ignoring whitespace) | Document editing |
| `diffWordsWithSpace` | Words + whitespace | Precise whitespace tracking |
| `diffLines` | Lines | File version comparison |
| `diffSentences` | Sentences | Paragraph-level changes |
| `diffCss` | CSS tokens | Stylesheet comparison |
| `diffJson` | JSON lines | API responses, config files |
| `diffArrays` | Custom arrays | Tokenized comparison |

## License

This package wraps [jsdiff](https://github.com/kpdecker/jsdiff) which is licensed under BSD-3-Clause. See `Sources/JSDiff/Resources/LICENSE` for details.

The Swift wrapper code is available under the MIT license.