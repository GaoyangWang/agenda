//
//  OpenAIService.swift
//  AgenDa
//
//  Created by Gaoyang Wang on 2025-08-05.
//

import Foundation

struct OpenAIRequest: Codable {
    let model: String
    let messages: [OpenAIMessage]
    let maxTokens: Int
    let temperature: Double
    
    enum CodingKeys: String, CodingKey {
        case model, messages, temperature
        case maxTokens = "max_tokens"
    }
}

struct OpenAIMessage: Codable {
    let role: String
    let content: String
}

struct OpenAIResponse: Codable {
    let choices: [OpenAIChoice]
}

struct OpenAIChoice: Codable {
    let message: OpenAIMessage
}

class OpenAIService {
    private let apiKey: String
    private let baseURL = "https://api.openai.com/v1/chat/completions"
    
    init(apiKey: String) {
        self.apiKey = apiKey
    }
    
    func generateResponse(for prompt: String, conversationHistory: [Message] = []) async throws -> String {
        guard let url = URL(string: baseURL) else {
            throw OpenAIError.invalidURL
        }
        
        // Convert conversation history to OpenAI format
        var messages: [OpenAIMessage] = []
        
        // Add system message
        messages.append(OpenAIMessage(role: "system", content: "You are a helpful AI assistant. You can help with coding, writing, analysis, and general questions. Format code using markdown with appropriate language tags for syntax highlighting."))
        
        // Add conversation history
        for message in conversationHistory.suffix(10) { // Keep last 10 messages for context
            let role = message.isFromUser ? "user" : "assistant"
            messages.append(OpenAIMessage(role: role, content: message.content))
        }
        
        // Add current prompt
        messages.append(OpenAIMessage(role: "user", content: prompt))
        
        let request = OpenAIRequest(
            model: "gpt-4o-mini", // Using GPT-4o-mini for better performance and lower cost
            messages: messages,
            maxTokens: 2000,
            temperature: 0.7
        )
        
        var urlRequest = URLRequest(url: url)
        urlRequest.httpMethod = "POST"
        urlRequest.setValue("application/json", forHTTPHeaderField: "Content-Type")
        urlRequest.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        
        do {
            urlRequest.httpBody = try JSONEncoder().encode(request)
        } catch {
            throw OpenAIError.encodingError
        }
        
        do {
            let (data, response) = try await URLSession.shared.data(for: urlRequest)
            
            guard let httpResponse = response as? HTTPURLResponse else {
                throw OpenAIError.invalidResponse
            }
            
            guard httpResponse.statusCode == 200 else {
                throw OpenAIError.serverError(httpResponse.statusCode)
            }
            
            let openAIResponse = try JSONDecoder().decode(OpenAIResponse.self, from: data)
            
            guard let firstChoice = openAIResponse.choices.first else {
                throw OpenAIError.noResponse
            }
            
            return firstChoice.message.content
            
        } catch let error as OpenAIError {
            throw error
        } catch {
            throw OpenAIError.networkError(error)
        }
    }
}

enum OpenAIError: LocalizedError {
    case invalidURL
    case encodingError
    case invalidResponse
    case serverError(Int)
    case networkError(Error)
    case noResponse
    case invalidAPIKey
    
    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Invalid OpenAI URL"
        case .encodingError:
            return "Failed to encode request"
        case .invalidResponse:
            return "Invalid response from OpenAI"
        case .serverError(let code):
            return "Server error: \(code). Check your API key and quota."
        case .networkError(let error):
            return "Network error: \(error.localizedDescription)"
        case .noResponse:
            return "No response from OpenAI"
        case .invalidAPIKey:
            return "Invalid API key. Please check your OpenAI API key."
        }
    }
}