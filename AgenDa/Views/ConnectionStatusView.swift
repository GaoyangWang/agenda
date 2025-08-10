//
//  ConnectionStatusView.swift
//  AgenDa
//
//  Created by Gaoyang Wang on 2025-08-05.
//

import SwiftUI

struct ConnectionStatusView: View {
    let isConnected: Bool
    let onRefresh: () -> Void
    
    var body: some View {
        Button(action: onRefresh) {
            HStack(spacing: 4) {
                Circle()
                    .fill(isConnected ? Color.green : Color.red)
                    .frame(width: 8, height: 8)
                
                Text(isConnected ? "AI Ready" : "Offline")
                    .font(.caption)
                    .foregroundColor(isConnected ? .green : .red)
            }
        }
        .buttonStyle(PlainButtonStyle())
    }
}

#Preview {
    VStack(spacing: 20) {
        ConnectionStatusView(isConnected: true) {}
        ConnectionStatusView(isConnected: false) {}
    }
    .padding()
}