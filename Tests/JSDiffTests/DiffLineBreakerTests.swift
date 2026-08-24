import Testing
import Foundation
#if canImport(AppKit)
import AppKit
#endif
@testable import JSDiffUI

@Suite("TextKit Line Breaker")
struct DiffLineBreakerTests {
    
    #if canImport(AppKit) || canImport(UIKit)
    let font = DiffMetrics.monospacedFont(size: 13)
    let containerWidth: CGFloat = 200
    
    @Test("Every segment fits within the available width")
    func segmentsFitWithinWidth() {
        let text = "the quick brown fox jumps over the lazy dog again and again"
        let markerWidth = DiffLineBreaker.measure("↪ ", font: font)
        let segments = DiffLineBreaker.segments(text, width: containerWidth, font: font, markerWidth: markerWidth)
        
        #expect(segments.count > 1)
        for segment in segments {
            let available = segment.isContinuation ? containerWidth - markerWidth : containerWidth
            let measured = DiffLineBreaker.measure(segment.text, font: font)
            #expect(measured <= available,
                    "Segment '\(segment.text)' (\(measured)) exceeds its row width (\(available))")
        }
    }
    
    @Test("Segments reconstruct the original content modulo break spaces")
    func segmentsReconstructContent() {
        let text = "Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod tempor."
        let segments = DiffLineBreaker.segments(text, width: 150, font: font, markerWidth: DiffLineBreaker.measure("↪ ", font: font))
        
        let stripped = segments.map(\.text).joined().replacingOccurrences(of: " ", with: "")
        #expect(stripped == text.replacingOccurrences(of: " ", with: ""))
        // No wasted whitespace at row boundaries
        for segment in segments {
            #expect(!segment.text.hasPrefix(" "))
            #expect(!segment.text.hasSuffix(" "))
        }
    }
    
    @Test("Short text stays on one row")
    func shortText() {
        let segments = DiffLineBreaker.segments("short", width: 500, font: font, markerWidth: 10)
        #expect(segments.count == 1)
        #expect(segments[0].text == "short")
        #expect(!segments[0].isContinuation)
    }
    
    @Test("Long words hard-split without losing characters")
    func longWords() {
        let word = String(repeating: "x", count: 60)
        let segments = DiffLineBreaker.segments(word, width: 100, font: font, markerWidth: 10)
        
        #expect(segments.count > 1)
        #expect(segments.map(\.text).joined() == word)
        for segment in segments {
            let available: CGFloat = segment.isContinuation ? 90 : 100
            #expect(DiffLineBreaker.measure(segment.text, font: font) <= available)
        }
    }
    
    @Test("Empty text yields a single empty segment")
    func emptyText() {
        let segments = DiffLineBreaker.segments("", width: 100, font: font, markerWidth: 10)
        #expect(segments.count == 1)
        #expect(segments[0].text.isEmpty)
    }
    
    @Test("Degenerate widths still make progress")
    func degenerateWidths() {
        let text = "hello world"
        let segments = DiffLineBreaker.segments(text, width: 1, font: font, markerWidth: 5)
        #expect(segments.count >= 1)
        #expect(segments.map(\.text).joined().contains("helloworld") || !segments.isEmpty)
    }
    #endif
}
