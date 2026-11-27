import Foundation
import SwiftUI
import UIKit
import Combine

@MainActor
final class FlashcardViewModel: ObservableObject {
    @Published var cards: [Flashcard] = []
    @Published var draftQuestion: String = ""
    @Published var draftAnswer: String = ""
    @Published var draftSubject: FlashcardSubject = .general
    @Published var selectedFilter: FlashcardSubject? = nil
    
    @Published var isLoading: Bool = false
    @Published var isScanning: Bool = false
    @Published var errorMessage: String?
    
    private let storage = FlashcardStorage()
    private let textRecognitionService = TextRecognitionService()
    
    var filteredCards: [Flashcard] {
        guard let selectedFilter else { return cards }
        return cards.filter { $0.subject == selectedFilter }
    }
    
    var masteredCount: Int {
        filteredCards.filter(\.isMastered).count
    }
    
    var masteryProgress: Double {
        guard !filteredCards.isEmpty else { return 0 }
        return Double(masteredCount) / Double(filteredCards.count)
    }
    
    func loadCards() {
        isLoading = true
        cards = storage.loadCards()
        isLoading = false
    }
    
    func addCard() {
        let cleanedQuestion = draftQuestion.trimmingCharacters(in: .whitespacesAndNewlines)
        let cleanedAnswer = draftAnswer.trimmingCharacters(in: .whitespacesAndNewlines)
        
        guard !cleanedQuestion.isEmpty else {
            errorMessage = "Enter a question for the front of the flashcard."
            return
        }
        
        guard !cleanedAnswer.isEmpty else {
            errorMessage = "Type or scan notes for the answer before saving."
            return
        }
        
        let newCard = Flashcard(
            question: cleanedQuestion,
            answer: cleanedAnswer,
            subject: draftSubject
        )
        
        cards.insert(newCard, at: 0)
        draftQuestion = ""
        draftAnswer = ""
        errorMessage = nil
        storage.saveCards(cards)
    }
    
    func updateCard(_ updatedCard: Flashcard) {
        guard let index = cards.firstIndex(where: { $0.id == updatedCard.id }) else { return }
        cards[index] = updatedCard
        storage.saveCards(cards)
    }
    
    func toggleMastered(_ card: Flashcard) {
        guard let index = cards.firstIndex(where: { $0.id == card.id }) else { return }
        cards[index].isMastered.toggle()
        storage.saveCards(cards)
    }
    
    func deleteCard(_ card: Flashcard) {
        cards.removeAll { $0.id == card.id }
        storage.saveCards(cards)
    }
    
    func recognizeText(from image: UIImage) async {
        isScanning = true
        errorMessage = nil
        
        do {
            let text = try await textRecognitionService.recognizeText(from: image)
            let cleanedText = text.trimmingCharacters(in: .whitespacesAndNewlines)
            
            if cleanedText.isEmpty {
                errorMessage = "No text was found in this image!"
            } else {
                draftAnswer = cleanedText
            }
        } catch {
            errorMessage = "Text scan failed: \(error.localizedDescription)"
        }
        
        isScanning = false
    }
}
