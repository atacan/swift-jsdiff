import Foundation

public struct DMPChange: Sendable, Codable, Equatable {
    public let operation: Int
    public let value: String
    
    public var isAddition: Bool { operation == 1 }
    public var isDeletion: Bool { operation == -1 }
    public var isUnchanged: Bool { operation == 0 }
    
    internal init(operation: Int, value: String) {
        self.operation = operation
        self.value = value
    }
    
    internal init?(from array: [Any]) {
        guard array.count >= 2,
              let operation = array[0] as? Int,
              let value = array[1] as? String else {
            return nil
        }
        self.init(operation: operation, value: value)
    }
}