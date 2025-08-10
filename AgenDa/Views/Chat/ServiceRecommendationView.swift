import SwiftUI

struct ServiceRecommendationView: View {
    let serviceType: ServiceType
    let recommendation: String
    let onAccept: () -> Void
    let onDecline: () -> Void
    
    @StateObject private var calendarService = CalendarService()
    @State private var availableSlots: [AvailableTimeSlot] = []
    @State private var isLoadingSlots = false
    @State private var selectedSlot: AvailableTimeSlot?
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            // 推荐内容
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Image(systemName: "lightbulb.fill")
                        .foregroundColor(.yellow)
                    Text("AI推荐")
                        .font(.headline)
                        .fontWeight(.semibold)
                }
                
                Text(recommendation)
                    .font(.subheadline)
                    .foregroundColor(.primary)
            }
            .padding()
            .background(Color.yellow.opacity(0.1))
            .cornerRadius(12)
            
            // 服务详情
            let details = getServiceDetails()
            VStack(alignment: .leading, spacing: 8) {
                Text("服务详情")
                    .font(.headline)
                    .fontWeight(.semibold)
                
                HStack {
                    Label(details.duration, systemImage: "clock")
                    Spacer()
                    Label(details.price, systemImage: "creditcard")
                }
                .font(.subheadline)
                .foregroundColor(.secondary)
                
                Text(details.description)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            .padding()
            .background(Color.blue.opacity(0.05))
            .cornerRadius(12)
            
            // 可用时间段
            if isLoadingSlots {
                HStack {
                    ProgressView()
                        .scaleEffect(0.8)
                    Text("正在查询可用时间...")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                .padding()
            } else if !availableSlots.isEmpty {
                VStack(alignment: .leading, spacing: 8) {
                    Text("可用时间段")
                        .font(.headline)
                        .fontWeight(.semibold)
                    
                    LazyVStack(spacing: 8) {
                        ForEach(availableSlots.prefix(3)) { slot in
                            TimeSlotRow(
                                slot: slot,
                                isSelected: selectedSlot?.id == slot.id,
                                onSelect: { selectedSlot = slot }
                            )
                        }
                    }
                }
                .padding()
                .background(Color.green.opacity(0.05))
                .cornerRadius(12)
            }
            
            // 操作按钮
            HStack(spacing: 12) {
                Button("暂不需要") {
                    onDecline()
                }
                .font(.subheadline)
                .foregroundColor(.secondary)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(Color.gray.opacity(0.1))
                .cornerRadius(8)
                
                Button("立即预约") {
                    onAccept()
                }
                .font(.subheadline)
                .fontWeight(.semibold)
                .foregroundColor(.white)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(selectedSlot != nil ? Color.blue : Color.gray)
                .cornerRadius(8)
                .disabled(selectedSlot == nil)
            }
        }
        .onAppear {
            loadAvailableSlots()
        }
    }
    
    private func getServiceDetails() -> (duration: String, price: String, description: String) {
        let duration = formatDuration(serviceType.duration)
        let price = "¥\(serviceType.basePrice)"
        
        let description: String
        switch serviceType {
        case .iosConsultation:
            description = "专业的iOS开发咨询服务，涵盖Swift/SwiftUI开发、应用架构、性能优化等技术问题"
        case .careerAdvice:
            description = "职业发展规划、简历优化、面试准备、职业转型等专业指导"
        case .codeReview:
            description = "代码质量审查、重构建议、性能优化、最佳实践指导"
        case .technicalInterview:
            description = "技术面试准备、算法题解析、系统设计指导、面试技巧分享"
        case .architectureDesign:
            description = "系统架构设计、技术选型、架构模式应用、复杂技术问题解决方案"
        case .productStrategy:
            description = "产品策略制定、用户需求分析、产品设计优化、市场策略建议"
        }
        
        return (duration, price, description)
    }
    
    private func formatDuration(_ duration: TimeInterval) -> String {
        let hours = Int(duration) / 3600
        let minutes = Int(duration) % 3600 / 60
        
        if hours > 0 {
            return "\(hours)小时\(minutes > 0 ? " \(minutes)分钟" : "")"
        } else {
            return "\(minutes)分钟"
        }
    }
    
    private func loadAvailableSlots() {
        isLoadingSlots = true
        
        Task {
            let slots = await calendarService.getAvailableTimeSlots(for: serviceType)
            await MainActor.run {
                self.availableSlots = slots
                self.isLoadingSlots = false
            }
        }
    }
}

struct TimeSlotRow: View {
    let slot: AvailableTimeSlot
    let isSelected: Bool
    let onSelect: () -> Void
    
    var body: some View {
        Button(action: onSelect) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(formatDate(slot.startTime))
                        .font(.subheadline)
                        .fontWeight(.medium)
                    
                    Text(formatTime(slot.startTime, slot.endTime))
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                if isSelected {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(.blue)
                } else {
                    Image(systemName: "circle")
                        .foregroundColor(.gray)
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(isSelected ? Color.blue.opacity(0.1) : Color.clear)
            .cornerRadius(8)
        }
        .buttonStyle(PlainButtonStyle())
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

#Preview {
    ServiceRecommendationView(
        serviceType: .iosConsultation,
        recommendation: "根据您的需求，我推荐您预约iOS开发咨询服务。我可以帮助您解决Swift/SwiftUI开发问题、应用架构设计、性能优化等技术难题。",
        onAccept: {},
        onDecline: {}
    )
    .padding()
} 