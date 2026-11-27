import Foundation

final class FlashcardStorage {
    private let cardsKey = "study_flashcards"
    
    func saveCards(_ cards: [Flashcard]) {
        do {
            let data = try JSONEncoder().encode(cards)
            UserDefaults.standard.set(data, forKey: cardsKey)
        } catch {
            print("Failed to save flashcards: \(error)")
        }
    }
    
    func loadCards() -> [Flashcard] {
        guard let data = UserDefaults.standard.data(forKey: cardsKey) else {
            return []
        }
        
        do {
            let cards = try JSONDecoder().decode([Flashcard].self, from: data)
            return cards.sorted { $0.createdAt > $1.createdAt }
        } catch {
            print("Failed to load flashcards: \(error)")
            return []
        }
    }
}
