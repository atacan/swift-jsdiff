import Foundation

@available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, *)
extension JSDiff {
    
    public func convertChangesToXML(_ changes: [Change]) -> String? {
        guard let changesJson = try? JSONEncoder().encode(changes),
              let changesString = String(data: changesJson, encoding: .utf8) else {
            return nil
        }
        
        context.evaluateScript("var __changes = \(changesString)")
        defer { context.evaluateScript("delete __changes") }
        
        let changesValue = context.globalObject.objectForKeyedSubscript("__changes")
        let result = jsLib.invokeMethod("convertChangesToXML", withArguments: [changesValue as Any])
        
        return extractString(from: result)
    }
    
    public func convertChangesToDMP(_ changes: [Change]) -> [DMPChange]? {
        guard let changesJson = try? JSONEncoder().encode(changes),
              let changesString = String(data: changesJson, encoding: .utf8) else {
            return nil
        }
        
        context.evaluateScript("var __changes = \(changesString)")
        defer { context.evaluateScript("delete __changes") }
        
        let changesValue = context.globalObject.objectForKeyedSubscript("__changes")
        let result = jsLib.invokeMethod("convertChangesToDMP", withArguments: [changesValue as Any])
        
        guard let result, !result.isUndefined, !result.isNull else {
            return nil
        }
        
        guard let array = result.toArray() as? [[Any]] else {
            return nil
        }
        
        return array.compactMap { DMPChange(from: $0) }
    }
}