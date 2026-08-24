import Testing
@testable import JSDiffUI

@Suite("Diff Line Wrapper")
struct DiffLineWrapperTests {
    
    @Test("Short text is not wrapped")
    func shortText() {
        let segments = DiffLineWrapper.wrap("hello", limit: 20)
        #expect(segments.count == 1)
        #expect(segments[0].text == "hello")
        #expect(!segments[0].isContinuation)
    }
    
    @Test("Wraps at word boundaries")
    func wrapsAtWordBoundaries() {
        let text = "the quick brown fox jumps over the lazy dog"
        let segments = DiffLineWrapper.wrap(text, limit: 20)
        
        #expect(segments.count > 1)
        // Same non-whitespace content overall (break points consume one space)
        let stripped = segments.map(\.text).joined().replacingOccurrences(of: " ", with: "")
        #expect(stripped == text.replacingOccurrences(of: " ", with: ""))
        // No segment should start or end with a space
        for segment in segments {
            #expect(!segment.text.hasPrefix(" "))
            #expect(!segment.text.hasSuffix(" "))
        }
        // Continuation flags
        #expect(!segments[0].isContinuation)
        for segment in segments.dropFirst() {
            #expect(segment.isContinuation)
        }
    }
    
    @Test("Hard-splits words longer than the limit")
    func longWords() {
        let segments = DiffLineWrapper.wrap("abcdefghijklmnop", limit: 5, marker: "")
        #expect(segments.count == 4)
        for segment in segments {
            #expect(segment.text.count <= 5)
        }
    }
    
    @Test("Marker length reduces continuation row capacity")
    func markerAccounting() {
        let text = String(repeating: "a", count: 100)
        let segments = DiffLineWrapper.wrap(text, limit: 10, marker: "↪ ")
        // First row: 10 chars; continuations: 8 chars each
        #expect(segments[0].text.count == 10)
        for segment in segments.dropFirst() where segment.id != segments.last?.id {
            #expect(segment.text.count == 8)
        }
    }
    
    @Test("Empty text yields single empty segment")
    func emptyText() {
        let segments = DiffLineWrapper.wrap("", limit: 10)
        #expect(segments.count == 1)
        #expect(segments[0].text.isEmpty)
    }
    
    @Test("Limit of one hard-splits per character")
    func tinyLimit() {
        let segments = DiffLineWrapper.wrap("abc", limit: 1)
        #expect(segments.count == 3)
    }
}
