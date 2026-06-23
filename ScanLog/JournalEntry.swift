//
// JournalEntry.swift : ScanLog
//
// Copyright © 2026 Auburn University.
// All Rights Reserved.


import Foundation

struct JournalEntry: Identifiable, Codable {
    let id: UUID
    let text: String
    let createdAt: Date
    
    init(id: UUID, text: String, createdAt: Date = Date()) {
        self.id = id
        self.text = text
        self.createdAt = createdAt
    }
}
