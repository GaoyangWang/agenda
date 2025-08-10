//
//  Appointment.swift
//  AgenDa
//
//  Created by Gaoyang Wang on 2025-08-05.
//

import Foundation

struct Appointment: Codable, Identifiable {
    let id = UUID()
    let userID: UUID
    let expertID: UUID
    let serviceType: ServiceType
    let scheduledTime: Date
    let duration: TimeInterval // in seconds
    let status: AppointmentStatus
    let price: Decimal
    let currency: String = "CNY"
    let paymentStatus: PaymentStatus
    let createdAt: Date = Date()
    let updatedAt: Date = Date()
    
    // Consultation details
    var topic: String?
    var description: String?
    var meetingURL: String? // For video consultations
    var notes: String? // Expert's notes after consultation
    
    // Payment info
    var paymentMethod: PaymentMethod?
    var transactionID: String?
    
    init(userID: UUID, expertID: UUID, serviceType: ServiceType, scheduledTime: Date, duration: TimeInterval, price: Decimal) {
        self.userID = userID
        self.expertID = expertID
        self.serviceType = serviceType
        self.scheduledTime = scheduledTime
        self.duration = duration
        self.price = price
        self.status = .pending
        self.paymentStatus = .pending
        // Note: id, currency, createdAt, updatedAt have default values
        // Optional properties (topic, description, etc.) don't need initialization
    }
}

enum ServiceType: String, CaseIterable, Codable {
    case iosConsultation = "iOS开发咨询"
    case careerAdvice = "职业规划建议"
    case codeReview = "代码审查"
    case technicalInterview = "技术面试指导"
    case architectureDesign = "架构设计咨询"
    case productStrategy = "产品策略咨询"
    
    var duration: TimeInterval {
        switch self {
        case .iosConsultation, .careerAdvice:
            return 3600 // 1 hour
        case .codeReview:
            return 1800 // 30 minutes
        case .technicalInterview:
            return 2700 // 45 minutes
        case .architectureDesign, .productStrategy:
            return 5400 // 1.5 hours
        }
    }
    
    var basePrice: Decimal {
        switch self {
        case .iosConsultation:
            return 299
        case .careerAdvice:
            return 199
        case .codeReview:
            return 149
        case .technicalInterview:
            return 249
        case .architectureDesign:
            return 399
        case .productStrategy:
            return 499
        }
    }
}

enum AppointmentStatus: String, Codable {
    case pending = "待确认"
    case confirmed = "已确认"
    case inProgress = "进行中"
    case completed = "已完成"
    case cancelled = "已取消"
    case noShow = "未出席"
}

enum PaymentStatus: String, Codable {
    case pending = "待支付"
    case processing = "支付中"
    case completed = "已支付"
    case failed = "支付失败"
    case refunded = "已退款"
}

enum PaymentMethod: String, Codable {
    case wechatPay = "微信支付"
    case alipay = "支付宝"
    case applePay = "Apple Pay"
    case stripe = "Stripe"
    case bankCard = "银行卡"
}

struct Expert: Codable, Identifiable {
    let id = UUID()
    let name: String
    let title: String
    let company: String?
    let bio: String
    let avatar: String?
    let specialties: [ServiceType]
    let experience: Int // years
    let rating: Double
    let reviewCount: Int
    let hourlyRate: Decimal
    let availableHours: [AvailableTimeSlot]
    let isActive: Bool = true
    
    init(name: String, title: String, bio: String, specialties: [ServiceType], experience: Int, hourlyRate: Decimal, company: String? = nil, avatar: String? = nil) {
        self.name = name
        self.title = title
        self.company = company
        self.bio = bio
        self.avatar = avatar
        self.specialties = specialties
        self.experience = experience
        self.hourlyRate = hourlyRate
        self.rating = 5.0
        self.reviewCount = 0
        self.availableHours = []
        // Note: id, isActive have default values
    }
}

struct AvailableTimeSlot: Codable, Identifiable {
    let id = UUID()
    let startTime: Date
    let endTime: Date
    let isBooked: Bool = false
    let expertID: UUID
    
    init(startTime: Date, endTime: Date, expertID: UUID) {
        self.startTime = startTime
        self.endTime = endTime
        self.expertID = expertID
        // Note: id and isBooked have default values
    }
    
    var duration: TimeInterval {
        endTime.timeIntervalSince(startTime)
    }
}