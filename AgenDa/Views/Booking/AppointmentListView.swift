//
//  AppointmentListView.swift
//  AgenDa
//
//  Created by Gaoyang Wang on 2025-08-05.
//

import SwiftUI

struct AppointmentListView: View {
    @StateObject private var appointmentService = AppointmentService()
    @State private var selectedTab: AppointmentTab = .upcoming
    
    enum AppointmentTab: CaseIterable {
        case upcoming, completed, cancelled
        
        var title: String {
            switch self {
            case .upcoming: return "即将到来"
            case .completed: return "已完成"
            case .cancelled: return "已取消"
            }
        }
    }
    
    private var filteredAppointments: [Appointment] {
        let now = Date()
        switch selectedTab {
        case .upcoming:
            return appointmentService.userAppointments.filter {
                $0.scheduledTime > now && ($0.status == .confirmed || $0.status == .pending)
            }
        case .completed:
            return appointmentService.userAppointments.filter {
                $0.status == .completed
            }
        case .cancelled:
            return appointmentService.userAppointments.filter {
                $0.status == .cancelled
            }
        }
    }
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Tab Picker
                Picker("预约状态", selection: $selectedTab) {
                    ForEach(AppointmentTab.allCases, id: \.self) { tab in
                        Text(tab.title).tag(tab)
                    }
                }
                .pickerStyle(.segmented)
                .padding()
                
                // Appointments List
                if filteredAppointments.isEmpty {
                    Spacer()
                    emptyStateView
                    Spacer()
                } else {
                    List(filteredAppointments) { appointment in
                        AppointmentRowView(
                            appointment: appointment,
                            expert: appointmentService.getExpert(by: appointment.expertID)
                        )
                    }
                    .listStyle(PlainListStyle())
                }
            }
            .navigationTitle("我的预约")
            .navigationBarTitleDisplayMode(.large)
            .refreshable {
                // Refresh appointments from server
            }
        }
    }
    
    private var emptyStateView: some View {
        VStack(spacing: 16) {
            Image(systemName: selectedTab == .upcoming ? "calendar.badge.clock" : "calendar.badge.checkmark")
                .font(.system(size: 60))
                .foregroundColor(.gray)
            
            Text(emptyStateText)
                .font(.headline)
                .foregroundColor(.secondary)
            
            Text(emptyStateSubtext)
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding()
    }
    
    private var emptyStateText: String {
        switch selectedTab {
        case .upcoming: return "暂无即将到来的预约"
        case .completed: return "暂无已完成的预约"
        case .cancelled: return "暂无已取消的预约"
        }
    }
    
    private var emptyStateSubtext: String {
        switch selectedTab {
        case .upcoming: return "预约专家咨询，获得专业指导"
        case .completed: return "完成的咨询记录将显示在这里"
        case .cancelled: return "取消的预约记录将显示在这里"
        }
    }
}

struct AppointmentRowView: View {
    let appointment: Appointment
    let expert: Expert?
    
    @State private var showingCancelAlert = false
    @StateObject private var appointmentService = AppointmentService()
    
    var body: some View {
        VStack(spacing: 12) {
            // Header
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(appointment.serviceType.rawValue)
                        .font(.headline)
                        .fontWeight(.semibold)
                    
                    if let expert = expert {
                        Text("咨询师：\(expert.name)")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                }
                
                Spacer()
                
                StatusBadge(status: appointment.status)
            }
            
            // Time and Details
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Image(systemName: "calendar")
                        .foregroundColor(.blue)
                        .frame(width: 20)
                    
                    Text(formatDate(appointment.scheduledTime))
                        .font(.subheadline)
                }
                
                HStack {
                    Image(systemName: "clock")
                        .foregroundColor(.blue)
                        .frame(width: 20)
                    
                    Text("\(formatTime(appointment.scheduledTime)) (\(Int(appointment.duration / 60))分钟)")
                        .font(.subheadline)
                }
                
