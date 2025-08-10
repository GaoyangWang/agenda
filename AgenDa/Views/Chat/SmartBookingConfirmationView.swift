import SwiftUI

struct SmartBookingConfirmationView: View {
    let serviceType: ServiceType
    let timeSlot: AvailableTimeSlot
    let onConfirm: () -> Void
    let onCancel: () -> Void
    
    @State private var selectedPaymentMethod: PaymentMethod = .applePay
    @State private var isProcessing = false
    @State private var showingPaymentSheet = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            // 标题
            HStack {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundColor(.green)
                Text("预约确认")
                    .font(.title2)
                    .fontWeight(.bold)
            }
            
            // 服务信息
            VStack(alignment: .leading, spacing: 12) {
                Text("服务详情")
                    .font(.headline)
                    .fontWeight(.semibold)
                
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(serviceType.rawValue)
                            .font(.subheadline)
                            .fontWeight(.medium)
                        
                        Text(getServiceDescription())
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    
                    Spacer()
                    
                    Text("¥\(serviceType.basePrice)")
                        .font(.title3)
                        .fontWeight(.bold)
                        .foregroundColor(.blue)
                }
            }
            .padding()
            .background(Color.blue.opacity(0.05))
            .cornerRadius(12)
            
            // 时间信息
            VStack(alignment: .leading, spacing: 12) {
                Text("预约时间")
                    .font(.headline)
                    .fontWeight(.semibold)
                
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(formatDate(timeSlot.startTime))
                            .font(.subheadline)
                            .fontWeight(.medium)
                        
                        Text(formatTime(timeSlot.startTime, timeSlot.endTime))
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    
                    Spacer()
                    
                    Text("\(Int(serviceType.duration / 60))分钟")
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Color.gray.opacity(0.1))
                        .cornerRadius(4)
                }
            }
            .padding()
            .background(Color.green.opacity(0.05))
            .cornerRadius(12)
            
            // 支付方式
            VStack(alignment: .leading, spacing: 12) {
                Text("支付方式")
                    .font(.headline)
                    .fontWeight(.semibold)
                
                LazyVGrid(columns: [
                    GridItem(.flexible()),
                    GridItem(.flexible())
                ], spacing: 12) {
                    ForEach(PaymentMethod.allCases, id: \.self) { method in
                        PaymentMethodCard(
                            method: method,
                            isSelected: selectedPaymentMethod == method,
                            onSelect: { selectedPaymentMethod = method }
                        )
                    }
                }
            }
            .padding()
            .background(Color.orange.opacity(0.05))
            .cornerRadius(12)
            
            // 费用明细
            VStack(alignment: .leading, spacing: 8) {
                Text("费用明细")
                    .font(.headline)
                    .fontWeight(.semibold)
                
                HStack {
                    Text("咨询服务费")
                    Spacer()
                    Text("¥\(serviceType.basePrice)")
                }
                .font(.subheadline)
                
                Divider()
                
                HStack {
                    Text("总计")
                        .fontWeight(.semibold)
                    Spacer()
                    Text("¥\(serviceType.basePrice)")
                        .fontWeight(.bold)
                        .foregroundColor(.blue)
                }
                .font(.subheadline)
            }
            .padding()
            .background(Color.gray.opacity(0.05))
            .cornerRadius(12)
            
            Spacer()
            
            // 操作按钮
            VStack(spacing: 12) {
                Button(action: {
                    showingPaymentSheet = true
                }) {
                    HStack {
                        if isProcessing {
                            ProgressView()
                                .scaleEffect(0.8)
                                .foregroundColor(.white)
                        } else {
                            Text("确认预约并支付")
                                .fontWeight(.semibold)
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.blue)
                    .foregroundColor(.white)
                    .cornerRadius(12)
                }
                .disabled(isProcessing)
                
                Button("取消") {
                    onCancel()
                }
                .font(.subheadline)
                .foregroundColor(.secondary)
            }
        }
        .padding()
        .sheet(isPresented: $showingPaymentSheet) {
            PaymentProcessingView(
                amount: serviceType.basePrice,
                paymentMethod: selectedPaymentMethod,
                onSuccess: {
                    isProcessing = false
                    showingPaymentSheet = false
                    onConfirm()
                },
                onFailure: {
                    isProcessing = false
                    showingPaymentSheet = false
                }
            )
        }
    }
    
    private func getServiceDescription() -> String {
        switch serviceType {
        case .iosConsultation:
            return "iOS开发技术咨询"
        case .careerAdvice:
            return "职业规划指导"
        case .codeReview:
            return "代码审查服务"
        case .technicalInterview:
            return "技术面试指导"
        case .architectureDesign:
            return "架构设计咨询"
        case .productStrategy:
            return "产品策略咨询"
        }
    }
    
    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MM月dd日 EEEE"
        formatter.locale = Locale(identifier: "zh_CN")
        return formatter.string(from: date)
    }
    
    private func formatTime(_ start: Date, _ end: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        return "\(formatter.string(from: start)) - \(formatter.string(from: end))"
    }
}

