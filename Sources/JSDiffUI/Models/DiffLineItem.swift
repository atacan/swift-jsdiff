import Foundation
import JSDiff

public struct DiffLineItem: Identifiable, Sendable {
    public let id: UUID
    public let oldLineNumber: Int?
    public let newLineNumber: Int?
    public let content: String
    public let changeType: ChangeType
    
    public enum ChangeType: Sendable {
        case added
        case removed
        case unchanged
        case header
    }
    
    public init(
        id: UUID = UUID(),
        oldLineNumber: Int? = nil,
        newLineNumber: Int? = nil,
        content: String,
        changeType: ChangeType
    ) {
        self.id = id
        self.oldLineNumber = oldLineNumber
        self.newLineNumber = newLineNumber
        self.content = content
        self.changeType = changeType
    }
    
    public var isAdded: Bool {
        changeType == .added
    }
    
    public var isRemoved: Bool {
        changeType == .removed
    }
    
    public var isUnchanged: Bool {
        changeType == .unchanged
    }
}

public struct DiffLineProcessor: Sendable {
    public static func processChanges(_ changes: [Change]) -> [DiffLineItem] {
        var items: [DiffLineItem] = []
        var oldLineNum = 1
        var newLineNum = 1
        
        for change in changes {
            let lines = change.value.components(separatedBy: "\n")
            
            for (index, line) in lines.enumerated() {
                let isLastLine = index == lines.count - 1 && change.value.hasSuffix("\n") == false && line.isEmpty
                
                guard !isLastLine else { continue }
                
                let content = line.hasSuffix("\n") ? String(line.dropLast()) : line
                
                let changeType: DiffLineItem.ChangeType
                var oldNum: Int? = nil
                var newNum: Int? = nil
                
                if change.isAdded {
                    changeType = .added
                    newNum = newLineNum
                    newLineNum += 1
                } else if change.isRemoved {
                    changeType = .removed
                    oldNum = oldLineNum
                    oldLineNum += 1
                } else {
                    changeType = .unchanged
                    oldNum = oldLineNum
                    newNum = newLineNum
                    oldLineNum += 1
                    newLineNum += 1
                }
                
                items.append(DiffLineItem(
                    oldLineNumber: oldNum,
                    newLineNumber: newNum,
                    content: content,
                    changeType: changeType
                ))
            }
        }
        
        return items
    }
    
    public static func processHunks(_ hunks: [Hunk]) -> [DiffLineItem] {
        var items: [DiffLineItem] = []
        
        for hunk in hunks {
            items.append(DiffLineItem(
                content: "@@ -\(hunk.oldStart),\(hunk.oldLines) +\(hunk.newStart),\(hunk.newLines) @@",
                changeType: .header
            ))
            
            var oldLine = hunk.oldStart
            var newLine = hunk.newStart
            
            for line in hunk.lines {
                let changeType: DiffLineItem.ChangeType
                var oldNum: Int? = nil
                var newNum: Int? = nil
                
                if line.hasPrefix("+") {
                    changeType = .added
                    newNum = newLine
                    newLine += 1
                } else if line.hasPrefix("-") {
                    changeType = .removed
                    oldNum = oldLine
                    oldLine += 1
                } else {
                    changeType = .unchanged
                    oldNum = oldLine
                    newNum = newLine
                    oldLine += 1
                    newLine += 1
                }
                
                items.append(DiffLineItem(
                    oldLineNumber: oldNum,
                    newLineNumber: newNum,
                    content: String(line.dropFirst()),
                    changeType: changeType
                ))
            }
        }
        
        return items
    }
}