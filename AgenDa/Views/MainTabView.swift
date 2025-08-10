//
//  MainTabView.swift
//  AgenDa
//
//  Created by Gaoyang Wang on 2025-08-05.
//

import SwiftUI

struct MainTabView: View {
    @StateObject private var authService = AuthenticationService()
    @State private var selectedTab: Tab = .chat
    
    enum Tab: CaseIterable {
        case chat, experts, appointments, profile
        
        var title: String {
            switch self {
            case .chat: return "AI助手"
            case .experts: return "专家咨询"
            case .appointments: return "我的预约"
            case .profile: return "个人中心"
            }
        }
        
        var icon: String {
            switch self {
            case .chat: return "message.circle.fill"
            case .experts: return "person.2.circle.fill"
            case .appointments: return "calendar.circle.fill"
            case .profile: return "person.crop.circle.fill"
            }
        }
    }
    
    var body: some View {
        TabView(selection: $selectedTab) {
            // AI Chat
            ChatView()
                .tabItem {
                    Image(systemName: Tab.chat.icon)
                    Text(Tab.chat.title)
                }
                .tag(Tab.chat)
            
            // Expert Consultation
            ExpertListView()
                .tabItem {
                    Image(systemName: Tab.experts.icon)
                    Text(Tab.experts.title)
                }
                .tag(Tab.experts)
            
            // Appointments
            if authService.isAuthenticated {
                AppointmentListView()
                    .tabItem {
                        Image(systemName: Tab.appointments.icon)
                        Text(Tab.appointments.title)
                    }
                    .tag(Tab.appointments)
            } else {
                LoginPromptView(authService: authService)
                    .tabItem {
                        Image(systemName: Tab.appointments.icon)
                        Text(Tab.appointments.title)
                    }
                    .tag(Tab.appointments)
            }
            
            // Profile
            if authService.isAuthenticated {
                ProfileView(authService: authService)
                    .tabItem {
                        Image(systemName: Tab.profile.icon)
                        Text(Tab.profile.title)
                    }
                    .tag(Tab.profile)
            } else {
                LoginPromptView(authService: authService)
                    .tabItem {
                        Image(systemName: Tab.profile.icon)
                        Text(Tab.profile.title)
                    }
                    .tag(Tab.profile)
            }
        }
        .accentColor(.blue)
    }
}

struct LoginPromptView: View {
    @ObservedObject var authService: AuthenticationService
    @State private var showingLogin = false
    
    var body: some View {
        NavigationView {
            VStack(spacing: 30) {
                Spacer()
                
                VStack(spacing: 20) {
                    Image(systemName: "person.crop.circle")
                        .font(.system(size: 80))
                        .foregroundColor(.blue)
                    
                    Text("登录后查看更多功能")
                        .font(.title2)
                        .fontWeight(.semibold)
                    
                    Text("登录后可以预约专家咨询、查看预约记录、管理个人信息等")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                }
                
                Button("立即登录") {
                    showingLogin = true
                }
                .font(.headline)
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.blue)
                .cornerRadius(12)
                .padding(.horizontal)
                
                Spacer()
            }
            .navigationTitle("登录")
            .navigationBarTitleDisplayMode(.inline)
            .sheet(isPresented: $showingLogin) {
                LoginView()
            }
        }
    }
}

struct ProfileView: View {
    @ObservedObject var authService: AuthenticationService
    @State private var showingSettings = false
    
    var body: some View {
        NavigationView {
            List {
                // User Info Section
                if let user = authService.currentUser {
                    Section {
                        HStack(spacing: 16) {
                            AsyncImage(url: URL(string: user.avatar ?? "")) { image in
                                image
                                    .resizable()
                                    .aspectRatio(contentMode: .fill)
                            } placeholder: {
                                Image(systemName: "person.crop.circle.fill")
                                    .font(.system(size: 60))
                                    .foregroundColor(.gray)
                            }
                            .frame(width: 60, height: 60)
                            .clipShape(Circle())
                            
                            VStack(alignment: .leading, spacing: 4) {
                                Text(user.displayName)
                                    .font(.headline)
                                    .fontWeight(.semibold)
                                
                                if let phone = user.phone {
                                    Text(phone)
                                        .font(.subheadline)
                                        .foregroundColor(.secondary)
                                }
                                
                                if let email = user.email {
                                    Text(email)
                                        .font(.subheadline)
                                        .foregroundColor(.secondary)
                                }
                            }
                            
                            Spacer()
                        }
                        .padding(.vertical, 8)
                    }
                }
                
                // Menu Items
                Section("预约管理") {
                    NavigationLink(destination: AppointmentListView()) {
                        Label("我的预约", systemImage: "calendar")
                    }
                    
                    NavigationLink(destination: Text("支付记录")) {
                        Label("支付记录", systemImage: "creditcard")
                    }
                }
                
                Section("应用设置") {
                    Button(action: { showingSettings = true }) {
                        Label("应用设置", systemImage: "gearshape")
                            .foregroundColor(.primary)
                    }
                    
                    NavigationLink(destination: Text("帮助与反馈")) {
                        Label("帮助与反馈", systemImage: "questionmark.circle")
                    }
                    
                    NavigationLink(destination: Text("关于我们")) {
                        Label("关于我们", systemImage: "info.circle")
                    }
                }
                
                Section {
                    Button("退出登录") {
                        authService.logout()
                    }
                    .foregroundColor(.red)
                }
            }
            .navigationTitle("个人中心")
            .navigationBarTitleDisplayMode(.large)
            .sheet(isPresented: $showingSettings) {
                // Settings view can be reused here
                Text("设置界面")
            }
        }
    }
}

#Preview {
    MainTabView()
}