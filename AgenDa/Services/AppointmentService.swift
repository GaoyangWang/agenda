//
//  AppointmentService.swift
//  AgenDa
//
//  Created by Gaoyang Wang on 2025-08-05.
//

import Foundation

@MainActor
class AppointmentService: ObservableObject {
    @Published var availableExperts: [Expert] = []
    @Published var userAppointments: [Appointment] = []
    @Published var availableTimeSlots: [AvailableTimeSlot] = []
    @Published var isLoading: Bool = false
    
    private let userDefaults = UserDefaults.standard
    private let appointmentsKey = "user_appointments"
    
    init() {
        loadMockData()
        loadUserAppointments()
    }
    
    // MARK: - Expert Management
    
    func loadExperts() async {
        isLoading = true
        
        // 模拟网络请求
        try? await Task.sleep(nanoseconds: 1_000_000_000)
        
        // 在实际应用中，这里会从服务器获取专家列表
        loadMockData()
        
        isLoading = false
    }
    
    func getExpert(by id: UUID) -> Expert? {
        return availableExperts.first { $0.id == id }
    }
    
    // MARK: - Time Slot Management
    
    func loadAvailableTimeSlots(for expertID: UUID, date: Date) async {
        isLoading = true
        
        // 模拟网络请求
        try? await Task.sleep(nanoseconds: 500_000_000)
        
        // 生成模拟时间段
        generateMockTimeSlots(for: expertID, on: date)
        
        isLoading = false
    }
    
    private func generateMockTimeSlots(for expertID: UUID, on date: Date) {
        let calendar = Calendar.current
        var slots: [AvailableTimeSlot] = []
        
        // 生成工作日时间段 (9:00 - 18:00)
        for hour in 9...17 {
            let startTime = calendar.date(bySettingHour: hour, minute: 0, second: 0, of: date) ?? date
            let endTime = calendar.date(byAdding: .hour, value: 1, to: startTime) ?? startTime
            
            // 随机跳过一些时段来模拟已被预约的情况
            if Bool.random() {
                let slot = AvailableTimeSlot(startTime: startTime, endTime: endTime, expertID: expertID)
                slots.append(slot)
            }
        }
        
        availableTimeSlots = slots
    }
    
    // MARK: - Appointment Booking
    
    func bookAppointment(
        expertID: UUID,
        serviceType: ServiceType,
        timeSlot: AvailableTimeSlot,
        topic: String?,
        description: String?
    ) async throws -> Appointment {
        
        guard let currentUser = getCurrentUser() else {
            throw AppointmentError.userNotAuthenticated
        }
        
        guard let expert = getExpert(by: expertID) else {
            throw AppointmentError.expertNotFound
        }
        
        isLoading = true
        
        // 模拟预约创建过程
        try await Task.sleep(nanoseconds: 1_000_000_000)
        
        var appointment = Appointment(
            userID: currentUser.id,
            expertID: expertID,
            serviceType: serviceType,
            scheduledTime: timeSlot.startTime,
            duration: serviceType.duration,
            price: expert.hourlyRate * Decimal(serviceType.duration / 3600)
        )
        
        appointment.topic = topic
        appointment.description = description
        
        // 添加到用户预约列表
        userAppointments.append(appointment)
        saveUserAppointments()
        
        // 移除已预约的时间段
        if let index = availableTimeSlots.firstIndex(where: { $0.id == timeSlot.id }) {
            availableTimeSlots.remove(at: index)
        }
        
        isLoading = false
        
        return appointment
    }
    
    func cancelAppointment(_ appointmentID: UUID) async throws {
        guard let index = userAppointments.firstIndex(where: { $0.id == appointmentID }) else {
            throw AppointmentError.appointmentNotFound
        }
        
        isLoading = true
        
        // 模拟取消预约过程
        try await Task.sleep(nanoseconds: 500_000_000)
        
        userAppointments[index] = {
            var appointment = userAppointments[index]
            appointment = Appointment(
                userID: appointment.userID,
                expertID: appointment.expertID,
                serviceType: appointment.serviceType,
                scheduledTime: appointment.scheduledTime,
                duration: appointment.duration,
                price: appointment.price
            )
            return appointment
        }()
        
        saveUserAppointments()
        isLoading = false
    }
    
