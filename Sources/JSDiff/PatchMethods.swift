import Foundation

@available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, *)
extension JSDiff {
    
    public func createPatch(
        fileName: String,
        old: String,
        new: String,
        oldHeader: String? = nil,
        newHeader: String? = nil,
        options: CreatePatchOptions = .init()
    ) -> String? {
        var args: [Any] = [fileName, old, new]
        if let oldHeader { args.append(oldHeader) }
        if let newHeader { args.append(newHeader) }
        if !options.toDictionary().isEmpty {
            args.append(options.toDictionary())
        }
        
        let result = invokeMethod("createPatch", withArguments: args)
        return extractString(from: result)
    }
    
    public func createTwoFilesPatch(
        oldFileName: String,
        newFileName: String,
        old: String,
        new: String,
        oldHeader: String? = nil,
        newHeader: String? = nil,
        options: CreatePatchOptions = .init()
    ) -> String? {
        var args: [Any] = [oldFileName, newFileName, old, new]
        if let oldHeader { args.append(oldHeader) }
        if let newHeader { args.append(newHeader) }
        if !options.toDictionary().isEmpty {
            args.append(options.toDictionary())
        }
        
        let result = invokeMethod("createTwoFilesPatch", withArguments: args)
        return extractString(from: result)
    }
    
    public func structuredPatch(
        oldFileName: String,
        newFileName: String,
        old: String,
        new: String,
        oldHeader: String? = nil,
        newHeader: String? = nil,
        options: CreatePatchOptions = .init()
    ) -> StructuredPatch? {
        var args: [Any] = [oldFileName, newFileName, old, new]
        if let oldHeader { args.append(oldHeader) }
        if let newHeader { args.append(newHeader) }
        if !options.toDictionary().isEmpty {
            args.append(options.toDictionary())
        }
        
        let result = invokeMethod("structuredPatch", withArguments: args)
        return extractStructuredPatch(from: result)
    }
    
    public func applyPatch(_ source: String, patch: String, options: ApplyPatchOptions = .init()) -> String? {
        let result = invokeMethod("applyPatch", withArguments: [source, patch, options.toDictionary()])
        return extractString(from: result)
    }
    
    public func applyPatch(_ source: String, structuredPatch: StructuredPatch, options: ApplyPatchOptions = .init()) -> String? {
        guard let patchJson = try? JSONEncoder().encode(structuredPatch),
              let patchString = String(data: patchJson, encoding: .utf8) else {
            return nil
        }
        
        context.evaluateScript("var __patch = \(patchString)")
        defer { context.evaluateScript("delete __patch") }
        
        let patchValue = context.globalObject.objectForKeyedSubscript("__patch")
        let result = jsLib.invokeMethod("applyPatch", withArguments: [source, patchValue as Any, options.toDictionary()])
        
        guard let result, !result.isUndefined, !result.isNull else {
            return nil
        }
        
        if result.isBoolean {
            let success = result.toBool()
            return success ? source : nil
        }
        
        return extractString(from: result)
    }
    
    public func parsePatch(_ diffString: String) -> [StructuredPatch] {
        let result = invokeMethod("parsePatch", withArguments: [diffString])
        return extractStructuredPatches(from: result)
    }
    
    public func reversePatch(_ patch: String) -> String? {
        let parsed = parsePatch(patch)
        guard let firstPatch = parsed.first,
              let reversed = reversePatch(firstPatch),
              let formatted = formatPatch(reversed) else {
            return nil
        }
        return formatted
    }
    
    public func reversePatch(_ structuredPatch: StructuredPatch) -> StructuredPatch? {
        guard let patchJson = try? JSONEncoder().encode(structuredPatch),
              let patchString = String(data: patchJson, encoding: .utf8) else {
            return nil
        }
        
        context.evaluateScript("var __patch = \(patchString)")
        defer { context.evaluateScript("delete __patch") }
        
        let patchValue = context.globalObject.objectForKeyedSubscript("__patch")
        let result = jsLib.invokeMethod("reversePatch", withArguments: [patchValue as Any])
        
        guard let result, !result.isUndefined, !result.isNull else {
            return nil
        }
        
        return extractStructuredPatch(from: result)
    }
    
    public func formatPatch(_ patch: StructuredPatch) -> String? {
        guard let patchJson = try? JSONEncoder().encode(patch),
              let patchString = String(data: patchJson, encoding: .utf8) else {
            return nil
        }
        
        context.evaluateScript("var __patch = \(patchString)")
        defer { context.evaluateScript("delete __patch") }
        
        let patchValue = context.globalObject.objectForKeyedSubscript("__patch")
        let result = jsLib.invokeMethod("formatPatch", withArguments: [patchValue as Any])
        
        return extractString(from: result)
    }
    
    public func formatPatch(_ patches: [StructuredPatch]) -> String? {
        guard let patchesJson = try? JSONEncoder().encode(patches),
              let patchesString = String(data: patchesJson, encoding: .utf8) else {
            return nil
        }
        
        context.evaluateScript("var __patches = \(patchesString)")
        defer { context.evaluateScript("delete __patches") }
        
        let patchesValue = context.globalObject.objectForKeyedSubscript("__patches")
        let result = jsLib.invokeMethod("formatPatch", withArguments: [patchesValue as Any])
        
        return extractString(from: result)
    }
}