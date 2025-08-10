//
//  User.swift
//  AgenDa
//
//  Created by Gaoyang Wang on 2025-08-05.
//

import Foundation

struct User: Codable, Identifiable {
    let id = UUID()
    var phone: String?
    var email: String?
    var displayName: String
    var avatar: String?
    var isVerified: Bool = false
    var createdAt: Date = Date()
    var lastLoginAt: Date?
    
    // Third-party login info
    var appleID: String?
    var wechatID: String?
    var googleID: String?
    
    // User preferences
    var preferredLanguage: String = "zh-CN"
    var timezone: String = "Asia/Shanghai"
    var enableNotifications: Bool = true
    var enableSMSReminders: Bool = true
    
    init(displayName: String, phone: String? = nil, email: String? = nil) {
        self.displayName = displayName
        self.phone = phone
        self.email = email
    }
}

enum LoginMethod {
    case phone(String, String) // phone, verification code
    case email(String, String) // email, password
    case apple(String) // Apple ID
    case wechat(String) // WeChat ID
    case google(String) // Google ID
}

enum AuthError: LocalizedError {
    case invalidPhoneNumber
    case invalidEmail
    case invalidVerificationCode
    case userNotFound
    case networkError
    case thirdPartyAuthFailed
    
    var errorDescription: String? {
        switch self {
        case .invalidPhoneNumber:
            return "手机号格式不正确"
        case .invalidEmail:
            return "邮箱格式不正确"
        case .invalidVerificationCode:
            return "验证码错误"
        case .userNotFound:
            return "用户不存在"
        case .networkError:
            return "网络连接错误"
        case .thirdPartyAuthFailed:
            return "第三方登录失败"
        }
    }
}