    // MARK: - Payment
    
    func processPayment(for appointmentID: UUID, paymentMethod: PaymentMethod) async throws {
        guard let index = userAppointments.firstIndex(where: { $0.id == appointmentID }) else {
            throw AppointmentError.appointmentNotFound
        }
        
        isLoading = true
        
        // 模拟支付处理
        try await Task.sleep(nanoseconds: 2_000_000_000)
        
        // 随机决定支付是否成功
        let paymentSuccess = Bool.random() ? true : Bool.random()
        
        userAppointments[index] = {
            var appointment = userAppointments[index]
            appointment = Appointment(
                userID: appointment.userID,
                expertID: appointment.expertID,
                serviceType: appointment.serviceType,
                scheduledTime: appointment.scheduledTime,
                duration: appointment.duration,
                price: appointment.price
            )
            return appointment
        }()
        
        if !paymentSuccess {
            throw PaymentError.paymentFailed
        }
        
        saveUserAppointments()
        isLoading = false
    }
    
    // MARK: - Data Persistence
    
    private func saveUserAppointments() {
        if let encoded = try? JSONEncoder().encode(userAppointments) {
            userDefaults.set(encoded, forKey: appointmentsKey)
        }
    }
    
    private func loadUserAppointments() {
        guard let data = userDefaults.data(forKey: appointmentsKey),
              let appointments = try? JSONDecoder().decode([Appointment].self, from: data) else {
            return
        }
        
        userAppointments = appointments
    }
    
    private func getCurrentUser() -> User? {
        // 这里应该从 AuthenticationService 获取当前用户
        // 为了演示，创建一个模拟用户
        return User(displayName: "测试用户", phone: "13800138000")
    }
    
    // MARK: - Mock Data
    
    private func loadMockData() {
        availableExperts = [
            Expert(
                name: "张工程师",
                title: "高级iOS开发工程师",
                bio: "10年iOS开发经验，曾在阿里巴巴、腾讯等大厂工作，擅长SwiftUI、架构设计和性能优化。",
                specialties: [.iosConsultation, .codeReview, .architectureDesign],
                experience: 10,
                hourlyRate: 299
            ),
            Expert(
                name: "李产品经理",
                title: "资深产品经理",
                bio: "8年产品经验，负责过多款千万级用户产品，精通产品策略、用户体验和商业模式设计。",
                specialties: [.productStrategy, .careerAdvice],
                experience: 8,
                hourlyRate: 399
            ),
            Expert(
                name: "王技术总监",
                title: "技术总监",
                bio: "15年技术管理经验，专注于技术团队建设、架构设计和技术面试指导。",
                specialties: [.technicalInterview, .architectureDesign, .careerAdvice],
                experience: 15,
                hourlyRate: 499
            ),
            Expert(
                name: "陈设计师",
                title: "UI/UX设计师",
                bio: "7年设计经验，Apple Design Awards获奖作品设计师，擅长iOS设计规范和用户体验优化。",
                specialties: [.iosConsultation, .productStrategy],
                experience: 7,
                hourlyRate: 249
            )
        ]
    }
}

enum AppointmentError: LocalizedError {
    case userNotAuthenticated
    case expertNotFound
    case appointmentNotFound
    case timeSlotUnavailable
    case invalidTimeSlot
    
    var errorDescription: String? {
        switch self {
        case .userNotAuthenticated:
            return "用户未登录"
        case .expertNotFound:
            return "专家不存在"
        case .appointmentNotFound:
            return "预约不存在"
        case .timeSlotUnavailable:
            return "时间段不可用"
        case .invalidTimeSlot:
            return "无效的时间段"
        }
    }
}

enum PaymentError: LocalizedError {
    case paymentFailed
    case insufficientBalance
    case invalidPaymentMethod
    case networkError
    
    var errorDescription: String? {
        switch self {
        case .paymentFailed:
            return "支付失败，请重试"
        case .insufficientBalance:
            return "余额不足"
        case .invalidPaymentMethod:
            return "支付方式无效"
        case .networkError:
            return "网络错误，请检查网络连接"
        }
    }
}