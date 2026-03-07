import Foundation
import JavaScriptCore

@available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, *)
public actor JSDiff {
    
    internal let jsLib: JSValue
    internal let context: JSContext
    
    public init?() {
        #if SWIFT_PACKAGE
        let bundle = Bundle.module
        #else
        let bundle = Bundle(for: JSDiff.self)
        #endif
        
        guard let jsPath = bundle.path(forResource: "diff.min", ofType: "js") else {
            return nil
        }
        
        guard let jsSource = try? String(contentsOfFile: jsPath, encoding: .utf8) else {
            return nil
        }
        
        guard let context = JSContext() else {
            return nil
        }
        
        #if DEBUG
        let consoleLog: @convention(block) (String) -> Void = { message in
            print("[JSDiff JS]: \(message)")
        }
        context.setObject(consoleLog, forKeyedSubscript: "swiftLog" as NSString)
        context.evaluateScript("""
            var console = {
                log: function() {
                    var args = Array.prototype.slice.call(arguments);
                    swiftLog(args.map(function(arg) {
                        return typeof arg === 'object' ? JSON.stringify(arg) : String(arg);
                    }).join(' '));
                },
                warn: function() { console.log('[WARN]', arguments); },
                error: function() { console.log('[ERROR]', arguments); }
            };
            """)
        #endif
        
        context.evaluateScript("var window = this; var self = this; var global = this;")
        context.evaluateScript(jsSource)
        
        guard let jsLib = context.globalObject.objectForKeyedSubscript("Diff"),
              !jsLib.isUndefined else {
            return nil
        }
        
        self.jsLib = jsLib
        self.context = context
    }
    
    internal func invokeMethod(_ methodName: String, withArguments arguments: [Any]) -> JSValue? {
        let result = jsLib.invokeMethod(methodName, withArguments: arguments)
        if result?.isUndefined == true || result?.isNull == true {
            return nil
        }
        return result
    }
    
    internal func extractChanges(from jsValue: JSValue?) -> [Change] {
        guard let jsValue, !jsValue.isUndefined, !jsValue.isNull else {
            return []
        }
        
        guard let array = jsValue.toArray() as? [[String: Any]] else {
            return []
        }
        
        return array.compactMap { Change(from: $0) }
    }
    
    internal func extractString(from jsValue: JSValue?) -> String? {
        guard let jsValue, !jsValue.isUndefined, !jsValue.isNull else {
            return nil
        }
        
        let str = jsValue.toString()
        guard str != "undefined" else {
            return nil
        }
        
        return str
    }
    
    internal func extractStructuredPatch(from jsValue: JSValue?) -> StructuredPatch? {
        guard let jsValue, !jsValue.isUndefined, !jsValue.isNull else {
            return nil
        }
        
        guard let dict = jsValue.toDictionary() as? [String: Any] else {
            return nil
        }
        
        return StructuredPatch(from: dict)
    }
    
    internal func extractStructuredPatches(from jsValue: JSValue?) -> [StructuredPatch] {
        guard let jsValue, !jsValue.isUndefined, !jsValue.isNull else {
            return []
        }
        
        guard let array = jsValue.toArray() as? [[String: Any]] else {
            return []
        }
        
        return array.compactMap { StructuredPatch(from: $0) }
    }
    
    internal func extractArrayChanges(from jsValue: JSValue?) -> [ArrayChange] {
        guard let jsValue, !jsValue.isUndefined, !jsValue.isNull else {
            return []
        }
        
        guard let array = jsValue.toArray() as? [[String: Any]] else {
            return []
        }
        
        return array.compactMap { ArrayChange(from: $0) }
    }
}