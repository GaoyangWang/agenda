//
//  ChatView.swift
//  AgenDa
//
//  Created by Gaoyang Wang on 2025-08-05.
//

import SwiftUI

struct ChatView: View {
    @StateObject private var viewModel = ChatViewModel()
    @StateObject private var authService = AuthenticationService()
    @FocusState private var isInputFocused: Bool
    @State private var showingSettings = false
    @State private var showingWelcome = false
    @State private var showingLogin = false
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Messages List
                ScrollViewReader { proxy in
                    ScrollView {
                        LazyVStack(spacing: 12) {
                            ForEach(viewModel.messages) { message in
                                MessageBubble(message: message)
                                    .id(message.id)
                            }
                            
                            // 显示服务推荐
                            if viewModel.showingServiceRecommendation,
                               let (serviceType, recommendation) = viewModel.currentServiceRecommendation {
                                ServiceRecommendationView(
                                    serviceType: serviceType,
                                    recommendation: recommendation,
                                    onAccept: {
                                        viewModel.acceptServiceRecommendation()
                                    },
                                    onDecline: {
                                        viewModel.declineServiceRecommendation()
                                    }
                                )
                                .id("service-recommendation")
                            }
                            
                            if viewModel.isLoading {
                                TypingIndicator()
                            }
                        }
                        .padding(.horizontal)
                        .padding(.top)
                    }
                    .onChange(of: viewModel.messages.count) { _ in
                        if let lastMessage = viewModel.messages.last {
                            withAnimation(.easeOut(duration: 0.3)) {
                                proxy.scrollTo(lastMessage.id, anchor: .bottom)
                            }
                        }
                    }
                }
                
                // Input Area
                ChatInputView(
                    text: $viewModel.currentInput,
                    isLoading: viewModel.isLoading,
                    onSend: viewModel.sendMessage
                )
                .focused($isInputFocused)
            }
            .navigationTitle("AgenDa Chat")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    HStack {
                        Button(action: { showingSettings = true }) {
                            Image(systemName: "gearshape")
                        }
                        
                        ConnectionStatusView(isConnected: viewModel.isConnected) {
                            viewModel.checkConnection()
                        }
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    HStack {
                        if authService.isAuthenticated {
                            Button(action: {
                                authService.logout()
                            }) {
                                Image(systemName: "person.crop.circle")
                                    .foregroundColor(.blue)
                            }
                        } else {
                            Button(action: { showingLogin = true }) {
                                Text("登录")
                                    .font(.subheadline)
                                    .foregroundColor(.blue)
                            }
                        }
                        
                        Button("Clear") {
                            viewModel.clearChat()
                        }
                        .disabled(viewModel.messages.isEmpty)
                    }
                }
            }
        }
        .onAppear {
            isInputFocused = true
            // Show welcome screen for new users who might want cloud AI
            if !UserDefaults.standard.bool(forKey: "has_seen_welcome") {
                showingWelcome = true
                UserDefaults.standard.set(true, forKey: "has_seen_welcome")
            }
        }
        .sheet(isPresented: $showingSettings) {
            SettingsView(viewModel: viewModel)
        }
        .fullScreenCover(isPresented: $showingWelcome) {
            WelcomeView(
                apiKey: Binding(
                    get: { viewModel.aiServiceManager.openAIAPIKey },
                    set: { viewModel.aiServiceManager.openAIAPIKey = $0 }
                ),
                isPresented: $showingWelcome
            )
        }
        .sheet(isPresented: $showingLogin) {
            LoginView()
        }
        .sheet(isPresented: $viewModel.showingBookingConfirmation) {
            if let (serviceType, _) = viewModel.currentServiceRecommendation,
               let timeSlot = viewModel.selectedTimeSlot {
                SmartBookingConfirmationView(
                    serviceType: serviceType,
                    timeSlot: timeSlot,
                    onConfirm: {
                        viewModel.confirmBooking()
                    },
                    onCancel: {
                        viewModel.cancelBooking()
                    }
                )
            }
        }
    }
}

#Preview {
    ChatView()
}