                if let topic = appointment.topic {
                    HStack {
                        Image(systemName: "text.bubble")
                            .foregroundColor(.blue)
                            .frame(width: 20)
                        
                        Text(topic)
                            .font(.subheadline)
                            .lineLimit(2)
                    }
                }
                
                HStack {
                    Image(systemName: "creditcard")
                        .foregroundColor(.blue)
                        .frame(width: 20)
                    
                    Text("¥\(appointment.price)")
                        .font(.subheadline)
                        .fontWeight(.medium)
                    
                    Spacer()
                    
                    PaymentStatusBadge(status: appointment.paymentStatus)
                }
            }
            
            // Action Buttons
            if appointment.status == .pending || appointment.status == .confirmed {
                HStack(spacing: 12) {
                    if appointment.scheduledTime.timeIntervalSinceNow > 3600 { // Can cancel if more than 1 hour away
                        Button("取消预约") {
                            showingCancelAlert = true
                        }
                        .foregroundColor(.red)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        .background(Color.red.opacity(0.1))
                        .cornerRadius(8)
                    }
                    
                    Spacer()
                    
                    if appointment.status == .confirmed && abs(appointment.scheduledTime.timeIntervalSinceNow) < 900 { // 15 minutes before/after
                        Button("进入咨询") {
                            // Launch video call or meeting
                        }
                        .foregroundColor(.white)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        .background(Color.green)
                        .cornerRadius(8)
                    }
                }
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.1), radius: 2, x: 0, y: 1)
        .alert("确认取消", isPresented: $showingCancelAlert) {
            Button("取消", role: .cancel) { }
            Button("确认取消", role: .destructive) {
                cancelAppointment()
            }
        } message: {
            Text("确定要取消这次预约吗？取消后费用将退回到原支付方式。")
        }
    }
    
    private func cancelAppointment() {
        Task {
            do {
                try await appointmentService.cancelAppointment(appointment.id)
            } catch {
                // Handle error
            }
        }
    }
    
    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.locale = Locale(identifier: "zh_CN")
        return formatter.string(from: date)
    }
    
    private func formatTime(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        formatter.locale = Locale(identifier: "zh_CN")
        return formatter.string(from: date)
    }
}

struct StatusBadge: View {
    let status: AppointmentStatus
    
    var body: some View {
        Text(status.rawValue)
            .font(.caption)
            .fontWeight(.medium)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(backgroundColor)
            .foregroundColor(textColor)
            .cornerRadius(6)
    }
    
    private var backgroundColor: Color {
        switch status {
        case .pending: return .orange.opacity(0.2)
        case .confirmed: return .blue.opacity(0.2)
        case .inProgress: return .green.opacity(0.2)
        case .completed: return .gray.opacity(0.2)
        case .cancelled: return .red.opacity(0.2)
        case .noShow: return .red.opacity(0.2)
        }
    }
    
    private var textColor: Color {
        switch status {
        case .pending: return .orange
        case .confirmed: return .blue
        case .inProgress: return .green
        case .completed: return .gray
        case .cancelled: return .red
        case .noShow: return .red
        }
    }
}

struct PaymentStatusBadge: View {
    let status: PaymentStatus
    
    var body: some View {
        Text(status.rawValue)
            .font(.caption)
            .fontWeight(.medium)
            .padding(.horizontal, 6)
            .padding(.vertical, 2)
            .background(backgroundColor)
            .foregroundColor(textColor)
            .cornerRadius(4)
    }
    
    private var backgroundColor: Color {
        switch status {
        case .pending: return .orange.opacity(0.2)
        case .processing: return .blue.opacity(0.2)
        case .completed: return .green.opacity(0.2)
        case .failed: return .red.opacity(0.2)
        case .refunded: return .gray.opacity(0.2)
        }
    }
    
    private var textColor: Color {
        switch status {
        case .pending: return .orange
        case .processing: return .blue
        case .completed: return .green
        case .failed: return .red
        case .refunded: return .gray
        }
    }
}

#Preview {
    AppointmentListView()
}