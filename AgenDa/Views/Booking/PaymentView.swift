//
//  PaymentView.swift
//  AgenDa
//
//  Created by Gaoyang Wang on 2025-08-05.
//

import SwiftUI

struct PaymentView: View {
    let expert: Expert
    let serviceType: ServiceType
    let timeSlot: AvailableTimeSlot
    let paymentMethod: PaymentMethod
    let amount: Decimal
    let topic: String
    let description: String?
    
    @State private var isProcessing = false
    @State private var paymentComplete = false
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            VStack(spacing: 30) {
                Spacer()
                
                // Payment Icon
                Image(systemName: paymentMethodIcon)
                    .font(.system(size: 80))
                    .foregroundColor(paymentMethodColor)
                
                // Payment Info
                VStack(spacing: 16) {
                    Text("支付 ¥\(amount)")
                        .font(.title)
                        .fontWeight(.bold)
                    
                    Text("使用 \(paymentMethod.rawValue)")
                        .font(.headline)
                        .foregroundColor(.secondary)
                    
                    VStack(spacing: 8) {
                        Text("咨询师：\(expert.name)")
                        Text("服务：\(serviceType.rawValue)")
                        Text("时间：\(formatTime(timeSlot.startTime))")
                    }
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                }
                
                // Payment Button
                Button(action: processPayment) {
                    if isProcessing {
                        HStack {
                            ProgressView()
                                .scaleEffect(0.8)
                            Text("处理中...")
                        }
                    } else {
                        Text("确认支付")
                            .fontWeight(.semibold)
                    }
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(isProcessing ? Color.gray : Color.blue)
                .foregroundColor(.white)
                .cornerRadius(12)
                .disabled(isProcessing)
                .padding(.horizontal)
                
                Spacer()
            }
            .navigationTitle("确认支付")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("取消") {
                        dismiss()
                    }
                }
            }
            .alert("支付成功", isPresented: $paymentComplete) {
                Button("确定") {
                    dismiss()
                }
            } message: {
                Text("预约已确认，请按时参加咨询。")
            }
        }
    }
    
    private var paymentMethodIcon: String {
        switch paymentMethod {
        case .wechatPay: return "message.circle.fill"
        case .alipay: return "creditcard.circle.fill"
        case .applePay: return "applelogo"
        case .stripe: return "creditcard.circle.fill"
        case .bankCard: return "creditcard.circle.fill"
        }
    }
    
    private var paymentMethodColor: Color {
        switch paymentMethod {
        case .wechatPay: return .green
        case .alipay: return .blue
        case .applePay: return .black
        case .stripe: return .purple
        case .bankCard: return .blue
        }
    }
    
    private func processPayment() {
        isProcessing = true
        
        // 模拟支付处理
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
            isProcessing = false
            paymentComplete = true
        }
    }
    
    private func formatTime(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        formatter.locale = Locale(identifier: "zh_CN")
        return formatter.string(from: date)
    }
}

#Preview {
    PaymentView(
        expert: Expert(
            name: "张工程师",
            title: "iOS开发工程师",
            bio: "经验丰富",
            specialties: [.iosConsultation],
            experience: 10,
            hourlyRate: 299
        ),
        serviceType: .iosConsultation,
        timeSlot: AvailableTimeSlot(
            startTime: Date(),
            endTime: Date().addingTimeInterval(3600),
            expertID: UUID()
        ),
        paymentMethod: .wechatPay,
        amount: 299,
        topic: "iOS开发问题",
        description: nil
    )
}