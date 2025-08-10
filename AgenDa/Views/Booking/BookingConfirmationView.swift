//
//  BookingConfirmationView.swift
//  AgenDa
//
//  Created by Gaoyang Wang on 2025-08-05.
//

import SwiftUI

struct BookingConfirmationView: View {
    let expert: Expert
    let serviceType: ServiceType
    let timeSlot: AvailableTimeSlot
    
    @StateObject private var appointmentService = AppointmentService()
    @State private var topic: String = ""
    @State private var description: String = ""
    @State private var selectedPaymentMethod: PaymentMethod = .wechatPay
    @State private var showingPaymentSheet = false
    @State private var bookingComplete = false
    @State private var showingError = false
    @State private var errorMessage = ""
    
    @Environment(\.dismiss) private var dismiss
    
    private var totalPrice: Decimal {
        serviceType.basePrice
    }
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // Booking Summary
                    bookingSummary
                    
                    // Consultation Details
                    consultationDetails
                    
                    // Payment Method Selection
                    paymentMethodSelection
                    
                    // Total and Book Button
                    totalAndBookSection
                }
                .padding()
            }
            .navigationTitle("确认预约")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("取消") {
                        dismiss()
                    }
                }
            }
            .sheet(isPresented: $showingPaymentSheet) {
                PaymentView(
                    expert: expert,
                    serviceType: serviceType,
                    timeSlot: timeSlot,
                    paymentMethod: selectedPaymentMethod,
                    amount: totalPrice,
                    topic: topic,
                    description: description
                )
            }
            .alert("预约失败", isPresented: $showingError) {
                Button("确定") { }
            } message: {
                Text(errorMessage)
            }
            .alert("预约成功", isPresented: $bookingComplete) {
                Button("确定") {
                    dismiss()
                }
            } message: {
                Text("您的预约已确认，请按时参加咨询。")
            }
        }
    }
    
    private var bookingSummary: some View {
        VStack(spacing: 16) {
            // Expert Info
            HStack(spacing: 12) {
                AsyncImage(url: URL(string: expert.avatar ?? "")) { image in
                    image
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                } placeholder: {
                    Image(systemName: "person.circle.fill")
                        .font(.system(size: 50))
                        .foregroundColor(.gray)
                }
                .frame(width: 50, height: 50)
                .clipShape(Circle())
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(expert.name)
                        .font(.headline)
                        .fontWeight(.semibold)
                    
                    Text(expert.title)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
            }
            
            Divider()
            
            // Service and Time Details
            VStack(spacing: 12) {
                HStack {
                    Text("咨询服务")
                        .foregroundColor(.secondary)
                    Spacer()
                    Text(serviceType.rawValue)
                        .fontWeight(.medium)
                }
                
                HStack {
                    Text("咨询时长")
                        .foregroundColor(.secondary)
                    Spacer()
                    Text("\(Int(serviceType.duration / 60))分钟")
                        .fontWeight(.medium)
                }
                
                HStack {
                    Text("预约时间")
                        .foregroundColor(.secondary)
                    Spacer()
                    VStack(alignment: .trailing, spacing: 2) {
                        Text(formatDate(timeSlot.startTime))
                            .fontWeight(.medium)
                        Text(formatTimeRange(timeSlot))
                            .font(.subheadline)
                            .foregroundColor(.blue)
                    }
                }
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
    
    private var consultationDetails: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("咨询详情")
                .font(.headline)
            
            VStack(alignment: .leading, spacing: 12) {
                Text("咨询主题")
                    .font(.subheadline)
                    .fontWeight(.medium)
                
                TextField("请简述您的咨询主题", text: $topic)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
            }
            
            VStack(alignment: .leading, spacing: 12) {
                Text("详细描述（可选）")
                    .font(.subheadline)
                    .fontWeight(.medium)
                
                TextField("请详细描述您的问题或需求", text: $description, axis: .vertical)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                    .lineLimit(3...6)
            }
        }
    }
    
    private var paymentMethodSelection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("支付方式")
                .font(.headline)
            
            VStack(spacing: 12) {
                PaymentMethodRow(
                    method: .wechatPay,
                    icon: "message.fill",
                    color: .green,
                    isSelected: selectedPaymentMethod == .wechatPay
                ) {
                    selectedPaymentMethod = .wechatPay
                }
                
                PaymentMethodRow(
                    method: .alipay,
                    icon: "creditcard.fill",
                    color: .blue,
                    isSelected: selectedPaymentMethod == .alipay
                ) {
                    selectedPaymentMethod = .alipay
                }
                
                PaymentMethodRow(
                    method: .applePay,
                    icon: "applelogo",
                    color: .black,
                    isSelected: selectedPaymentMethod == .applePay
                ) {
                    selectedPaymentMethod = .applePay
                }
            }
        }
    }
    
    private var totalAndBookSection: some View {
        VStack(spacing: 16) {
            HStack {
                Text("总费用")
                    .font(.headline)
                
                Spacer()
                
                Text("¥\(totalPrice)")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.blue)
            }
            .padding()
            .background(Color.blue.opacity(0.1))
            .cornerRadius(12)
            
            Button(action: {
                bookAppointment()
            }) {
                if appointmentService.isLoading {
                    HStack {
                        ProgressView()
                            .scaleEffect(0.8)
                        Text("处理中...")
                    }
                } else {
                    Text("确认预约并支付")
                        .fontWeight(.semibold)
                }
            }
            .frame(maxWidth: .infinity)
            .padding()
            .background(topic.isEmpty ? Color.gray : Color.blue)
            .foregroundColor(.white)
            .cornerRadius(12)
            .disabled(topic.isEmpty || appointmentService.isLoading)
            
            Text("点击确认即表示同意《预约服务协议》")
                .font(.caption)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
    }
    
    private func bookAppointment() {
        Task {
            do {
                let appointment = try await appointmentService.bookAppointment(
                    expertID: expert.id,
                    serviceType: serviceType,
                    timeSlot: timeSlot,
                    topic: topic,
                    description: description.isEmpty ? nil : description
                )
                
                // 处理支付
                try await appointmentService.processPayment(
                    for: appointment.id,
                    paymentMethod: selectedPaymentMethod
                )
                
                bookingComplete = true
                
            } catch {
                errorMessage = error.localizedDescription
                showingError = true
            }
        }
    }
    
    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .full
        formatter.locale = Locale(identifier: "zh_CN")
        return formatter.string(from: date)
    }
    
    private func formatTimeRange(_ timeSlot: AvailableTimeSlot) -> String {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        formatter.locale = Locale(identifier: "zh_CN")
        
        let startTime = formatter.string(from: timeSlot.startTime)
        let endTime = formatter.string(from: timeSlot.endTime)
        
        return "\(startTime) - \(endTime)"
    }
}

struct PaymentMethodRow: View {
    let method: PaymentMethod
    let icon: String
    let color: Color
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                Image(systemName: icon)
                    .font(.title3)
                    .foregroundColor(color)
                    .frame(width: 24)
                
                Text(method.rawValue)
                    .font(.subheadline)
                    .fontWeight(.medium)
                
                Spacer()
                
                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .foregroundColor(isSelected ? .blue : .gray)
            }
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(isSelected ? Color.blue : Color(.systemGray4), lineWidth: isSelected ? 2 : 1)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(isSelected ? Color.blue.opacity(0.1) : Color(.systemBackground))
                    )
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
}

#Preview {
    BookingConfirmationView(
        expert: Expert(
            name: "张工程师",
            title: "高级iOS开发工程师",
            bio: "10年iOS开发经验",
            specialties: [.iosConsultation],
            experience: 10,
            hourlyRate: 299
        ),
        serviceType: .iosConsultation,
        timeSlot: AvailableTimeSlot(
            startTime: Date(),
            endTime: Date().addingTimeInterval(3600),
            expertID: UUID()
        )
    )
}