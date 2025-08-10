import Foundation

class ConsultationService: ObservableObject {
    @Published var currentRecommendation: ServiceType?
    @Published var userNeeds: [String] = []
    @Published var conversationContext: [String: Any] = [:]
    
    // 服务需求关键词映射
    private let serviceKeywords: [ServiceType: [String]] = [
        .iosConsultation: ["iOS", "iPhone", "iPhone应用", "Swift", "SwiftUI", "iOS开发", "苹果开发", "移动应用", "app开发"],
        .careerAdvice: ["职业", "工作", "跳槽", "升职", "简历", "面试", "职业规划", "发展方向", "转行"],
        .codeReview: ["代码", "review", "重构", "优化", "bug", "错误", "代码质量", "性能", "代码审查"],
        .technicalInterview: ["面试", "技术面试", "算法", "数据结构", "编程题", "面试准备", "技术问题"],
        .architectureDesign: ["架构", "设计", "系统设计", "架构设计", "技术选型", "架构模式", "微服务", "分布式"],
        .productStrategy: ["产品", "策略", "产品设计", "用户需求", "市场分析", "商业模式", "产品规划"]
    ]
    
    // 中文关键词映射
    private let chineseKeywords: [ServiceType: [String]] = [
        .iosConsultation: ["iOS开发", "iPhone应用", "苹果开发", "移动应用开发", "Swift开发", "SwiftUI"],
        .careerAdvice: ["职业规划", "职业发展", "工作建议", "跳槽建议", "简历优化", "面试准备"],
        .codeReview: ["代码审查", "代码优化", "代码重构", "代码质量", "性能优化", "bug修复"],
        .technicalInterview: ["技术面试", "面试准备", "算法题", "编程题", "技术问题解答"],
        .architectureDesign: ["架构设计", "系统设计", "技术架构", "架构模式", "技术选型"],
        .productStrategy: ["产品策略", "产品设计", "产品规划", "用户需求分析", "市场分析"]
    ]
    
    func analyzeUserNeeds(from message: String) -> ServiceType? {
        let lowercasedMessage = message.lowercased()
        var scores: [ServiceType: Int] = [:]
        
        // 计算每个服务的匹配分数
        for (serviceType, keywords) in serviceKeywords {
            var score = 0
            for keyword in keywords {
                if lowercasedMessage.contains(keyword.lowercased()) {
                    score += 1
                }
            }
            scores[serviceType] = score
        }
        
        // 检查中文关键词
        for (serviceType, keywords) in chineseKeywords {
            var score = scores[serviceType] ?? 0
            for keyword in keywords {
                if message.contains(keyword) {
                    score += 2 // 中文关键词权重更高
                }
            }
            scores[serviceType] = score
        }
        
        // 返回分数最高的服务
        let bestMatch = scores.max { $0.value < $1.value }
        return bestMatch?.value ?? 0 > 0 ? bestMatch?.key : nil
    }
    
    func generateServiceRecommendation(for message: String) -> (ServiceType, String) {
        guard let recommendedService = analyzeUserNeeds(from: message) else {
            return (.iosConsultation, "我理解您需要帮助。让我为您推荐一个iOS开发咨询服务，这是我最擅长的领域。")
        }
        
        let recommendation = getServiceRecommendation(for: recommendedService)
        return (recommendedService, recommendation)
    }
    
    private func getServiceRecommendation(for service: ServiceType) -> String {
        switch service {
        case .iosConsultation:
            return "根据您的需求，我推荐您预约iOS开发咨询服务。我可以帮助您解决Swift/SwiftUI开发问题、应用架构设计、性能优化等技术难题。"
        case .careerAdvice:
            return "基于您的描述，我建议您预约职业规划咨询服务。我可以为您提供职业发展建议、简历优化、面试准备等专业指导。"
        case .codeReview:
            return "我理解您需要代码审查服务。我可以帮您分析代码质量、提供重构建议、优化性能，确保您的代码更加健壮和高效。"
        case .technicalInterview:
            return "我推荐您预约技术面试指导服务。我可以帮您准备算法题、系统设计题，提供面试技巧和常见问题解答。"
        case .architectureDesign:
            return "根据您的需求，我建议您预约架构设计咨询服务。我可以帮您设计系统架构、技术选型、解决复杂的技术架构问题。"
        case .productStrategy:
            return "我理解您需要产品策略咨询。我可以帮您分析用户需求、制定产品策略、优化产品设计，助力您的产品成功。"
        }
    }
    
    func getServiceDetails(for service: ServiceType) -> (duration: String, price: String, description: String) {
        let duration = formatDuration(service.duration)
        let price = "¥\(service.basePrice)"
        
        let description: String
        switch service {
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
    
    func updateConversationContext(key: String, value: Any) {
        conversationContext[key] = value
    }
    
    func clearContext() {
        conversationContext.removeAll()
        currentRecommendation = nil
        userNeeds.removeAll()
    }
} 