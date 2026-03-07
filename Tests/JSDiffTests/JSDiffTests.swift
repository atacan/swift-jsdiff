import Testing
@testable import JSDiff

@Suite("JSDiff Tests")
struct JSDiffTests {
    
    @Suite("Initialization")
    struct InitializationTests {
        @Test("Initialize successfully")
        func initSuccess() async {
            let diff = await JSDiff()
            #expect(diff != nil, "JSDiff should initialize successfully")
        }
    }
    
    @Suite("Character Diff")
    struct DiffCharsTests {
        @Test("Diff simple strings")
        func diffSimple() async {
            guard let diff = await JSDiff() else {
                Issue.record("Failed to initialize JSDiff")
                return
            }
            
            let changes = await diff.diffChars("abc", "abd")
            #expect(changes.count == 3, "Should have 3 changes")
        }
        
        @Test("Diff identical strings")
        func diffIdentical() async {
            guard let diff = await JSDiff() else {
                Issue.record("Failed to initialize JSDiff")
                return
            }
            
            let changes = await diff.diffChars("hello", "hello")
            #expect(changes.count == 1, "Should have 1 change for identical strings")
            #expect(changes.first?.isUnchanged == true, "Should be unchanged")
        }
        
        @Test("Diff with ignoreCase")
        func diffIgnoreCase() async {
            guard let diff = await JSDiff() else {
                Issue.record("Failed to initialize JSDiff")
                return
            }
            
            let options = DiffCharsOptions(ignoreCase: true)
            let changes = await diff.diffChars("ABC", "abc", options: options)
            
            let unchanged = changes.filter { $0.isUnchanged }
            #expect(unchanged.count == 1, "All characters should be considered equal with ignoreCase")
        }
    }
    
    @Suite("Word Diff")
    struct DiffWordsTests {
        @Test("Diff words")
        func diffWords() async {
            guard let diff = await JSDiff() else {
                Issue.record("Failed to initialize JSDiff")
                return
            }
            
            let changes = await diff.diffWords("hello world", "hello there")
            #expect(!changes.isEmpty, "Should have changes")
        }
        
        @Test("Diff words with space")
        func diffWordsWithSpace() async {
            guard let diff = await JSDiff() else {
                Issue.record("Failed to initialize JSDiff")
                return
            }
            
            let changes = await diff.diffWordsWithSpace("hello  world", "hello world")
            #expect(!changes.isEmpty, "Should have changes")
        }
    }
    
    @Suite("Line Diff")
    struct DiffLinesTests {
        @Test("Diff lines")
        func diffLines() async {
            guard let diff = await JSDiff() else {
                Issue.record("Failed to initialize JSDiff")
                return
            }
            
            let old = "line1\nline2\nline3"
            let new = "line1\nline2 modified\nline3"
            let changes = await diff.diffLines(old, new)
            
            #expect(!changes.isEmpty, "Should have changes")
        }
        
        @Test("Diff lines with newlineIsToken")
        func diffLinesWithNewlineToken() async {
            guard let diff = await JSDiff() else {
                Issue.record("Failed to initialize JSDiff")
                return
            }
            
            let options = DiffLinesOptions(newlineIsToken: true)
            let changes = await diff.diffLines("a\nb", "a\nb\n", options: options)
            #expect(!changes.isEmpty, "Should have changes")
        }
    }
    
    @Suite("Sentence Diff")
    struct DiffSentencesTests {
        @Test("Diff sentences")
        func diffSentences() async {
            guard let diff = await JSDiff() else {
                Issue.record("Failed to initialize JSDiff")
                return
            }
            
            let old = "Hello world. How are you?"
            let new = "Hello there. How are you?"
            let changes = await diff.diffSentences(old, new)
            
            #expect(!changes.isEmpty, "Should have changes")
        }
    }
    
    @Suite("CSS Diff")
    struct DiffCssTests {
        @Test("Diff CSS")
        func diffCss() async {
            guard let diff = await JSDiff() else {
                Issue.record("Failed to initialize JSDiff")
                return
            }
            
            let old = ".test { color: red; }"
            let new = ".test { color: blue; }"
            let changes = await diff.diffCss(old, new)
            
            #expect(!changes.isEmpty, "Should have changes")
        }
    }
    
