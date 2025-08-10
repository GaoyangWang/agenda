import Foundation

class CalendarService: ObservableObject {
    @Published var availableTimeSlots: [AvailableTimeSlot] = []
    @Published var isCalendarConnected: Bool = false
    
    // 模拟日历数据 - 在实际应用中会连接到真实的日历API
    private var mockCalendarData: [Date: [TimeSlot]] = [:]
    
    struct TimeSlot {
        let startTime: Date
        let endTime: Date
        let isAvailable: Bool
        let serviceType: ServiceType?
    }
    
    init() {
        setupMockCalendarData()
    }
    
    private func setupMockCalendarData() {
        let calendar = Calendar.current
        let now = Date()
        
        // 生成未来7天的可用时间段
        for dayOffset in 0...6 {
            guard let date = calendar.date(byAdding: .day, value: dayOffset, to: now) else { continue }
            
            var daySlots: [TimeSlot] = []
            
            // 工作日 (周一到周五) 9:00-18:00
            let weekday = calendar.component(.weekday, from: date)
            if weekday >= 2 && weekday <= 6 { // 周一到周五
                for hour in 9...17 {
                    guard let slotStart = calendar.date(bySettingHour: hour, minute: 0, second: 0, of: date),
                          let slotEnd = calendar.date(bySettingHour: hour + 1, minute: 0, second: 0, of: date) else { continue }
                    
                    // 随机设置一些时间段为不可用
                    let isAvailable = Bool.random() || hour % 2 == 0
                    
                    let slot = TimeSlot(
                        startTime: slotStart,
                        endTime: slotEnd,
                        isAvailable: isAvailable,
                        serviceType: nil
                    )
                    daySlots.append(slot)
                }
            }
            
            mockCalendarData[date] = daySlots
        }
        
        isCalendarConnected = true
    }
    
    func getAvailableTimeSlots(for serviceType: ServiceType, from startDate: Date = Date()) async -> [AvailableTimeSlot] {
        let calendar = Calendar.current
        var availableSlots: [AvailableTimeSlot] = []
        
        // 获取未来7天的可用时间段
        for dayOffset in 0...6 {
            guard let date = calendar.date(byAdding: .day, value: dayOffset, to: startDate) else { continue }
            
            if let daySlots = mockCalendarData[date] {
                for slot in daySlots where slot.isAvailable {
                    // 检查时间段是否足够长
                    let duration = slot.endTime.timeIntervalSince(slot.startTime)
                    if duration >= serviceType.duration {
                        let availableSlot = AvailableTimeSlot(
                            startTime: slot.startTime,
                            endTime: slot.startTime.addingTimeInterval(serviceType.duration),
                            expertID: getDefaultExpertID()
                        )
                        availableSlots.append(availableSlot)
                    }
                }
            }
        }
        
        return availableSlots.sorted { $0.startTime < $1.startTime }
    }
    
    func checkAvailability(for date: Date, serviceType: ServiceType) -> Bool {
        let calendar = Calendar.current
        let daySlots = mockCalendarData[date] ?? []
        
        for slot in daySlots {
            if slot.isAvailable {
                let duration = slot.endTime.timeIntervalSince(slot.startTime)
                if duration >= serviceType.duration {
                    return true
                }
            }
        }
        
        return false
    }
    
    func bookTimeSlot(_ slot: AvailableTimeSlot, for serviceType: ServiceType) async -> Bool {
        // 在实际应用中，这里会调用日历API来预订时间段
        // 现在只是模拟预订过程
        
        // 检查时间段是否仍然可用
        let calendar = Calendar.current
        let daySlots = mockCalendarData[slot.startTime] ?? []
        
        for (index, existingSlot) in daySlots.enumerated() {
            if existingSlot.startTime == slot.startTime && existingSlot.isAvailable {
                // 标记为已预订
                var updatedSlots = daySlots
                updatedSlots[index] = TimeSlot(
                    startTime: existingSlot.startTime,
                    endTime: existingSlot.endTime,
                    isAvailable: false,
                    serviceType: serviceType
                )
                mockCalendarData[slot.startTime] = updatedSlots
                
                // 更新可用时间段列表
                await updateAvailableTimeSlots()
                
                return true
            }
        }
        
        return false
    }
    
    private func updateAvailableTimeSlots() async {
        // 更新可用时间段列表
        let allSlots = await getAvailableTimeSlots(for: .iosConsultation)
        await MainActor.run {
            self.availableTimeSlots = allSlots
        }
    }
    
    private func getDefaultExpertID() -> UUID {
        // 在实际应用中，这里会返回真实的专家ID
        // 现在返回一个固定的UUID
        return UUID(uuidString: "12345678-1234-1234-1234-123456789012") ?? UUID()
    }
    
    func formatTimeSlot(_ slot: AvailableTimeSlot) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MM月dd日 HH:mm"
        let startTime = formatter.string(from: slot.startTime)
        
        let durationFormatter = DateFormatter()
        durationFormatter.dateFormat = "HH:mm"
        let endTime = durationFormatter.string(from: slot.endTime)
        
        return "\(startTime) - \(endTime)"
    }
    
    func getNextAvailableSlot(for serviceType: ServiceType) async -> AvailableTimeSlot? {
        let slots = await getAvailableTimeSlots(for: serviceType)
        return slots.first
    }
} 