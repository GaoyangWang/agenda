//
//  OnDeviceAIService.swift
//  AgenDa
//
//  Created by Gaoyang Wang on 2025-08-05.
//

import Foundation
import NaturalLanguage

class OnDeviceAIService {
    private let conversationHistory: NSMutableArray = NSMutableArray()
    private let codeTemplates = CodeTemplateManager()
    private let knowledgeBase = LocalKnowledgeBase()
    
    func generateResponse(for prompt: String) async -> String {
        // Add to conversation history
        conversationHistory.add(["user": prompt, "timestamp": Date()])
        
        let lowercasePrompt = prompt.lowercased()
        let response = await generateContextualResponse(for: prompt, lowercased: lowercasePrompt)
        
        // Add response to history
        conversationHistory.add(["assistant": response, "timestamp": Date()])
        
        // Keep only last 20 messages for memory efficiency
        if conversationHistory.count > 20 {
            conversationHistory.removeObject(at: 0)
        }
        
        return response
    }
    
    private func generateContextualResponse(for prompt: String, lowercased: String) async -> String {
        
        // Detect Chinese language
        let containsChinese = containsChineseCharacters(prompt)
        
        // Greetings and introductions
        if lowercased.contains("hello") || lowercased.contains("hi") || lowercased.contains("hey") || 
           prompt.contains("你好") || prompt.contains("您好") || prompt.contains("嗨") {
            if containsChinese {
                let chineseGreetings = [
                    "您好！我是您的隐私保护本地AI助手。我们的所有对话都保存在您的iPhone上。今天我可以为您做些什么？",
                    "你好！我完全在您的设备上运行，保证完全隐私。您想探索什么？",
                    "嗨！我是您的个人AI助手，可以离线工作。我可以帮您什么吗？"
                ]
                return chineseGreetings.randomElement() ?? chineseGreetings[0]
            } else {
                let greetings = [
                    "Hello! I'm your privacy-focused on-device AI assistant. Everything we discuss stays on your iPhone. How can I help you today?",
                    "Hi there! I'm running entirely on your device for complete privacy. What would you like to explore?",
                    "Hey! I'm your personal AI assistant that works offline. What can I help you with?"
                ]
                return greetings.randomElement() ?? greetings[0]
            }
        }
        
        // Programming and development (Chinese and English)
        if lowercased.contains("swift") || lowercased.contains("ios") || lowercased.contains("xcode") ||
           prompt.contains("Swift") || prompt.contains("iOS") || prompt.contains("应用开发") || prompt.contains("苹果开发") {
            return codeTemplates.getSwiftHelp(for: prompt, inChinese: containsChinese)
        }
        
        if lowercased.contains("python") || prompt.contains("Python") || prompt.contains("蟒蛇") {
            return codeTemplates.getPythonHelp(for: prompt, inChinese: containsChinese)
        }
        
        if lowercased.contains("javascript") || lowercased.contains("js") || 
           prompt.contains("JavaScript") || prompt.contains("JS") || prompt.contains("网页开发") {
            return codeTemplates.getJavaScriptHelp(for: prompt, inChinese: containsChinese)
        }
        
        if lowercased.contains("code") || lowercased.contains("programming") || lowercased.contains("function") ||
           prompt.contains("代码") || prompt.contains("编程") || prompt.contains("函数") || prompt.contains("程序") {
            return codeTemplates.getGeneralCodingHelp(for: prompt, inChinese: containsChinese)
        }
        
        // Time and date (Chinese and English)
        if lowercased.contains("time") || lowercased.contains("date") || lowercased.contains("today") ||
           prompt.contains("时间") || prompt.contains("日期") || prompt.contains("今天") || prompt.contains("现在") {
            let formatter = DateFormatter()
            formatter.dateStyle = .full
            formatter.timeStyle = .short
            if containsChinese {
                formatter.locale = Locale(identifier: "zh_CN")
                return "📅 当前日期和时间：\(formatter.string(from: Date()))"
            } else {
                return "📅 Current date and time: \(formatter.string(from: Date()))"
            }
        }
        
        // Weather (Chinese and English)
        if lowercased.contains("weather") || prompt.contains("天气") || prompt.contains("气温") {
            if containsChinese {
                return "🌤️ 我无法查看实时天气数据，但您可以询问Siri或查看天气应用。如果您想开发天气应用，我可以帮您集成天气API！"
            } else {
                return "🌤️ I can't check live weather data, but you can ask Siri or check your Weather app. For coding weather apps, I can help you integrate weather APIs!"
            }
        }
        
        // Math and calculations (Chinese and English)
        if lowercased.contains("calculate") || lowercased.contains("math") || containsNumbers(lowercased) ||
           prompt.contains("计算") || prompt.contains("数学") || prompt.contains("算") {
            return handleMathQuery(prompt, inChinese: containsChinese)
        }
        
        // App development help (Chinese and English)
        if (lowercased.contains("app") && (lowercased.contains("build") || lowercased.contains("create") || lowercased.contains("develop"))) ||
           (prompt.contains("应用") && (prompt.contains("开发") || prompt.contains("创建") || prompt.contains("构建"))) ||
           prompt.contains("手机应用") || prompt.contains("移动应用") {
            return knowledgeBase.getAppDevelopmentAdvice(for: prompt, inChinese: containsChinese)
        }
        
        // UI/UX questions (Chinese and English)
        if lowercased.contains("ui") || lowercased.contains("design") || lowercased.contains("interface") ||
           prompt.contains("界面") || prompt.contains("设计") || prompt.contains("UI") || prompt.contains("用户界面") {
            return knowledgeBase.getUIDesignAdvice(for: prompt, inChinese: containsChinese)
        }
        
        // Help and capabilities (Chinese and English)
        if lowercased.contains("help") || lowercased.contains("what can you do") ||
           prompt.contains("帮助") || prompt.contains("你能做什么") || prompt.contains("功能") {
            if containsChinese {
                return """
                🤖 我是您的本地AI助手！我可以帮助您：
                
                **🔒 隐私优先**：所有内容都在您的iPhone上运行 - 不会向服务器发送数据
                
                **💻 编程帮助**：
                • Swift/iOS开发
                • Python、JavaScript基础
                • 代码示例和调试
                
                **📱 应用开发**：
                • SwiftUI教程
                • iOS最佳实践
                • UI/UX指导
                
                **🧮 快速任务**：
                • 基础数学计算
                • 时间和日期信息
                • 文本分析
                
                **💬 对话**：关于技术、编程和一般话题的自然聊天
                
                您想探索什么？
                """
            } else {
                return """
                🤖 I'm your on-device AI assistant! I can help with:
                
                **🔒 Privacy First**: Everything runs on your iPhone - no data sent to servers
                
                **💻 Programming**: 
                • Swift/iOS development
                • Python, JavaScript basics
                • Code examples and debugging
                
                **📱 App Development**:
                • SwiftUI tutorials
                • iOS best practices
                • UI/UX guidance
                
                **🧮 Quick Tasks**:
                • Basic math calculations
                • Time and date info
                • Text analysis
                
                **💬 Conversation**: Natural chat about technology, coding, and general topics
                
                What would you like to explore?
                """
            }
        }
        
        // Sentiment-based responses
        return generateSentimentBasedResponse(for: prompt, lowercased: lowercased)
    }
    