    @Suite("JSON Diff")
    struct DiffJsonTests {
        @Test("Diff JSON strings")
        func diffJsonStrings() async {
            guard let diff = await JSDiff() else {
                Issue.record("Failed to initialize JSDiff")
                return
            }
            
            let old = #"{"name": "Alice", "age": 30}"#
            let new = #"{"name": "Alice", "age": 31}"#
            let changes = await diff.diffJson(old, new)
            
            #expect(!changes.isEmpty, "Should have changes")
        }
        
        @Test("Diff encodable objects")
        func diffEncodable() async throws {
            guard let diff = await JSDiff() else {
                Issue.record("Failed to initialize JSDiff")
                return
            }
            
            struct Person: Codable, Equatable {
                let name: String
                let age: Int
            }
            
            let old = Person(name: "Alice", age: 30)
            let new = Person(name: "Alice", age: 31)
            
            let changes = try await diff.diffJson(old, new)
            #expect(!changes.isEmpty, "Should have changes")
        }
    }
    
    @Suite("Array Diff")
    struct DiffArraysTests {
        @Test("Diff string arrays")
        func diffArrays() async {
            guard let diff = await JSDiff() else {
                Issue.record("Failed to initialize JSDiff")
                return
            }
            
            let old = ["a", "b", "c"]
            let new = ["a", "x", "c"]
            let changes = await diff.diffArrays(old, new)
            
            #expect(!changes.isEmpty, "Should have changes")
        }
    }
    
    @Suite("Patch Methods")
    struct PatchTests {
        @Test("Create patch")
        func createPatch() async {
            guard let diff = await JSDiff() else {
                Issue.record("Failed to initialize JSDiff")
                return
            }
            
            let old = "line1\nline2\nline3"
            let new = "line1\nline2 modified\nline3"
            
            let patch = await diff.createPatch(fileName: "test.txt", old: old, new: new)
            #expect(patch != nil, "Should create a patch")
            #expect(patch?.contains("test.txt") == true, "Patch should contain filename")
        }
        
        @Test("Create two files patch")
        func createTwoFilesPatch() async {
            guard let diff = await JSDiff() else {
                Issue.record("Failed to initialize JSDiff")
                return
            }
            
            let old = "old content"
            let new = "new content"
            
            let patch = await diff.createTwoFilesPatch(
                oldFileName: "old.txt",
                newFileName: "new.txt",
                old: old,
                new: new
            )
            #expect(patch != nil, "Should create a patch")
            #expect(patch?.contains("old.txt") == true, "Patch should contain old filename")
            #expect(patch?.contains("new.txt") == true, "Patch should contain new filename")
        }
        
        @Test("Apply patch")
        func applyPatch() async {
            guard let diff = await JSDiff() else {
                Issue.record("Failed to initialize JSDiff")
                return
            }
            
            let old = "line1\nline2\nline3"
            let new = "line1\nline2 modified\nline3"
            
            let patch = await diff.createPatch(fileName: "test.txt", old: old, new: new)
            #expect(patch != nil, "Should create a patch")
            
            let result = await diff.applyPatch(old, patch: patch!)
            #expect(result == new, "Applied patch should produce new content")
        }
        
        @Test("Structured patch")
        func structuredPatch() async {
            guard let diff = await JSDiff() else {
                Issue.record("Failed to initialize JSDiff")
                return
            }
            
            let old = "line1\nline2\nline3"
            let new = "line1\nline2 modified\nline3"
            
            let patch = await diff.structuredPatch(
                oldFileName: "old.txt",
                newFileName: "new.txt",
                old: old,
                new: new
            )
            #expect(patch != nil, "Should create structured patch")
            #expect(patch?.oldFileName == "old.txt", "Old filename should match")
            #expect(patch?.newFileName == "new.txt", "New filename should match")
            #expect(patch?.hunks.isEmpty == false, "Should have hunks")
        }
        