struct PaymentMethodCard: View {
    let method: PaymentMethod
    let isSelected: Bool
    let onSelect: () -> Void
    
    var body: some View {
        Button(action: onSelect) {
            HStack {
                Image(systemName: getPaymentIcon())
                    .foregroundColor(getPaymentColor())
                    .font(.title2)
                
                Text(method.rawValue)
                    .font(.subheadline)
                    .fontWeight(.medium)
                
                Spacer()
                
                if isSelected {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(.blue)
                }
            }
            .padding()
            .background(isSelected ? Color.blue.opacity(0.1) : Color.gray.opacity(0.05))
            .cornerRadius(8)
        }
        .buttonStyle(PlainButtonStyle())
    }
    
    private func getPaymentIcon() -> String {
        switch method {
        case .wechatPay:
            return "message.circle.fill"
        case .alipay:
            return "creditcard.fill"
        case .applePay:
            return "applelogo"
        case .stripe:
            return "creditcard"
        case .bankCard:
            return "creditcard.fill"
        }
    }
    
    private func getPaymentColor() -> Color {
        switch method {
        case .wechatPay:
            return .green
        case .alipay:
            return .blue
        case .applePay:
            return .black
        case .stripe:
            return .purple
        case .bankCard:
            return .gray
        }
    }
}

struct PaymentProcessingView: View {
    let amount: Decimal
    let paymentMethod: PaymentMethod
    let onSuccess: () -> Void
    let onFailure: () -> Void
    
    @Environment(\.dismiss) var dismiss
    @State private var isProcessing = true
    @State private var processingStep = 0
    
    var body: some View {
        VStack(spacing: 30) {
            Spacer()
            
            VStack(spacing: 20) {
                if isProcessing {
                    ProgressView()
                        .scaleEffect(1.5)
                        .progressViewStyle(CircularProgressViewStyle(tint: .blue))
                    
                    Text("正在处理支付...")
                        .font(.title2)
                        .fontWeight(.semibold)
                    
                    Text("请稍候，正在验证支付信息")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                } else {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 60))
                        .foregroundColor(.green)
                    
                    Text("支付成功！")
                        .font(.title2)
                        .fontWeight(.semibold)
                    
                    Text("您的预约已确认")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
            }
            
            Spacer()
            
            if !isProcessing {
                Button("完成") {
                    dismiss()
                    onSuccess()
                }
                .font(.headline)
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.blue)
                .cornerRadius(12)
                .padding(.horizontal)
            }
        }
        .padding()
        .onAppear {
            simulatePayment()
        }
    }
    
    private func simulatePayment() {
        // 模拟支付过程
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
            isProcessing = false
        }
    }
}

extension PaymentMethod: CaseIterable {
    static var allCases: [PaymentMethod] {
        return [.wechatPay, .alipay, .applePay, .stripe, .bankCard]
    }
}

#Preview {
    SmartBookingConfirmationView(
        serviceType: .iosConsultation,
        timeSlot: AvailableTimeSlot(
            startTime: Date().addingTimeInterval(86400),
            endTime: Date().addingTimeInterval(90000),
            expertID: UUID()
        ),
        onConfirm: {},
        onCancel: {}
    )
} 