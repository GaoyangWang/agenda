//
//  PersistenceService.swift
//  AgenDa
//
//  Created by Gaoyang Wang on 2025-08-05.
//

import Foundation

class PersistenceService {
    private let userDefaults = UserDefaults.standard
    private let messagesKey = "saved_chat_messages"
    
    func saveMessages(_ messages: [Message]) {
        do {
            let data = try JSONEncoder().encode(messages)
            userDefaults.set(data, forKey: messagesKey)
        } catch {
            print("Failed to save messages: \(error)")
        }
    }
    
    func loadMessages() -> [Message] {
        guard let data = userDefaults.data(forKey: messagesKey) else {
            return []
        }
        
        do {
            return try JSONDecoder().decode([Message].self, from: data)
        } catch {
            print("Failed to load messages: \(error)")
            return []
        }
    }
    
    func clearMessages() {
        userDefaults.removeObject(forKey: messagesKey)
    }
}