        @Test("Parse patch")
        func parsePatch() async {
            guard let diff = await JSDiff() else {
                Issue.record("Failed to initialize JSDiff")
                return
            }
            
            let patchString = """
                --- old.txt
                +++ new.txt
                @@ -1,3 +1,3 @@
                 line1
                -line2
                +line2 modified
                 line3
                """
            
            let patches = await diff.parsePatch(patchString)
            #expect(patches.count == 1, "Should parse one patch")
            #expect(patches.first?.hunks.isEmpty == false, "Should have hunks")
        }
        
        @Test("Reverse patch")
        func reversePatch() async {
            guard let diff = await JSDiff() else {
                Issue.record("Failed to initialize JSDiff")
                return
            }
            
            let old = "line1\nline2\nline3"
            let new = "line1\nline2 modified\nline3"
            
            let patch = await diff.createPatch(fileName: "test.txt", old: old, new: new)
            #expect(patch != nil, "Should create a patch")
            
            let reversed = await diff.reversePatch(patch!)
            #expect(reversed != nil, "Should reverse the patch")
        }
    }
    
    @Suite("Conversion Methods")
    struct ConversionTests {
        @Test("Convert to XML")
        func convertToXML() async {
            guard let diff = await JSDiff() else {
                Issue.record("Failed to initialize JSDiff")
                return
            }
            
            let changes = await diff.diffChars("abc", "abd")
            let xml = await diff.convertChangesToXML(changes)
            
            #expect(xml != nil, "Should convert to XML")
            #expect(xml?.contains("<") == true, "XML should contain tags")
        }
        
        @Test("Convert to DMP")
        func convertToDMP() async {
            guard let diff = await JSDiff() else {
                Issue.record("Failed to initialize JSDiff")
                return
            }
            
            let changes = await diff.diffChars("abc", "abd")
            let dmp = await diff.convertChangesToDMP(changes)
            
            #expect(dmp != nil, "Should convert to DMP format")
            #expect(dmp?.isEmpty == false, "DMP output should not be empty")
        }
    }
    
    @Suite("Change Model")
    struct ChangeModelTests {
        @Test("Change properties")
        func changeProperties() {
            let change = Change(value: "test", added: true, removed: false, count: 4)
            
            #expect(change.value == "test")
            #expect(change.added == true)
            #expect(change.removed == false)
            #expect(change.count == 4)
            #expect(change.isAdded == true)
            #expect(change.isRemoved == false)
            #expect(change.isUnchanged == false)
        }
        
        @Test("Unchanged state")
        func unchangedState() {
            let change = Change(value: "test", added: false, removed: false, count: 4)
            
            #expect(change.isUnchanged == true)
            #expect(change.isAdded == false)
            #expect(change.isRemoved == false)
        }
    }
    
    @Suite("Edge Cases")
    struct EdgeCaseTests {
        @Test("Empty strings")
        func emptyStrings() async {
            guard let diff = await JSDiff() else {
                Issue.record("Failed to initialize JSDiff")
                return
            }
            
            let changes = await diff.diffChars("", "")
            #expect(changes.isEmpty, "Empty strings should produce no changes")
        }
        
        @Test("Very different strings")
        func veryDifferent() async {
            guard let diff = await JSDiff() else {
                Issue.record("Failed to initialize JSDiff")
                return
            }
            
            let changes = await diff.diffChars("aaa", "bbb")
            
            let removed = changes.filter { $0.isRemoved }
            let added = changes.filter { $0.isAdded }
            
            #expect(removed.count >= 1, "Should have removals")
            #expect(added.count >= 1, "Should have additions")
        }
        
        @Test("Unicode characters")
        func unicodeCharacters() async {
            guard let diff = await JSDiff() else {
                Issue.record("Failed to initialize JSDiff")
                return
            }
            
            let changes = await diff.diffChars("hello 👋", "hello 🌍")
            #expect(!changes.isEmpty, "Should handle unicode")
        }
    }
}