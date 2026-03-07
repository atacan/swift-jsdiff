import Foundation

public struct ArrayChange: Sendable, Equatable {
    public let value: [String]
    public let added: Bool
    public let removed: Bool
    public let count: Int
    
    public var isUnchanged: Bool {
        !added && !removed
    }
    
    public var isAdded: Bool {
        added
    }
    
    public var isRemoved: Bool {
        removed
    }
    
    internal init(value: [String], added: Bool, removed: Bool, count: Int) {
        self.value = value
        self.added = added
        self.removed = removed
        self.count = count
    }
    
    internal init?(from jsValue: [String: Any]) {
        guard let value = jsValue["value"] as? [String] else { return nil }
        let added = jsValue["added"] as? Bool ?? false
        let removed = jsValue["removed"] as? Bool ?? false
        let count = jsValue["count"] as? Int ?? value.count
        
        self.init(value: value, added: added, removed: removed, count: count)
    }
}