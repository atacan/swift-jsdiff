import Foundation

@available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, *)
extension JSDiff {
    
    public func diffChars(_ old: String, _ new: String, options: DiffCharsOptions = .init()) -> [Change] {
        let result = invokeMethod("diffChars", withArguments: [old, new, options.toDictionary()])
        return extractChanges(from: result)
    }
    
    public func diffWords(_ old: String, _ new: String, options: DiffWordsOptions = .init()) -> [Change] {
        let result = invokeMethod("diffWords", withArguments: [old, new, options.toDictionary()])
        return extractChanges(from: result)
    }
    
    public func diffWordsWithSpace(_ old: String, _ new: String, options: DiffWordsOptions = .init()) -> [Change] {
        let result = invokeMethod("diffWordsWithSpace", withArguments: [old, new, options.toDictionary()])
        return extractChanges(from: result)
    }
    
    public func diffLines(_ old: String, _ new: String, options: DiffLinesOptions = .init()) -> [Change] {
        let result = invokeMethod("diffLines", withArguments: [old, new, options.toDictionary()])
        return extractChanges(from: result)
    }
    
    public func diffSentences(_ old: String, _ new: String, options: DiffSentencesOptions = .init()) -> [Change] {
        let result = invokeMethod("diffSentences", withArguments: [old, new, options.toDictionary()])
        return extractChanges(from: result)
    }
    
    public func diffCss(_ old: String, _ new: String, options: DiffCssOptions = .init()) -> [Change] {
        let result = invokeMethod("diffCss", withArguments: [old, new, options.toDictionary()])
        return extractChanges(from: result)
    }
    
    public func diffJson(_ old: String, _ new: String, options: DiffJsonOptions = .init()) -> [Change] {
        let result = invokeMethod("diffJson", withArguments: [old, new, options.toDictionary()])
        return extractChanges(from: result)
    }
    
    public func diffJson<T: Encodable>(_ old: T, _ new: T, options: DiffJsonOptions = .init()) throws -> [Change] {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys, .prettyPrinted]
        
        let oldData = try encoder.encode(old)
        let newData = try encoder.encode(new)
        
        guard let oldString = String(data: oldData, encoding: .utf8),
              let newString = String(data: newData, encoding: .utf8) else {
            throw JSDiffError.encodingFailed
        }
        
        return diffJson(oldString, newString, options: options)
    }
    
    public func diffArrays(_ old: [String], _ new: [String], options: DiffArraysOptions = .init()) -> [ArrayChange] {
        let result = invokeMethod("diffArrays", withArguments: [old, new, options.toDictionary()])
        return extractArrayChanges(from: result)
    }
    
    public func diff(_ type: DiffType, _ old: String, _ new: String) -> [Change] {
        switch type {
        case .chars:
            return diffChars(old, new)
        case .words:
            return diffWords(old, new)
        case .wordsWithSpace:
            return diffWordsWithSpace(old, new)
        case .lines:
            return diffLines(old, new)
        case .sentences:
            return diffSentences(old, new)
        case .css:
            return diffCss(old, new)
        case .json:
            return diffJson(old, new)
        }
    }
}

public enum JSDiffError: Error, Sendable {
    case encodingFailed
    case patchApplicationFailed
    case invalidInput
}