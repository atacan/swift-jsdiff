public struct Hunk: Sendable, Codable, Equatable {
    public let oldStart: Int
    public let oldLines: Int
    public let newStart: Int
    public let newLines: Int
    public let lines: [String]
    
    internal init(oldStart: Int, oldLines: Int, newStart: Int, newLines: Int, lines: [String]) {
        self.oldStart = oldStart
        self.oldLines = oldLines
        self.newStart = newStart
        self.newLines = newLines
        self.lines = lines
    }
    
    internal init?(from jsValue: [String: Any]) {
        guard let oldStart = jsValue["oldStart"] as? Int,
              let oldLines = jsValue["oldLines"] as? Int,
              let newStart = jsValue["newStart"] as? Int,
              let newLines = jsValue["newLines"] as? Int,
              let lines = jsValue["lines"] as? [String] else {
            return nil
        }
        
        self.init(oldStart: oldStart, oldLines: oldLines, newStart: newStart, newLines: newLines, lines: lines)
    }
}