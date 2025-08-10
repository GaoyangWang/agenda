//
//  WelcomeView.swift
//  AgenDa
//
//  Created by Gaoyang Wang on 2025-08-05.
//

import SwiftUI

struct WelcomeView: View {
    @Binding var apiKey: String
    @Binding var isPresented: Bool
    @State private var showingAPIKeyHelp = false
    
    var body: some View {
        NavigationView {
            VStack(spacing: 30) {
                Spacer()
                
                // App Icon and Title
                VStack(spacing: 16) {
                    Image(systemName: "brain.head.profile")
                        .font(.system(size: 80))
                        .foregroundColor(.blue)
                    
                    Text("Welcome to AgenDa")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                    
                    Text("欢迎使用 AgenDa")
                        .font(.title)
                        .fontWeight(.medium)
                        .foregroundColor(.secondary)
                    
                    Text("Your Personal AI Assistant")
                        .font(.title2)
                        .foregroundColor(.secondary)
                    
                    Text("您的个人AI助手")
                        .font(.title3)
                        .foregroundColor(.secondary)
                }
                
                // AI Options
                VStack(alignment: .leading, spacing: 20) {
                    // On-Device AI (Default)
                    VStack(alignment: .leading, spacing: 8) {
                        Text("🔒 On-Device AI (Recommended)")
                            .font(.headline)
                            .foregroundColor(.green)
                        
                        Text("✅ Complete privacy - everything stays on your iPhone")
                            .font(.subheadline)
                        Text("✅ 完全隐私 - 所有内容都保存在您的iPhone上")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                        Text("✅ Works offline - no internet required")
                            .font(.subheadline)
                        Text("✅ 离线工作 - 无需互联网连接")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                        Text("✅ Ready to use right now!")
                            .font(.subheadline)
                        Text("✅ 现在就可以使用！")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    .padding()
                    .background(Color.green.opacity(0.1))
                    .cornerRadius(12)
                    
                    // Cloud AI Option
                    Text("☁️ Or use Cloud AI for advanced features")
                        .font(.headline)
                        .foregroundColor(.primary)
                    Text("☁️ 或使用云端AI获得高级功能")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Text("1.")
                                .fontWeight(.semibold)
                                .foregroundColor(.blue)
                            Text("Get your OpenAI API key")
                            Spacer()
                            Button("Get Key") {
                                showingAPIKeyHelp = true
                            }
                            .font(.caption)
                            .foregroundColor(.blue)
                        }
                        
                        HStack {
                            Text("2.")
                                .fontWeight(.semibold)
                                .foregroundColor(.blue)
                            Text("Enter it below")
                        }
                        
                        HStack {
                            Text("3.")
                                .fontWeight(.semibold)
                                .foregroundColor(.blue)
                            Text("Start chatting with AI!")
                        }
                    }
                    .padding(.leading)
                }
                .padding()
                .background(Color(.systemGray6))
                .cornerRadius(12)
                
                // API Key Input
                VStack(alignment: .leading, spacing: 8) {
                    Text("OpenAI API Key")
                        .font(.headline)
                    
                    SecureField("sk-...", text: $apiKey)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                        .textContentType(.password)
                    
                    Text("Your API key is stored securely on your device")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                // Action Buttons
                VStack(spacing: 12) {
                    Button(action: {
                        isPresented = false
                    }) {
                        Text("🚀 Start with On-Device AI")
                            .font(.headline)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.green)
                            .cornerRadius(12)
                    }
                    
                    if !apiKey.isEmpty {
                        Button(action: {
                            isPresented = false
                        }) {
                            Text("☁️ Use Cloud AI")
                                .font(.headline)
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.blue)
                                .cornerRadius(12)
                        }
                    }
                }
                
                VStack(spacing: 4) {
                    Text("You can switch AI types anytime in Settings ⚙️")
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                    Text("您可以随时在设置中切换AI类型 ⚙️")
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                }
            }
            .padding()
            .navigationTitle("Setup")
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarHidden(true)
        }
        .sheet(isPresented: $showingAPIKeyHelp) {
            APIKeyHelpView()
        }
    }
}

struct APIKeyHelpView: View {
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    Text("How to Get Your OpenAI API Key")
                        .font(.title2)
                        .fontWeight(.bold)
                    
                    VStack(alignment: .leading, spacing: 16) {
                        StepView(
                            number: "1",
                            title: "Visit OpenAI Platform",
                            description: "Go to platform.openai.com and sign up or log in"
                        )
                        
                        StepView(
                            number: "2",
                            title: "Navigate to API Keys",
                            description: "Click on your profile → 'View API Keys' or go directly to platform.openai.com/api-keys"
                        )
                        
                        StepView(
                            number: "3",
                            title: "Create New Key",
                            description: "Click 'Create new secret key' and give it a name"
                        )
                        
                        StepView(
                            number: "4",
                            title: "Copy Your Key",
                            description: "Copy the key (starts with 'sk-') and paste it in the app"
                        )
                    }
                    
                    VStack(alignment: .leading, spacing: 12) {
                        Text("💡 Tips:")
                            .font(.headline)
                        
                        Text("• Keep your API key secure and don't share it")
                        Text("• You can set usage limits in your OpenAI dashboard")
                        Text("• GPT-4o-mini costs about $0.15 per 1M input tokens")
                    }
                    .padding()
                    .background(Color(.systemBlue).opacity(0.1))
                    .cornerRadius(8)
                    
                    Link("Open OpenAI Platform", destination: URL(string: "https://platform.openai.com/api-keys")!)
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.blue)
                        .cornerRadius(12)
                }
                .padding()
            }
            .navigationTitle("API Key Help")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
}

struct StepView: View {
    let number: String
    let title: String
    let description: String
    
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Text(number)
                .font(.headline)
                .fontWeight(.bold)
                .foregroundColor(.white)
                .frame(width: 24, height: 24)
                .background(Color.blue)
                .clipShape(Circle())
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.headline)
                Text(description)
                    .font(.body)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
        }
    }
}

#Preview {
    WelcomeView(apiKey: .constant(""), isPresented: .constant(true))
}