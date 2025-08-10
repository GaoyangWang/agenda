//
//  ExpertDetailView.swift
//  AgenDa
//
//  Created by Gaoyang Wang on 2025-08-05.
//

import SwiftUI

struct ExpertDetailView: View {
    let expert: Expert
    @StateObject private var appointmentService = AppointmentService()
    @State private var selectedDate = Date()
    @State private var selectedTimeSlot: AvailableTimeSlot?
    @State private var selectedServiceType: ServiceType = .iosConsultation
    @State private var showingBookingSheet = false
    
    private var availableServices: [ServiceType] {
        expert.specialties
    }
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                // Expert Header
                expertHeader
                
                // Services
                servicesSection
                
                // Calendar
                calendarSection
                
                // Available Time Slots
                if !appointmentService.availableTimeSlots.isEmpty {
                    timeSlotsSection
                }
                
                // Bio
                bioSection
            }
            .padding()
        }
        .navigationTitle(expert.name)
        .navigationBarTitleDisplayMode(.large)
        .sheet(isPresented: $showingBookingSheet) {
            if let timeSlot = selectedTimeSlot {
                BookingConfirmationView(
                    expert: expert,
                    serviceType: selectedServiceType,
                    timeSlot: timeSlot
                )
            }
        }
        .task {
            await loadTimeSlots()
        }
        .onChange(of: selectedDate) { _ in
            Task {
                await loadTimeSlots()
            }
        }
    }
    
    private var expertHeader: some View {
        VStack(spacing: 16) {
            HStack(spacing: 16) {
                // Avatar
                AsyncImage(url: URL(string: expert.avatar ?? "")) { image in
                    image
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                } placeholder: {
                    Image(systemName: "person.circle.fill")
                        .font(.system(size: 80))
                        .foregroundColor(.gray)
                }
                .frame(width: 80, height: 80)
                .clipShape(Circle())
                
                VStack(alignment: .leading, spacing: 8) {
                    Text(expert.name)
                        .font(.title2)
                        .fontWeight(.bold)
                    
                    Text(expert.title)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    
                    if let company = expert.company {
                        Text(company)
                            .font(.subheadline)
                            .foregroundColor(.blue)
                    }
                    
                    HStack(spacing: 16) {
                        // Rating
                        HStack(spacing: 4) {
                            ForEach(0..<5) { index in
                                Image(systemName: index < Int(expert.rating) ? "star.fill" : "star")
                                    .font(.caption)
                                    .foregroundColor(.orange)
                            }
                            Text(String(format: "%.1f", expert.rating))
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        
                        Text("\(expert.experience)年经验")
                            .font(.caption)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 2)
                            .background(Color.blue.opacity(0.1))
                            .foregroundColor(.blue)
                            .cornerRadius(4)
                    }
                }
                
                Spacer()
            }
            
            // Hourly Rate
            HStack {
                Text("咨询费用")
                    .font(.headline)
                
                Spacer()
                
                Text("¥\(expert.hourlyRate)/小时")
                    .font(.title3)
                    .fontWeight(.semibold)
                    .foregroundColor(.blue)
            }
            .padding()
            .background(Color.blue.opacity(0.1))
            .cornerRadius(12)
        }
    }
    
    private var servicesSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("咨询服务")
                .font(.headline)
            
            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: 12) {
                ForEach(availableServices, id: \.self) { service in
                    Button(action: {
                        selectedServiceType = service
                    }) {
                        VStack(alignment: .leading, spacing: 8) {
                            Text(service.rawValue)
                                .font(.subheadline)
                                .fontWeight(.medium)
                                .multilineTextAlignment(.leading)
                            
                            HStack {
                                Text("\(Int(service.duration / 60))分钟")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                                
                                Spacer()
                                
                                Text("¥\(service.basePrice)")
                                    .font(.caption)
                                    .fontWeight(.medium)
                                    .foregroundColor(.blue)
                            }
                        }
                        .padding()
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(selectedServiceType == service ? Color.blue : Color(.systemGray4), lineWidth: selectedServiceType == service ? 2 : 1)
                                .background(
                                    RoundedRectangle(cornerRadius: 12)
                                        .fill(selectedServiceType == service ? Color.blue.opacity(0.1) : Color(.systemGray6))
                                )
                        )
                    }
                    .buttonStyle(PlainButtonStyle())
                }
            }
        }
    }
    
    private var calendarSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("选择日期")
                .font(.headline)
            
            DatePicker(
                "预约日期",
                selection: $selectedDate,
                in: Date()...,
                displayedComponents: .date
            )
            .datePickerStyle(.graphical)
            .onChange(of: selectedDate) { _ in
                selectedTimeSlot = nil
            }
        }
    }
    
    private var timeSlotsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("可预约时间")
                .font(.headline)
            
            if appointmentService.isLoading {
                HStack {
                    ProgressView()
                        .scaleEffect(0.8)
                    Text("加载时间段...")
                        .foregroundColor(.secondary)
                }
                .padding()
            } else {
                LazyVGrid(columns: [
                    GridItem(.flexible()),
                    GridItem(.flexible()),
                    GridItem(.flexible())
                ], spacing: 12) {
                    ForEach(appointmentService.availableTimeSlots) { timeSlot in
                        Button(action: {
                            selectedTimeSlot = timeSlot
                            showingBookingSheet = true
                        }) {
                            Text(formatTimeSlot(timeSlot))
                                .font(.subheadline)
                                .fontWeight(.medium)
                                .padding(.vertical, 12)
                                .frame(maxWidth: .infinity)
                                .background(Color.blue.opacity(0.1))
                                .foregroundColor(.blue)
                                .cornerRadius(8)
                        }
                        .buttonStyle(PlainButtonStyle())
                    }
                }
            }
        }
    }
    
    private var bioSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("专家介绍")
                .font(.headline)
            
            Text(expert.bio)
                .font(.body)
                .lineSpacing(4)
            
            // Specialties
            Text("专业领域")
                .font(.subheadline)
                .fontWeight(.medium)
                .padding(.top)
            
            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible())
            ], alignment: .leading, spacing: 8) {
                ForEach(expert.specialties, id: \.self) { specialty in
                    Text(specialty.rawValue)
                        .font(.caption)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(Color(.systemGray6))
                        .cornerRadius(8)
                }
            }
        }
    }
    
    private func loadTimeSlots() async {
        await appointmentService.loadAvailableTimeSlots(for: expert.id, date: selectedDate)
    }
    
    private func formatTimeSlot(_ timeSlot: AvailableTimeSlot) -> String {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        formatter.locale = Locale(identifier: "zh_CN")
        
        let startTime = formatter.string(from: timeSlot.startTime)
        let endTime = formatter.string(from: timeSlot.endTime)
        
        return "\(startTime)-\(endTime)"
    }
}

#Preview {
    NavigationView {
        ExpertDetailView(expert: Expert(
            name: "张工程师",
            title: "高级iOS开发工程师",
            bio: "10年iOS开发经验，曾在阿里巴巴、腾讯等大厂工作，擅长SwiftUI、架构设计和性能优化。",
            specialties: [.iosConsultation, .codeReview, .architectureDesign],
            experience: 10,
            hourlyRate: 299
        ))
    }
}