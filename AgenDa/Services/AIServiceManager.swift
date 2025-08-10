//
//  AIServiceManager.swift
//  AgenDa
//
//  Created by Gaoyang Wang on 2025-08-05.
//

import Foundation

enum AIServiceType {
    case local_ollama
    case cloud_openai
    case ondevice_basic
}

class AIServiceManager: ObservableObject {
    private let ollamaService = OllamaService()
    private var openAIService: OpenAIService?
    private let onDeviceService = OnDeviceAIService()
    
    @Published var currentServiceType: AIServiceType = .ondevice_basic
    @Published var openAIAPIKey: String = "" {
        didSet {
            if !openAIAPIKey.isEmpty {
                openAIService = OpenAIService(apiKey: openAIAPIKey)
                // Save API key securely
                saveAPIKey()
            }
        }
    }
    
    init() {
        loadAPIKey()
    }
    
    private func saveAPIKey() {
        UserDefaults.standard.set(openAIAPIKey, forKey: "openai_api_key")
    }
    
    private func loadAPIKey() {
        if let savedKey = UserDefaults.standard.string(forKey: "openai_api_key"), !savedKey.isEmpty {
            openAIAPIKey = savedKey
        }
    }
    
    func generateResponse(for prompt: String, conversationHistory: [Message] = []) async throws -> String {
        switch currentServiceType {
        case .local_ollama:
            return try await ollamaService.generateResponse(for: prompt)
            
        case .cloud_openai:
            guard let openAIService = openAIService else {
                throw AIServiceError.noAPIKey
            }
            return try await openAIService.generateResponse(for: prompt, conversationHistory: conversationHistory)
            
        case .ondevice_basic:
            return await onDeviceService.generateResponse(for: prompt)
        }
    }
    
    func checkConnection() async -> Bool {
        switch currentServiceType {
        case .local_ollama:
            return await ollamaService.checkConnection()
        case .cloud_openai:
            return openAIService != nil && !openAIAPIKey.isEmpty
        case .ondevice_basic:
            return true // Always available
        }
    }
    
    func getServiceDisplayName() -> String {
        switch currentServiceType {
        case .local_ollama:
            return "Ollama (Local)"
        case .cloud_openai:
            return "OpenAI (Cloud)"
        case .ondevice_basic:
            return "On-Device AI"
        }
    }
}

enum AIServiceError: LocalizedError {
    case noAPIKey
    case serviceUnavailable
    
    var errorDescription: String? {
        switch self {
        case .noAPIKey:
            return "OpenAI API key is required for cloud AI service"
        case .serviceUnavailable:
            return "The selected AI service is not available"
        }
    }
}