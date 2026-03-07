import Foundation

public struct DiffCharsOptions: Sendable, Equatable {
    public var ignoreCase: Bool?
    public var maxEditLength: Int?
    public var timeout: TimeInterval?
    public var oneChangePerToken: Bool?
    
    public init(
        ignoreCase: Bool? = nil,
        maxEditLength: Int? = nil,
        timeout: TimeInterval? = nil,
        oneChangePerToken: Bool? = nil
    ) {
        self.ignoreCase = ignoreCase
        self.maxEditLength = maxEditLength
        self.timeout = timeout
        self.oneChangePerToken = oneChangePerToken
    }
    
    internal func toDictionary() -> [String: Any] {
        var dict: [String: Any] = [:]
        if let ignoreCase { dict["ignoreCase"] = ignoreCase }
        if let maxEditLength { dict["maxEditLength"] = maxEditLength }
        if let timeout { dict["timeout"] = Int(timeout * 1000) }
        if let oneChangePerToken { dict["oneChangePerToken"] = oneChangePerToken }
        return dict
    }
}

public struct DiffWordsOptions: Sendable, Equatable {
    public var ignoreCase: Bool?
    public var maxEditLength: Int?
    public var timeout: TimeInterval?
    public var oneChangePerToken: Bool?
    
    public init(
        ignoreCase: Bool? = nil,
        maxEditLength: Int? = nil,
        timeout: TimeInterval? = nil,
        oneChangePerToken: Bool? = nil
    ) {
        self.ignoreCase = ignoreCase
        self.maxEditLength = maxEditLength
        self.timeout = timeout
        self.oneChangePerToken = oneChangePerToken
    }
    
    internal func toDictionary() -> [String: Any] {
        var dict: [String: Any] = [:]
        if let ignoreCase { dict["ignoreCase"] = ignoreCase }
        if let maxEditLength { dict["maxEditLength"] = maxEditLength }
        if let timeout { dict["timeout"] = Int(timeout * 1000) }
        if let oneChangePerToken { dict["oneChangePerToken"] = oneChangePerToken }
        return dict
    }
}

public struct DiffLinesOptions: Sendable, Equatable {
    public var ignoreWhitespace: Bool?
    public var ignoreNewlineAtEof: Bool?
    public var stripTrailingCr: Bool?
    public var newlineIsToken: Bool?
    public var maxEditLength: Int?
    public var timeout: TimeInterval?
    public var oneChangePerToken: Bool?
    
    public init(
        ignoreWhitespace: Bool? = nil,
        ignoreNewlineAtEof: Bool? = nil,
        stripTrailingCr: Bool? = nil,
        newlineIsToken: Bool? = nil,
        maxEditLength: Int? = nil,
        timeout: TimeInterval? = nil,
        oneChangePerToken: Bool? = nil
    ) {
        self.ignoreWhitespace = ignoreWhitespace
        self.ignoreNewlineAtEof = ignoreNewlineAtEof
        self.stripTrailingCr = stripTrailingCr
        self.newlineIsToken = newlineIsToken
        self.maxEditLength = maxEditLength
        self.timeout = timeout
        self.oneChangePerToken = oneChangePerToken
    }
    
    internal func toDictionary() -> [String: Any] {
        var dict: [String: Any] = [:]
        if let ignoreWhitespace { dict["ignoreWhitespace"] = ignoreWhitespace }
        if let ignoreNewlineAtEof { dict["ignoreNewlineAtEof"] = ignoreNewlineAtEof }
        if let stripTrailingCr { dict["stripTrailingCr"] = stripTrailingCr }
        if let newlineIsToken { dict["newlineIsToken"] = newlineIsToken }
        if let maxEditLength { dict["maxEditLength"] = maxEditLength }
        if let timeout { dict["timeout"] = Int(timeout * 1000) }
        if let oneChangePerToken { dict["oneChangePerToken"] = oneChangePerToken }
        return dict
    }
}

public struct DiffSentencesOptions: Sendable, Equatable {
    public var maxEditLength: Int?
    public var timeout: TimeInterval?
    public var oneChangePerToken: Bool?
    
    public init(
        maxEditLength: Int? = nil,
        timeout: TimeInterval? = nil,
        oneChangePerToken: Bool? = nil
    ) {
        self.maxEditLength = maxEditLength
        self.timeout = timeout
        self.oneChangePerToken = oneChangePerToken
    }
    
    internal func toDictionary() -> [String: Any] {
        var dict: [String: Any] = [:]
        if let maxEditLength { dict["maxEditLength"] = maxEditLength }
        if let timeout { dict["timeout"] = Int(timeout * 1000) }
        if let oneChangePerToken { dict["oneChangePerToken"] = oneChangePerToken }
        return dict
    }
}

