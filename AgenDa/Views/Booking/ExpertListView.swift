//
//  ExpertListView.swift
//  AgenDa
//
//  Created by Gaoyang Wang on 2025-08-05.
//

import SwiftUI

struct ExpertListView: View {
    @StateObject private var appointmentService = AppointmentService()
    @State private var selectedServiceType: ServiceType = .iosConsultation
    
    var filteredExperts: [Expert] {
        appointmentService.availableExperts.filter { expert in
            expert.specialties.contains(selectedServiceType)
        }
    }
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Service Type Picker
                serviceTypePicker
                
                // Expert List
                if appointmentService.isLoading {
                    Spacer()
                    ProgressView("加载专家列表...")
                    Spacer()
                } else if filteredExperts.isEmpty {
                    Spacer()
                    VStack(spacing: 16) {
                        Image(systemName: "person.2.slash")
                            .font(.system(size: 60))
                            .foregroundColor(.gray)
                        
                        Text("暂无专家")
                            .font(.headline)
                            .foregroundColor(.secondary)
                        
                        Text("该服务类型暂时没有可用专家")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    Spacer()
                } else {
                    List(filteredExperts) { expert in
                        NavigationLink(destination: ExpertDetailView(expert: expert)) {
                            ExpertRowView(expert: expert)
                        }
                    }
                    .listStyle(PlainListStyle())
                }
            }
            .navigationTitle("专家咨询")
            .navigationBarTitleDisplayMode(.large)
            .refreshable {
                await appointmentService.loadExperts()
            }
        }
        .task {
            await appointmentService.loadExperts()
        }
    }
    
    private var serviceTypePicker: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                ForEach(ServiceType.allCases, id: \.self) { serviceType in
                    Button(action: {
                        selectedServiceType = serviceType
                    }) {
                        Text(serviceType.rawValue)
                            .font(.subheadline)
                            .fontWeight(.medium)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 8)
                            .background(
                                RoundedRectangle(cornerRadius: 20)
                                    .fill(selectedServiceType == serviceType ? Color.blue : Color(.systemGray6))
                            )
                            .foregroundColor(selectedServiceType == serviceType ? .white : .primary)
                    }
                    .buttonStyle(PlainButtonStyle())
                }
            }
            .padding(.horizontal)
        }
        .padding(.vertical, 8)
        .background(Color(.systemBackground))
    }
}

struct ExpertRowView: View {
    let expert: Expert
    
    var body: some View {
        HStack(spacing: 16) {
            // Avatar
            AsyncImage(url: URL(string: expert.avatar ?? "")) { image in
                image
                    .resizable()
                    .aspectRatio(contentMode: .fill)
            } placeholder: {
                Image(systemName: "person.circle.fill")
                    .font(.system(size: 50))
                    .foregroundColor(.gray)
            }
            .frame(width: 60, height: 60)
            .clipShape(Circle())
            
            // Expert Info
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(expert.name)
                        .font(.headline)
                        .fontWeight(.semibold)
                    
                    Spacer()
                    
                    Text("¥\(expert.hourlyRate)/小时")
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundColor(.blue)
                }
                
                Text(expert.title)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                
                if let company = expert.company {
                    Text(company)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                HStack {
                    // Rating
                    HStack(spacing: 2) {
                        ForEach(0..<5) { index in
                            Image(systemName: index < Int(expert.rating) ? "star.fill" : "star")
                                .font(.caption)
                                .foregroundColor(.orange)
                        }
                        
                        Text(String(format: "%.1f", expert.rating))
                            .font(.caption)
                            .foregroundColor(.secondary)
                        
                        Text("(\(expert.reviewCount))")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    
                    Spacer()
                    
                    Text("\(expert.experience)年经验")
                        .font(.caption)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 2)
                        .background(Color.blue.opacity(0.1))
                        .foregroundColor(.blue)
                        .cornerRadius(4)
                }
                
                // Specialties
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 6) {
                        ForEach(expert.specialties.prefix(3), id: \.self) { specialty in
                            Text(specialty.rawValue)
                                .font(.caption)
                                .padding(.horizontal, 6)
                                .padding(.vertical, 2)
                                .background(Color(.systemGray6))
                                .cornerRadius(4)
                        }
                    }
                }
            }
            
            Spacer()
        }
        .padding(.vertical, 8)
    }
}

#Preview {
    ExpertListView()
}