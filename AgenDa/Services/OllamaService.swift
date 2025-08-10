//
//  OllamaService.swift
//  AgenDa
//
//  Created by Gaoyang Wang on 2025-08-05.
//

import Foundation

struct OllamaRequest: Codable {
    let model: String
    let prompt: String
    let stream: Bool
}

struct OllamaResponse: Codable {
    let response: String
    let done: Bool
}

class OllamaService {
    private let baseURL = "http://localhost:11434"
    private let model = "llama3.2" // Default model, can be configured
    
    func generateResponse(for prompt: String) async throws -> String {
        guard let url = URL(string: "\(baseURL)/api/generate") else {
            throw OllamaError.invalidURL
        }
        
        let request = OllamaRequest(model: model, prompt: prompt, stream: false)
        
        var urlRequest = URLRequest(url: url)
        urlRequest.httpMethod = "POST"
        urlRequest.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        do {
            urlRequest.httpBody = try JSONEncoder().encode(request)
        } catch {
            throw OllamaError.encodingError
        }
        
        do {
            let (data, response) = try await URLSession.shared.data(for: urlRequest)
            
            guard let httpResponse = response as? HTTPURLResponse else {
                throw OllamaError.invalidResponse
            }
            
            guard httpResponse.statusCode == 200 else {
                throw OllamaError.serverError(httpResponse.statusCode)
            }
            
            let ollamaResponse = try JSONDecoder().decode(OllamaResponse.self, from: data)
            return ollamaResponse.response
            
        } catch let error as OllamaError {
            throw error
        } catch {
            throw OllamaError.networkError(error)
        }
    }
    
    func checkConnection() async -> Bool {
        guard let url = URL(string: "\(baseURL)/api/tags") else {
            return false
        }
        
        do {
            let (_, response) = try await URLSession.shared.data(from: url)
            return (response as? HTTPURLResponse)?.statusCode == 200
        } catch {
            return false
        }
    }
}

enum OllamaError: LocalizedError {
    case invalidURL
    case encodingError
    case invalidResponse
    case serverError(Int)
    case networkError(Error)
    
    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Invalid Ollama URL"
        case .encodingError:
            return "Failed to encode request"
        case .invalidResponse:
            return "Invalid response from Ollama"
        case .serverError(let code):
            return "Server error: \(code). Make sure Ollama is running."
        case .networkError(let error):
            return "Network error: \(error.localizedDescription). Make sure Ollama is running on localhost:11434"
        }
    }
}