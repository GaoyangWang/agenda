//
//  AuthenticationService.swift
//  AgenDa
//
//  Created by Gaoyang Wang on 2025-08-05.
//

import Foundation
import AuthenticationServices
import CryptoKit

@MainActor
class AuthenticationService: ObservableObject {
    @Published var currentUser: User?
    @Published var isAuthenticated: Bool = false
    @Published var isLoading: Bool = false
    
    private let userDefaults = UserDefaults.standard
    private let userKey = "current_user"
    
    init() {
        loadCurrentUser()
    }
    
    // MARK: - Phone Number Authentication
    
    func sendVerificationCode(to phoneNumber: String) async throws {
        guard isValidPhoneNumber(phoneNumber) else {
            throw AuthError.invalidPhoneNumber
        }
        
        isLoading = true
        
        // 模拟发送验证码到手机
        try await Task.sleep(nanoseconds: 1_000_000_000) // 1 second delay
        
        // 在实际应用中，这里会调用短信服务API
        print("验证码已发送到 \(phoneNumber)")
        
        isLoading = false
    }
    
    func loginWithPhone(_ phoneNumber: String, verificationCode: String) async throws {
        guard isValidPhoneNumber(phoneNumber) else {
            throw AuthError.invalidPhoneNumber
        }
        
        guard isValidVerificationCode(verificationCode) else {
            throw AuthError.invalidVerificationCode
        }
        
        isLoading = true
        
        // 模拟验证码验证
        try await Task.sleep(nanoseconds: 1_000_000_000)
        
        // 创建或获取用户
        let user = User(displayName: "用户\(phoneNumber.suffix(4))", phone: phoneNumber)
        
        await setCurrentUser(user)
        isLoading = false
    }
    
    // MARK: - Email Authentication
    
    func registerWithEmail(_ email: String, password: String, displayName: String) async throws {
        guard isValidEmail(email) else {
            throw AuthError.invalidEmail
        }
        
        isLoading = true
        
        // 模拟注册过程
        try await Task.sleep(nanoseconds: 1_500_000_000)
        
        let user = User(displayName: displayName, email: email)
        
        await setCurrentUser(user)
        isLoading = false
    }
    
    func loginWithEmail(_ email: String, password: String) async throws {
        guard isValidEmail(email) else {
            throw AuthError.invalidEmail
        }
        
        isLoading = true
        
        // 模拟登录验证
        try await Task.sleep(nanoseconds: 1_000_000_000)
        
        // 在实际应用中，这里会验证邮箱和密码
        let user = User(displayName: "用户", email: email)
        
        await setCurrentUser(user)
        isLoading = false
    }
    
    // MARK: - Apple Sign In
    
    func signInWithApple() async throws {
        let request = ASAuthorizationAppleIDProvider().createRequest()
        request.requestedScopes = [.fullName, .email]
        
        // 在实际应用中，需要实现 ASAuthorizationControllerDelegate
        // 这里模拟成功登录
        isLoading = true
        try await Task.sleep(nanoseconds: 1_000_000_000)
        
        var user = User(displayName: "Apple用户")
        user.appleID = "apple_user_id"
        
        await setCurrentUser(user)
        isLoading = false
    }
    
    // MARK: - WeChat Login (模拟)
    
    func signInWithWeChat() async throws {
        isLoading = true
        
        // 模拟微信登录
        try await Task.sleep(nanoseconds: 1_500_000_000)
        
        var user = User(displayName: "微信用户")
        user.wechatID = "wechat_user_id"
        
        await setCurrentUser(user)
        isLoading = false
    }
    
    // MARK: - User Management
    
    func logout() {
        currentUser = nil
        isAuthenticated = false
        userDefaults.removeObject(forKey: userKey)
    }
    
    private func setCurrentUser(_ user: User) async {
        var updatedUser = user
        updatedUser.lastLoginAt = Date()
        updatedUser.isVerified = true
        
        currentUser = updatedUser
        isAuthenticated = true
        
        // 保存用户信息到本地
        saveCurrentUser(updatedUser)
    }
    
    private func saveCurrentUser(_ user: User) {
        if let encoded = try? JSONEncoder().encode(user) {
            userDefaults.set(encoded, forKey: userKey)
        }
    }
    
    private func loadCurrentUser() {
        guard let data = userDefaults.data(forKey: userKey),
              let user = try? JSONDecoder().decode(User.self, from: data) else {
            return
        }
        
        currentUser = user
        isAuthenticated = true
    }
    
    // MARK: - Validation Helpers
    
    private func isValidPhoneNumber(_ phone: String) -> Bool {
        let phoneRegex = "^1[3-9]\\d{9}$" // 中国手机号格式
        let predicate = NSPredicate(format: "SELF MATCHES %@", phoneRegex)
        return predicate.evaluate(with: phone)
    }
    
    private func isValidEmail(_ email: String) -> Bool {
        let emailRegex = "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,64}"
        let predicate = NSPredicate(format: "SELF MATCHES %@", emailRegex)
        return predicate.evaluate(with: email)
    }
    
    private func isValidVerificationCode(_ code: String) -> Bool {
        // 模拟验证码验证，实际应用中需要与服务器验证
        return code.count == 6 && code.allSatisfy { $0.isNumber }
    }
}
