//
//  MarkdownText.swift
//  AgenDa
//
//  Created by Gaoyang Wang on 2025-08-05.
//

import SwiftUI

struct MarkdownText: View {
    let content: String
    let isFromUser: Bool
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            ForEach(parseMarkdown(content), id: \.id) { element in
                renderElement(element)
            }
        }
    }
    
    private func renderElement(_ element: MarkdownElement) -> some View {
        Group {
            switch element.type {
            case .codeBlock(let language):
                CodeBlockView(code: element.content, language: language, isFromUser: isFromUser)
            case .inlineCode:
                Text(element.content)
                    .font(.system(.body, design: .monospaced))
                    .padding(.horizontal, 4)
                    .padding(.vertical, 2)
                    .background(Color(.systemGray6))
                    .cornerRadius(4)
            case .bold:
                Text(element.content)
                    .fontWeight(.bold)
            case .italic:
                Text(element.content)
                    .italic()
            case .text:
                Text(element.content)
            }
        }
    }
    
    private func parseMarkdown(_ text: String) -> [MarkdownElement] {
        var elements: [MarkdownElement] = []
        let lines = text.components(separatedBy: .newlines)
        var i = 0
        
        while i < lines.count {
            let line = lines[i]
            
            // Check for code blocks
            if line.hasPrefix("```") {
                let language = String(line.dropFirst(3)).trimmingCharacters(in: .whitespacesAndNewlines)
                var codeLines: [String] = []
                i += 1
                
                while i < lines.count && !lines[i].hasPrefix("```") {
                    codeLines.append(lines[i])
                    i += 1
                }
                
                if !codeLines.isEmpty {
                    elements.append(MarkdownElement(
                        type: .codeBlock(language: language.isEmpty ? nil : language),
                        content: codeLines.joined(separator: "\n")
                    ))
                }
            } else {
                // Parse inline elements
                elements.append(contentsOf: parseInlineElements(line))
            }
            
            i += 1
        }
        
        return elements
    }
    
    private func parseInlineElements(_ text: String) -> [MarkdownElement] {
        var elements: [MarkdownElement] = []
        var currentText = text
        
        // Simple regex patterns for inline elements
        let patterns: [(type: MarkdownElementType, pattern: String)] = [
            (.inlineCode, "`([^`]+)`"),
            (.bold, "\\*\\*([^*]+)\\*\\*"),
            (.italic, "\\*([^*]+)\\*")
        ]
        
        var hasMatches = true
        while hasMatches && !currentText.isEmpty {
            hasMatches = false
            var earliestMatch: (range: Range<String.Index>, type: MarkdownElementType, content: String)?
            
            for (type, pattern) in patterns {
                if let regex = try? NSRegularExpression(pattern: pattern),
                   let match = regex.firstMatch(in: currentText, range: NSRange(currentText.startIndex..., in: currentText)),
                   let matchRange = Range(match.range, in: currentText) {
                    
                    if earliestMatch == nil || matchRange.lowerBound < earliestMatch!.range.lowerBound {
                        let captureRange = Range(match.range(at: 1), in: currentText)!
                        earliestMatch = (matchRange, type, String(currentText[captureRange]))
                    }
                }
            }
            
            if let match = earliestMatch {
                // Add text before the match
                if match.range.lowerBound > currentText.startIndex {
                    let beforeText = String(currentText[currentText.startIndex..<match.range.lowerBound])
                    if !beforeText.isEmpty {
                        elements.append(MarkdownElement(type: .text, content: beforeText))
                    }
                }
                
                // Add the matched element
                elements.append(MarkdownElement(type: match.type, content: match.content))
                
                // Continue with the rest of the text
                currentText = String(currentText[match.range.upperBound...])
                hasMatches = true
            }
        }
        
        // Add remaining text
        if !currentText.isEmpty {
            elements.append(MarkdownElement(type: .text, content: currentText))
        }
        
        return elements.isEmpty ? [MarkdownElement(type: .text, content: text)] : elements
    }
}

struct MarkdownElement {
    let id = UUID()
    let type: MarkdownElementType
    let content: String
}

enum MarkdownElementType {
    case text
    case bold
    case italic
    case inlineCode
    case codeBlock(language: String?)
}

struct CodeBlockView: View {
    let code: String
    let language: String?
    let isFromUser: Bool
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            if let language = language, !language.isEmpty {
                HStack {
                    Text(language.uppercased())
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Spacer()
                    Button(action: copyCode) {
                        Image(systemName: "doc.on.doc")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
                .padding(.horizontal, 12)
                .padding(.top, 8)
                .padding(.bottom, 4)
            }
            
            ScrollView(.horizontal, showsIndicators: false) {
                Text(code)
                    .font(.system(.body, design: .monospaced))
                    .textSelection(.enabled)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .background(Color(.systemGray6))
        .cornerRadius(8)
    }
    
    private func copyCode() {
        #if os(iOS)
        UIPasteboard.general.string = code
        #elseif os(macOS)
        NSPasteboard.general.setString(code, forType: .string)
        #endif
    }
}

#Preview {
    VStack(spacing: 20) {
        MarkdownText(
            content: "Here's some **bold text** and *italic text* with `inline code`.",
            isFromUser: false
        )
        
        MarkdownText(
            content: """
            Here's a code block:
            
            ```swift
            func hello() {
                print("Hello, World!")
            }
            ```
            
            And some more text after.
            """,
            isFromUser: false
        )
    }
    .padding()
}