public struct DiffCssOptions: Sendable, Equatable {
    public var maxEditLength: Int?
    public var timeout: TimeInterval?
    public var oneChangePerToken: Bool?
    
    public init(
        maxEditLength: Int? = nil,
        timeout: TimeInterval? = nil,
        oneChangePerToken: Bool? = nil
    ) {
        self.maxEditLength = maxEditLength
        self.timeout = timeout
        self.oneChangePerToken = oneChangePerToken
    }
    
    internal func toDictionary() -> [String: Any] {
        var dict: [String: Any] = [:]
        if let maxEditLength { dict["maxEditLength"] = maxEditLength }
        if let timeout { dict["timeout"] = Int(timeout * 1000) }
        if let oneChangePerToken { dict["oneChangePerToken"] = oneChangePerToken }
        return dict
    }
}

public struct DiffJsonOptions: Sendable {
    public var undefinedReplacement: String?
    public var maxEditLength: Int?
    public var timeout: TimeInterval?
    public var oneChangePerToken: Bool?
    
    public init(
        undefinedReplacement: String? = nil,
        maxEditLength: Int? = nil,
        timeout: TimeInterval? = nil,
        oneChangePerToken: Bool? = nil
    ) {
        self.undefinedReplacement = undefinedReplacement
        self.maxEditLength = maxEditLength
        self.timeout = timeout
        self.oneChangePerToken = oneChangePerToken
    }
    
    internal func toDictionary() -> [String: Any] {
        var dict: [String: Any] = [:]
        if let undefinedReplacement { dict["undefinedReplacement"] = undefinedReplacement }
        if let maxEditLength { dict["maxEditLength"] = maxEditLength }
        if let timeout { dict["timeout"] = Int(timeout * 1000) }
        if let oneChangePerToken { dict["oneChangePerToken"] = oneChangePerToken }
        return dict
    }
}

public struct DiffArraysOptions: Sendable, Equatable {
    public var maxEditLength: Int?
    public var timeout: TimeInterval?
    public var oneChangePerToken: Bool?
    
    public init(
        maxEditLength: Int? = nil,
        timeout: TimeInterval? = nil,
        oneChangePerToken: Bool? = nil
    ) {
        self.maxEditLength = maxEditLength
        self.timeout = timeout
        self.oneChangePerToken = oneChangePerToken
    }
    
    internal func toDictionary() -> [String: Any] {
        var dict: [String: Any] = [:]
        if let maxEditLength { dict["maxEditLength"] = maxEditLength }
        if let timeout { dict["timeout"] = Int(timeout * 1000) }
        if let oneChangePerToken { dict["oneChangePerToken"] = oneChangePerToken }
        return dict
    }
}

public struct CreatePatchOptions: Sendable, Equatable {
    public var context: Int?
    public var ignoreWhitespace: Bool?
    public var stripTrailingCr: Bool?
    public var maxEditLength: Int?
    public var timeout: TimeInterval?
    
    public init(
        context: Int? = nil,
        ignoreWhitespace: Bool? = nil,
        stripTrailingCr: Bool? = nil,
        maxEditLength: Int? = nil,
        timeout: TimeInterval? = nil
    ) {
        self.context = context
        self.ignoreWhitespace = ignoreWhitespace
        self.stripTrailingCr = stripTrailingCr
        self.maxEditLength = maxEditLength
        self.timeout = timeout
    }
    
    internal func toDictionary() -> [String: Any] {
        var dict: [String: Any] = [:]
        if let context { dict["context"] = context }
        if let ignoreWhitespace { dict["ignoreWhitespace"] = ignoreWhitespace }
        if let stripTrailingCr { dict["stripTrailingCr"] = stripTrailingCr }
        if let maxEditLength { dict["maxEditLength"] = maxEditLength }
        if let timeout { dict["timeout"] = Int(timeout * 1000) }
        return dict
    }
}

public struct ApplyPatchOptions: Sendable, Equatable {
    public var fuzzFactor: Int?
    public var autoConvertLineEndings: Bool?
    
    public init(
        fuzzFactor: Int? = nil,
        autoConvertLineEndings: Bool? = nil
    ) {
        self.fuzzFactor = fuzzFactor
        self.autoConvertLineEndings = autoConvertLineEndings
    }
    
    internal func toDictionary() -> [String: Any] {
        var dict: [String: Any] = [:]
        if let fuzzFactor { dict["fuzzFactor"] = fuzzFactor }
        if let autoConvertLineEndings { dict["autoConvertLineEndings"] = autoConvertLineEndings }
        return dict
    }
}