    private func generateSentimentBasedResponse(for prompt: String, lowercased: String) -> String {
        let containsChinese = containsChineseCharacters(prompt)
        
        let positiveWords = ["good", "great", "awesome", "excellent", "amazing", "love", "happy", "wonderful", "fantastic", "perfect", "brilliant"]
        let negativeWords = ["bad", "terrible", "awful", "hate", "sad", "angry", "frustrated", "problem", "error", "issue", "broken", "wrong"]
        let questionWords = ["how", "what", "why", "when", "where", "which", "who", "can you", "could you", "would you"]
        
        // Chinese sentiment words
        let positiveChineseWords = ["好", "很好", "棒", "优秀", "出色", "喜欢", "开心", "wonderful", "fantastic", "完美", "很棒"]
        let negativeChineseWords = ["不好", "糟糕", "讨厌", "生气", "沮丧", "问题", "错误", "故障", "坏"]
        let questionChineseWords = ["怎么", "什么", "为什么", "何时", "哪里", "哪个", "谁", "能否", "可以", "会"]
        
        let hasPositiveWords = positiveWords.contains { lowercased.contains($0) } || positiveChineseWords.contains { prompt.contains($0) }
        let hasNegativeWords = negativeWords.contains { lowercased.contains($0) } || negativeChineseWords.contains { prompt.contains($0) }
        let isQuestion = questionWords.contains { lowercased.contains($0) } || questionChineseWords.contains { prompt.contains($0) } || lowercased.hasSuffix("?") || prompt.hasSuffix("？")
        
        if hasPositiveWords && !hasNegativeWords {
            if containsChinese {
                return "听起来很棒！😊 我很高兴您有积极的体验。有什么特定的话题您想深入了解吗？我可以帮助您编程、应用开发，或者只是聊天！"
            } else {
                return "That sounds wonderful! 😊 I'm glad you're having a positive experience. Is there a specific topic you'd like to dive deeper into? I'm here to help with coding, app development, or just chat!"
            }
        }
        
        if hasNegativeWords && !hasPositiveWords {
            if containsChinese {
                return "我理解您可能面临一些挑战。🤔 虽然我完全在您的设备上运行以保护隐私，但我会尽力帮助您！您能告诉我更多关于您正在处理的工作或困扰您的事情吗？"
            } else {
                return "I understand you might be facing some challenges. 🤔 While I run entirely on your device for privacy, I'll do my best to help! Could you tell me more about what you're working on or what's bothering you?"
            }
        }
        
        if isQuestion {
            if containsChinese {
                return "这是一个有趣的问题！🤔 虽然我是一个专注隐私的本地AI，功能有限，但我很乐意尽力帮助您。您能提供更多关于您要寻找什么的背景信息吗？我特别擅长编程、应用开发和技术讨论。"
            } else {
                return "That's an interesting question! 🤔 While I'm a privacy-focused on-device AI with focused capabilities, I'd love to help if I can. Could you provide a bit more context about what you're looking for? I'm particularly good with programming, app development, and tech discussions."
            }
        }
        
        // Default contextual response
        if containsChinese {
            let chineseResponses = [
                "我是您的私人本地AI助手！🔒 我完全在您的iPhone上运行，确保完全隐私。我特别擅长编程、Swift/iOS开发和技术讨论。您想探索什么？",
                "有趣的话题！💭 作为本地AI，我可以帮助您解决编程问题、应用开发建议或一般技术讨论。同时保持您的对话在设备上完全私密。您在想什么？",
                "我很乐意帮助您！🚀 我专门协助编程、应用开发和技术话题，同时完全在您的iPhone上运行。您的隐私是我的优先考虑。您想做什么？",
                "很好的问题！💡 我是一个隐私优先的AI，在您的设备本地运行。我擅长帮助Swift/iOS开发、编程问题和技术对话。今天我能如何协助您？"
            ]
            return chineseResponses.randomElement() ?? chineseResponses[0]
        } else {
            let responses = [
                "I'm your private on-device AI assistant! 🔒 I run entirely on your iPhone for complete privacy. I'm particularly good with coding, Swift/iOS development, and tech discussions. What would you like to explore?",
                "Interesting topic! 💭 As an on-device AI, I can help with programming questions, app development advice, or general tech discussions. All while keeping your conversations completely private on your device. What's on your mind?",
                "I'd be happy to help! 🚀 I'm designed to assist with coding, app development, and technology topics while running entirely on your iPhone. Your privacy is my priority. What would you like to work on?",
                "Great question! 💡 I'm a privacy-first AI that runs locally on your device. I excel at helping with Swift/iOS development, coding problems, and tech conversations. How can I assist you today?"
            ]
            return responses.randomElement() ?? responses[0]
        }
    }
    
