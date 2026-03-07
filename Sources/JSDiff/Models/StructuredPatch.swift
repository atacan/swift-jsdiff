public struct StructuredPatch: Sendable, Codable, Equatable, Identifiable {
    public let oldFileName: String
    public let newFileName: String
    public let oldHeader: String?
    public let newHeader: String?
    public let hunks: [Hunk]
    
    public var id: String {
        "\(oldFileName)->\(newFileName)"
    }
    
    internal init(oldFileName: String, newFileName: String, oldHeader: String?, newHeader: String?, hunks: [Hunk]) {
        self.oldFileName = oldFileName
        self.newFileName = newFileName
        self.oldHeader = oldHeader
        self.newHeader = newHeader
        self.hunks = hunks
    }
    
    internal init?(from jsValue: [String: Any]) {
        guard let oldFileName = jsValue["oldFileName"] as? String,
              let newFileName = jsValue["newFileName"] as? String,
              let hunksArray = jsValue["hunks"] as? [[String: Any]] else {
            return nil
        }
        
        let oldHeader = jsValue["oldHeader"] as? String
        let newHeader = jsValue["newHeader"] as? String
        let hunks = hunksArray.compactMap { Hunk(from: $0) }
        
        self.init(oldFileName: oldFileName, newFileName: newFileName, oldHeader: oldHeader, newHeader: newHeader, hunks: hunks)
    }
}