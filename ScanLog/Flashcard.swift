import Foundation

enum FlashcardSubject: String, CaseIterable, Identifiable, Codable {
    case computerScience = "CS"
    case psychology = "Psychology"
    case biology = "Biology"
    case history = "History"
    case general = "General"
    
    var id: String { rawValue }
}

struct Flashcard: Identifiable, Codable {
    let id: UUID
    var question: String
    var answer: String
    var subject: FlashcardSubject
    var isMastered: Bool
    let createdAt: Date
    
    init(
        id: UUID = UUID(),
        question: String,
        answer: String,
        subject: FlashcardSubject = .general,
        isMastered: Bool = false,
        createdAt: Date = Date()
    ) {
        self.id = id
        self.question = question
        self.answer = answer
        self.subject = subject
        self.isMastered = isMastered
        self.createdAt = createdAt
    }
}