    private func containsNumbers(_ text: String) -> Bool {
        return text.rangeOfCharacter(from: CharacterSet.decimalDigits) != nil
    }
    
    private func containsChineseCharacters(_ text: String) -> Bool {
        return text.range(of: "\\p{Han}", options: .regularExpression) != nil
    }
    
    private func handleMathQuery(_ prompt: String, inChinese: Bool = false) -> String {
        // Simple math expressions (English and Chinese)
        let mathPatterns = [
            ("plus", "+"), ("add", "+"), ("minus", "-"), ("subtract", "-"),
            ("times", "*"), ("multiply", "*"), ("divided by", "/"), ("divide", "/"),
            ("加", "+"), ("加上", "+"), ("减", "-"), ("减去", "-"),
            ("乘", "*"), ("乘以", "*"), ("除以", "/"), ("除", "/")
        ]
        
        var mathExpression = prompt.lowercased()
        for (word, symbol) in mathPatterns {
            mathExpression = mathExpression.replacingOccurrences(of: word, with: symbol)
        }
        
        // Extract numbers and operators for simple calculations
        let components = mathExpression.components(separatedBy: CharacterSet.letters.union(.whitespaces)).filter { !$0.isEmpty }
        
        if components.count >= 3 {
            if let num1 = Double(components[0]), let num2 = Double(components[2]) {
                let operation = components[1]
                var result: Double = 0
                var operationName = ""
                
                switch operation {
                case "+":
                    result = num1 + num2
                    operationName = "addition"
                case "-":
                    result = num1 - num2
                    operationName = "subtraction"
                case "*":
                    result = num1 * num2
                    operationName = "multiplication"
                case "/":
                    if num2 != 0 {
                        result = num1 / num2
                        operationName = "division"
                    } else {
                        return inChinese ? "🚫 不能除以零！请尝试其他计算。" : "🚫 Cannot divide by zero! Try a different calculation."
                    }
                default:
                    return inChinese ? "🧮 我可以帮助您进行基础数学运算（+、-、*、/）。试试'5加3'或'10乘2'之类的。" : "🧮 I can help with basic math operations (+, -, *, /). Try something like '5 plus 3' or '10 * 2'."
                }
                
                let chineseOperationNames = ["加法": "addition", "减法": "subtraction", "乘法": "multiplication", "除法": "division"]
                if inChinese {
                    let chineseOpName = chineseOperationNames.first { $0.value == operationName }?.key ?? "运算"
                    return "🧮 **\(chineseOpName)**：\(num1) \(operation) \(num2) = **\(result)**"
                } else {
                    return "🧮 **\(operationName.capitalized)**: \(num1) \(operation) \(num2) = **\(result)**"
                }
            }
        }
        
        return inChinese ? "🧮 我可以帮您做基础数学计算！试试像'5加3'、'10乘2'或'15除以3'这样的问题。您想让我计算什么？" : "🧮 I can help with basic math! Try questions like '5 plus 3', '10 times 2', or '15 divided by 3'. What calculation would you like me to do?"
    }
}