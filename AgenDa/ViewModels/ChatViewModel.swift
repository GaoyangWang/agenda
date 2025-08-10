//
//  ChatViewModel.swift
//  AgenDa
//
//  Created by Gaoyang Wang on 2025-08-05.
//

import Foundation
import Combine

@MainActor
class ChatViewModel: ObservableObject {
    @Published var messages: [Message] = []
    @Published var currentInput: String = ""
    @Published var isLoading: Bool = false
    @Published var isConnected: Bool = false
    @Published var showingServiceRecommendation = false
    @Published var showingBookingConfirmation = false
    @Published var currentServiceRecommendation: (ServiceType, String)?
    @Published var selectedTimeSlot: AvailableTimeSlot?
    
    let aiServiceManager = AIServiceManager()
    let consultationService = ConsultationService()
    let calendarService = CalendarService()
    let notificationService = NotificationService()
    private let persistenceService = PersistenceService()
    
    init() {
        loadMessages()
        checkConnection()
    }
    
    func sendMessage() {
        guard !currentInput.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
        
        let userMessage = Message(content: currentInput, isFromUser: true)
        messages.append(userMessage)
        saveMessages()
        
        let input = currentInput
        currentInput = ""
        isLoading = true
        
        Task {
            do {
                // 首先分析用户需求并生成服务推荐
                let (recommendedService, recommendation) = consultationService.generateServiceRecommendation(for: input)
                
                // 检查是否需要显示服务推荐
                if shouldShowServiceRecommendation(for: input) {
                    await MainActor.run {
                        currentServiceRecommendation = (recommendedService, recommendation)
                        showingServiceRecommendation = true
                    }
                }
                
                // 生成AI响应
                let response = try await aiServiceManager.generateResponse(for: input, conversationHistory: messages)
                let aiMessage = Message(content: response, isFromUser: false)
                messages.append(aiMessage)
                saveMessages()
            } catch {
                let errorMessage = Message(content: "抱歉，我遇到了一个错误: \(error.localizedDescription)", isFromUser: false)
                messages.append(errorMessage)
                saveMessages()
            }
            isLoading = false
        }
    }
    
    private func shouldShowServiceRecommendation(for message: String) -> Bool {
        // 检查消息是否包含咨询相关的关键词
        let consultationKeywords = [
            "咨询", "帮助", "问题", "建议", "指导", "服务", "预约", "咨询",
            "consultation", "help", "problem", "advice", "guidance", "service", "book", "appointment"
        ]
        
        let lowercasedMessage = message.lowercased()
        return consultationKeywords.contains { keyword in
            lowercasedMessage.contains(keyword.lowercased()) || message.contains(keyword)
        }
    }
    
    func acceptServiceRecommendation() {
        guard let (serviceType, _) = currentServiceRecommendation else { return }
        
        // 获取可用时间段
        Task {
            let availableSlots = await calendarService.getAvailableTimeSlots(for: serviceType)
            await MainActor.run {
                if let firstSlot = availableSlots.first {
                    selectedTimeSlot = firstSlot
                    showingBookingConfirmation = true
                }
            }
        }
        
        showingServiceRecommendation = false
    }
    
    func declineServiceRecommendation() {
        showingServiceRecommendation = false
        currentServiceRecommendation = nil
    }
    
    func confirmBooking() {
        guard let (serviceType, _) = currentServiceRecommendation,
              let timeSlot = selectedTimeSlot else { return }
        
        // 创建预约对象
        let appointment = Appointment(
            userID: UUID(), // 在实际应用中，这里应该是当前用户的ID
            expertID: timeSlot.expertID,
            serviceType: serviceType,
            scheduledTime: timeSlot.startTime,
            duration: serviceType.duration,
            price: serviceType.basePrice
        )
        
        // 设置通知提醒
        notificationService.scheduleAppointmentReminder(
            for: appointment,
            serviceType: serviceType,
            timeSlot: timeSlot
        )
        
        // 发送确认通知
        notificationService.scheduleAppointmentConfirmation(
            for: appointment,
            serviceType: serviceType,
            timeSlot: timeSlot
        )
        
        showingBookingConfirmation = false
        currentServiceRecommendation = nil
        selectedTimeSlot = nil
        
        // 添加确认消息
        let confirmationMessage = Message(
            content: "✅ 预约成功！\n\n服务：\(serviceType.rawValue)\n时间：\(formatTimeSlot(timeSlot))\n价格：¥\(serviceType.basePrice)\n\n我会在预约时间前30分钟发送提醒。",
            isFromUser: false
        )
        messages.append(confirmationMessage)
        saveMessages()
    }
    
    func cancelBooking() {
        showingBookingConfirmation = false
        currentServiceRecommendation = nil
        selectedTimeSlot = nil
    }
    
    private func formatTimeSlot(_ slot: AvailableTimeSlot) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MM月dd日 HH:mm"
        return formatter.string(from: slot.startTime)
    }
    
    func clearChat() {
        messages.removeAll()
        persistenceService.clearMessages()
    }
    
    private func loadMessages() {
        messages = persistenceService.loadMessages()
    }
    
    private func saveMessages() {
        persistenceService.saveMessages(messages)
    }
    
    func checkConnection() {
        Task {
            isConnected = await aiServiceManager.checkConnection()
        }
    }
    
    func switchToOnDeviceAI() {
        aiServiceManager.currentServiceType = .ondevice_basic
        checkConnection()
    }
    
    func switchToCloudAI(apiKey: String) {
        aiServiceManager.openAIAPIKey = apiKey
        aiServiceManager.currentServiceType = .cloud_openai
        checkConnection()
    }
    
    func switchToLocalAI() {
        aiServiceManager.currentServiceType = .local_ollama
        checkConnection()
    }
    
    var currentServiceName: String {
        aiServiceManager.getServiceDisplayName()
    }
}