import SwiftUI
import WebKit
import JSDiff

@main
struct JSDiffExamplesApp: App {
    var body: some Scene {
        WindowGroup {
            DiffPreviewView()
        }
        .windowStyle(.automatic)
        .defaultSize(width: 1200, height: 800)
    }
}

@MainActor
struct DiffPreviewView: View {
    @State private var jsDiff: JSDiff?
    @State private var selectedDiffType: DiffType = .chars
    @State private var oldText: String = "Hello World!\nThis is a test.\nAnother line here."
    @State private var newText: String = "Hello Swift!\nThis is a test.\nNew line added.\nAnother line modified."
    @State private var xmlOutput: String?
    
    enum DiffType: String, CaseIterable, Identifiable {
        case chars = "Characters"
        case words = "Words"
        case wordsWithSpace = "Words with Space"
        case lines = "Lines"
        case sentences = "Sentences"
        case css = "CSS"
        case json = "JSON"
        
        var id: String { rawValue }
    }
    
    var body: some View {
        VSplitView {
            VStack(alignment: .leading) {
                Picker("Diff Type", selection: $selectedDiffType) {
                    ForEach(DiffType.allCases) { type in
                        Text(type.rawValue).tag(type)
                    }
                }
                .pickerStyle(.segmented)
                .padding(.bottom, 8)
                
                HStack {
                    VStack(alignment: .leading) {
                        Text("Original")
                            .font(.headline)
                        TextEditor(text: $oldText)
                            .font(.system(.body, design: .monospaced))
                            .border(Color.gray.opacity(0.3))
                    }
                    VStack(alignment: .leading) {
                        Text("Modified")
                            .font(.headline)
                        TextEditor(text: $newText)
                            .font(.system(.body, design: .monospaced))
                            .border(Color.gray.opacity(0.3))
                    }
                }
            }
            .padding()
            .frame(minWidth: 400, maxWidth: .infinity)
            
            VStack(alignment: .leading) {
                Text("XML Output Preview")
                    .font(.headline)
                if let xml = xmlOutput {
                    WebView(htmlContent: wrapXMLInHTML(xml))
                        .border(Color.gray.opacity(0.3))
                } else {
                    Text("Initializing JSDiff...")
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
            }
            .padding()
            .frame(minWidth: 400, maxWidth: .infinity)
        }
        .task {
            jsDiff = await JSDiff()
            await updateXMLOutput()
        }
        .onChange(of: oldText) { _, _ in
            Task { await updateXMLOutput() }
        }
        .onChange(of: newText) { _, _ in
            Task { await updateXMLOutput() }
        }
        .onChange(of: selectedDiffType) { _, _ in
            Task { await updateXMLOutput() }
        }
    }
    
    func updateXMLOutput() async {
        guard let jsDiff else { 
            xmlOutput = nil
            return 
        }
        
        var changes: [Change]?
        
        switch selectedDiffType {
        case .chars:
            changes = await jsDiff.diffChars(oldText, newText)
        case .words:
            changes = await jsDiff.diffWords(oldText, newText)
        case .wordsWithSpace:
            changes = await jsDiff.diffWordsWithSpace(oldText, newText)
        case .lines:
            changes = await jsDiff.diffLines(oldText, newText)
        case .sentences:
            changes = await jsDiff.diffSentences(oldText, newText)
        case .css:
            changes = await jsDiff.diffCss(oldText, newText)
        case .json:
            changes = await jsDiff.diffJson(oldText, newText)
        }
        
        guard let changes else { 
            xmlOutput = nil
            return 
        }
        xmlOutput = await jsDiff.convertChangesToXML(changes)
    }
    
    func wrapXMLInHTML(_ xml: String) -> String {
        let css = """
        * {
            margin: 0;
            padding: 0;
        }
        html, body {
            background: #EEE;
            font: 12px sans-serif;
        }
        body {
            padding-top: 1.8em;
            -webkit-box-sizing: border-box;
            -moz-box-sizing: border-box;
            box-sizing: border-box;
        }
        html, body, table, tbody, tr, td, textarea, div {
            height: 100%
        }
        table {
            table-layout: fixed;
            width: 100%;
        }
        td {
            box-sizing:border-box;
            width: 33.3333%;
            padding: 3px 4px;
            border: 1px solid transparent;
        }
        td div, td textarea {
            overflow: auto;
            font: 1em monospace;
            width: 100%;
            resize: none;
        }
        h1 {
            display: inline;
            font-size: 100%;
        }
        del {
            text-decoration: none;
            color: #b30000;
            background: #fadad7;
        }
        ins {
            background: #eaf2c2;
            color: #406619;
            text-decoration: none;
        }
        .chunk-header {
            color: #8a008b;
            text-decoration: none;
        }

        #result {
            white-space: pre-wrap;
        }

        #settings {
            position: absolute;
            top: 0;
            left: 5px;
            right: 5px;
            height: 2em;
            line-height: 2em;
        }
        #settings label {
            margin-left: 1em;
        }

        .source {
            position: absolute;
            right: 1%;
            top: .2em;
        }

        textarea {
            background: #F9F9F9;
            border-color: #BBB #D9D9D9 #DDD;
            border-radius: 4px;
            outline: none;
        }
        textarea:focus {
            background: #FFF;
            border-color: #6699cc;
            box-shadow: 0 0 4px #2175c9;
        }

        @-moz-document url-prefix() {
            body {
                height: 99%;
            }
        }
        """
        
        return """
        <!DOCTYPE html>
        <html>
        <head>
        <meta charset="UTF-8">
        <style>
        \(css)
        </style>
        </head>
        <body>
        <div id="result">\(xml)</div>
        </body>
        </html>
        """
    }
}

struct WebView: NSViewRepresentable {
    let htmlContent: String
    
    func makeNSView(context: Context) -> WKWebView {
        let configuration = WKWebViewConfiguration()
        let webView = WKWebView(frame: .zero, configuration: configuration)
        webView.navigationDelegate = context.coordinator
        return webView
    }
    
    func updateNSView(_ webView: WKWebView, context: Context) {
        webView.loadHTMLString(htmlContent, baseURL: nil)
    }
    
    func makeCoordinator() -> Coordinator {
        Coordinator()
    }
    
    @MainActor
    class Coordinator: NSObject, WKNavigationDelegate {
        @MainActor
        func webView(_ webView: WKWebView, decidePolicyFor navigationAction: WKNavigationAction) async -> WKNavigationActionPolicy {
            .allow
        }
    }
}

extension String {
    func escapeHTML() -> String {
        self
            .replacingOccurrences(of: "&", with: "&amp;")
            .replacingOccurrences(of: "<", with: "&lt;")
            .replacingOccurrences(of: ">", with: "&gt;")
            .replacingOccurrences(of: "\"", with: "&quot;")
            .replacingOccurrences(of: "'", with: "&#39;")
    }
}

#Preview {
    DiffPreviewView()
}
