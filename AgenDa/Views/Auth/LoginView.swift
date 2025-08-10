//
//  LoginView.swift
//  AgenDa
//
//  Created by Gaoyang Wang on 2025-08-05.
//

import SwiftUI
import AuthenticationServices

struct LoginView: View {
    @StateObject private var authService = AuthenticationService()
    @State private var selectedTab: LoginTab = .phone
    @State private var phoneNumber: String = ""
    @State private var verificationCode: String = ""
    @State private var email: String = ""
    @State private var password: String = ""
    @State private var displayName: String = ""
    @State private var isRegistering: Bool = false
    @State private var codeSent: Bool = false
    @State private var countdown: Int = 60
    @State private var showingError: Bool = false
    @State private var errorMessage: String = ""
    
    @Environment(\.dismiss) private var dismiss
    
    enum LoginTab: CaseIterable {
        case phone, email, thirdParty
        
        var title: String {
            switch self {
            case .phone: return "手机登录"
            case .email: return "邮箱登录"
            case .thirdParty: return "快捷登录"
            }
        }
    }
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 30) {
                    // Header
                    VStack(spacing: 16) {
                        Image(systemName: "person.circle.fill")
                            .font(.system(size: 80))
                            .foregroundColor(.blue)
                        
                        Text("登录 AgenDa")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                        
                        Text("连接AI智能助手和专家咨询")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    .padding(.top)
                    
                    // Tab Selection
                    Picker("登录方式", selection: $selectedTab) {
                        ForEach(LoginTab.allCases, id: \.self) { tab in
                            Text(tab.title).tag(tab)
                        }
                    }
                    .pickerStyle(.segmented)
                    
                    // Login Forms
                    Group {
                        switch selectedTab {
                        case .phone:
                            phoneLoginForm
                        case .email:
                            emailLoginForm
                        case .thirdParty:
                            thirdPartyLoginForm
                        }
                    }
                    .padding(.horizontal)
                    
                    Spacer()
                }
                .padding()
            }
            .navigationTitle("用户登录")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("跳过") {
                        dismiss()
                    }
                }
            }
            .alert("登录错误", isPresented: $showingError) {
                Button("确定") { }
            } message: {
                Text(errorMessage)
            }
            .onChange(of: authService.isAuthenticated) { isAuthenticated in
                if isAuthenticated {
                    dismiss()
                }
            }
        }
    }
    
    private var phoneLoginForm: some View {
        VStack(spacing: 20) {
            // Phone Number Input
            VStack(alignment: .leading, spacing: 8) {
                Text("手机号")
                    .font(.headline)
                
                HStack {
                    Text("+86")
                        .foregroundColor(.secondary)
                        .padding(.leading, 12)
                    
                    TextField("请输入手机号", text: $phoneNumber)
                        .keyboardType(.numberPad)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                }
            }
            
            // Verification Code
            if codeSent {
                VStack(alignment: .leading, spacing: 8) {
                    Text("验证码")
                        .font(.headline)
                    
                    HStack {
                        TextField("请输入验证码", text: $verificationCode)
                            .keyboardType(.numberPad)
                            .textFieldStyle(RoundedBorderTextFieldStyle())
                        
                        Button(countdown > 0 ? "\(countdown)s" : "重新发送") {
                            sendVerificationCode()
                        }
                        .disabled(countdown > 0)
                        .foregroundColor(countdown > 0 ? .secondary : .blue)
                    }
                }
            }
            
            // Action Button
            Button(action: {
                if codeSent {
                    loginWithPhone()
                } else {
                    sendVerificationCode()
                }
            }) {
                if authService.isLoading {
                    HStack {
                        ProgressView()
                            .scaleEffect(0.8)
                        Text("处理中...")
                    }
                } else {
                    Text(codeSent ? "登录" : "发送验证码")
                }
            }
            .frame(maxWidth: .infinity)
            .padding()
            .background(phoneNumber.count == 11 ? Color.blue : Color.gray)
            .foregroundColor(.white)
            .cornerRadius(12)
            .disabled(phoneNumber.count != 11 || authService.isLoading)
            
            Text("登录即表示同意《用户协议》和《隐私政策》")
                .font(.caption)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
    }
    
    private var emailLoginForm: some View {
        VStack(spacing: 20) {
            VStack(alignment: .leading, spacing: 8) {
                Text("邮箱")
                    .font(.headline)
                
                TextField("请输入邮箱地址", text: $email)
                    .keyboardType(.emailAddress)
                    .autocapitalization(.none)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
            }
            
            if isRegistering {
                VStack(alignment: .leading, spacing: 8) {
                    Text("姓名")
                        .font(.headline)
                    
                    TextField("请输入您的姓名", text: $displayName)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                }
            }
            
            VStack(alignment: .leading, spacing: 8) {
                Text("密码")
                    .font(.headline)
                
                SecureField("请输入密码", text: $password)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
            }
            
            Button(action: {
                if isRegistering {
                    registerWithEmail()
                } else {
                    loginWithEmail()
                }
            }) {
                if authService.isLoading {
                    HStack {
                        ProgressView()
                            .scaleEffect(0.8)
                        Text("处理中...")
                    }
                } else {
                    Text(isRegistering ? "注册" : "登录")
                }
            }
            .frame(maxWidth: .infinity)
            .padding()
            .background(!email.isEmpty && !password.isEmpty ? Color.blue : Color.gray)
            .foregroundColor(.white)
            .cornerRadius(12)
            .disabled(email.isEmpty || password.isEmpty || authService.isLoading)
            
            Button(isRegistering ? "已有账号？点击登录" : "没有账号？点击注册") {
                isRegistering.toggle()
            }
            .foregroundColor(.blue)
        }
    }
    
    private var thirdPartyLoginForm: some View {
        VStack(spacing: 20) {
            Text("选择快捷登录方式")
                .font(.headline)
                .padding(.bottom)
            
            // Apple Sign In
            SignInWithAppleButton(.signIn) { request in
                // Configure Apple Sign In request
            } onCompletion: { result in
                Task {
                    do {
                        try await authService.signInWithApple()
                    } catch {
                        showError(error.localizedDescription)
                    }
                }
            }
            .frame(height: 50)
            .cornerRadius(12)
            
            // WeChat Login
            Button(action: {
                Task {
                    do {
                        try await authService.signInWithWeChat()
                    } catch {
                        showError(error.localizedDescription)
                    }
                }
            }) {
                HStack {
                    Image(systemName: "message.fill")
                        .foregroundColor(.green)
                    Text("微信登录")
                        .fontWeight(.medium)
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.green.opacity(0.1))
                .cornerRadius(12)
            }
            
            // More login options can be added here
            Text("更多登录方式即将推出")
                .font(.caption)
                .foregroundColor(.secondary)
                .padding(.top)
        }
    }
    
    // MARK: - Actions
    
    private func sendVerificationCode() {
        Task {
            do {
                try await authService.sendVerificationCode(to: phoneNumber)
                codeSent = true
                startCountdown()
            } catch {
                showError(error.localizedDescription)
            }
        }
    }
    
    private func loginWithPhone() {
        Task {
            do {
                try await authService.loginWithPhone(phoneNumber, verificationCode: verificationCode)
            } catch {
                showError(error.localizedDescription)
            }
        }
    }
    
    private func registerWithEmail() {
        Task {
            do {
                try await authService.registerWithEmail(email, password: password, displayName: displayName)
            } catch {
                showError(error.localizedDescription)
            }
        }
    }
    
    private func loginWithEmail() {
        Task {
            do {
                try await authService.loginWithEmail(email, password: password)
            } catch {
                showError(error.localizedDescription)
            }
        }
    }
    
    private func startCountdown() {
        countdown = 60
        Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { timer in
            countdown -= 1
            if countdown <= 0 {
                timer.invalidate()
            }
        }
    }
    
    private func showError(_ message: String) {
        errorMessage = message
        showingError = true
    }
}

#Preview {
    LoginView()
}