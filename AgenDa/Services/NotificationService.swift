import Foundation
import UserNotifications

class NotificationService: ObservableObject {
    @Published var isNotificationEnabled: Bool = false
    
    init() {
        checkNotificationPermission()
    }
    
    func checkNotificationPermission() {
        UNUserNotificationCenter.current().getNotificationSettings { settings in
            DispatchQueue.main.async {
                self.isNotificationEnabled = settings.authorizationStatus == .authorized
            }
        }
    }
    
    func requestNotificationPermission() async -> Bool {
        do {
            let granted = try await UNUserNotificationCenter.current().requestAuthorization(
                options: [.alert, .badge, .sound]
            )
            
            await MainActor.run {
                self.isNotificationEnabled = granted
            }
            
            return granted
        } catch {
            print("通知权限请求失败: \(error)")
            return false
        }
    }
    
    func scheduleAppointmentReminder(
        for appointment: Appointment,
        serviceType: ServiceType,
        timeSlot: AvailableTimeSlot
    ) {
        let content = UNMutableNotificationContent()
        content.title = "预约提醒"
        content.body = "您预约的\(serviceType.rawValue)服务将在\(formatTimeForNotification(timeSlot.startTime))开始"
        content.sound = .default
        
        // 预约前30分钟提醒
        let reminderDate = timeSlot.startTime.addingTimeInterval(-1800) // 30分钟前
        let trigger = UNCalendarNotificationTrigger(
            dateMatching: Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: reminderDate),
            repeats: false
        )
        
        let request = UNNotificationRequest(
            identifier: "appointment-reminder-\(appointment.id.uuidString)",
            content: content,
            trigger: trigger
        )
        
        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("设置预约提醒失败: \(error)")
            } else {
                print("预约提醒已设置")
            }
        }
    }
    
    func scheduleAppointmentConfirmation(
        for appointment: Appointment,
        serviceType: ServiceType,
        timeSlot: AvailableTimeSlot
    ) {
        let content = UNMutableNotificationContent()
        content.title = "预约确认"
        content.body = "您的\(serviceType.rawValue)预约已确认，时间：\(formatTimeForNotification(timeSlot.startTime))"
        content.sound = .default
        
        // 立即发送确认通知
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 1, repeats: false)
        
        let request = UNNotificationRequest(
            identifier: "appointment-confirmation-\(appointment.id.uuidString)",
            content: content,
            trigger: trigger
        )
        
        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("设置预约确认通知失败: \(error)")
            } else {
                print("预约确认通知已发送")
            }
        }
    }
    
    func cancelAppointmentNotifications(for appointmentID: UUID) {
        let identifiers = [
            "appointment-reminder-\(appointmentID.uuidString)",
            "appointment-confirmation-\(appointmentID.uuidString)"
        ]
        
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: identifiers)
        print("已取消预约相关通知")
    }
    
    private func formatTimeForNotification(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MM月dd日 HH:mm"
        return formatter.string(from: date)
    }
    
    // 发送短信提醒（模拟）
    func sendSMSReminder(
        to phoneNumber: String,
        serviceType: ServiceType,
        appointmentTime: Date
    ) async -> Bool {
        // 在实际应用中，这里会调用短信服务API
        // 现在只是模拟发送过程
        
        // 模拟网络延迟
        try? await Task.sleep(nanoseconds: 1_000_000_000) // 1秒
        
        print("短信提醒已发送到: \(phoneNumber)")
        print("内容: 您的\(serviceType.rawValue)预约将在\(formatTimeForNotification(appointmentTime))开始")
        
        return true
    }
    
    // 发送邮件提醒（模拟）
    func sendEmailReminder(
        to email: String,
        serviceType: ServiceType,
        appointmentTime: Date,
        expertName: String
    ) async -> Bool {
        // 在实际应用中，这里会调用邮件服务API
        // 现在只是模拟发送过程
        
        // 模拟网络延迟
        try? await Task.sleep(nanoseconds: 2_000_000_000) // 2秒
        
        print("邮件提醒已发送到: \(email)")
        print("内容: 您的\(serviceType.rawValue)预约将在\(formatTimeForNotification(appointmentTime))开始，专家：\(expertName)")
        
        return true
    }
    
    // 获取所有待处理的通知
    func getPendingNotifications() async -> [UNNotificationRequest] {
        return await UNUserNotificationCenter.current().pendingNotificationRequests()
    }
    
    // 清除所有通知
    func clearAllNotifications() {
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
        UNUserNotificationCenter.current().removeAllDeliveredNotifications()
        print("已清除所有通知")
    }
} 