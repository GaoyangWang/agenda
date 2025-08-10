//
//  SettingsView.swift
//  AgenDa
//
//  Created by Gaoyang Wang on 2025-08-05.
//

import SwiftUI

struct SettingsView: View {
    @ObservedObject var viewModel: ChatViewModel
    @State private var openAIAPIKey: String = ""
    @State private var selectedService: AIServiceType = .ondevice_basic
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            Form {
                Section("AI Service") {
                    Picker("Service Type", selection: $selectedService) {
                        Text("📱 On-Device AI").tag(AIServiceType.ondevice_basic)
                        Text("☁️ OpenAI (Cloud)").tag(AIServiceType.cloud_openai)
                        Text("🖥️ Ollama (Local Mac)").tag(AIServiceType.local_ollama)
                    }
                    .pickerStyle(.segmented)
                }
                
                if selectedService == .cloud_openai {
                    Section("OpenAI Configuration") {
                        SecureField("API Key", text: $openAIAPIKey)
                            .textContentType(.password)
                        
                        Link("Get API Key", destination: URL(string: "https://platform.openai.com/api-keys")!)
                            .foregroundColor(.blue)
                        
                        Text("Your API key is stored securely on your device and only used to communicate with OpenAI.")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
                
                if selectedService == .local_ollama {
                    Section("Ollama Configuration") {
                        Text("🖥️ Requires Ollama running on your Mac")
                        Text("📍 Connect to: localhost:11434")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        
                        Link("Install Ollama", destination: URL(string: "https://ollama.ai")!)
                            .foregroundColor(.blue)
                    }
                }
                
                if selectedService == .ondevice_basic {
                    Section("On-Device AI") {
                        Text("🔒 Privacy-focused: Everything runs on your iPhone")
                        Text("⚡ Fast responses, no internet required")
                        Text("🔍 Limited capabilities compared to cloud AI")
                        
                        Text("Perfect for basic conversations and simple tasks while keeping your data completely private.")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
                
                Section("Current Status") {
                    HStack {
                        Text("Service")
                        Spacer()
                        Text(viewModel.currentServiceName)
                            .foregroundColor(.secondary)
                    }
                    
                    HStack {
                        Text("Connection")
                        Spacer()
                        HStack {
                            Circle()
                                .fill(viewModel.isConnected ? Color.green : Color.red)
                                .frame(width: 8, height: 8)
                            Text(viewModel.isConnected ? "Connected" : "Disconnected")
                                .foregroundColor(viewModel.isConnected ? .green : .red)
                        }
                    }
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        saveSettings()
                        dismiss()
                    }
                }
            }
        }
        .onAppear {
            selectedService = viewModel.aiServiceManager.currentServiceType
            // Load saved API key
            openAIAPIKey = viewModel.aiServiceManager.openAIAPIKey
        }
    }
    
    private func saveSettings() {
        switch selectedService {
        case .ondevice_basic:
            viewModel.switchToOnDeviceAI()
        case .cloud_openai:
            viewModel.switchToCloudAI(apiKey: openAIAPIKey)
        case .local_ollama:
            viewModel.switchToLocalAI()
        }
    }
}

#Preview {
    SettingsView(viewModel: ChatViewModel())
}