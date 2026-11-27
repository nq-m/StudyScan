import SwiftUI

struct EditFlashcardView: View {
    @Environment(\.dismiss) private var dismiss
    
    let card: Flashcard
    let onSave: (Flashcard) -> Void
    
    @State private var question: String
    @State private var answer: String
    @State private var subject: FlashcardSubject
    @State private var isMastered: Bool
    @State private var validationError: String?
    
    init(card: Flashcard, onSave: @escaping (Flashcard) -> Void) {
        self.card = card
        self.onSave = onSave
        _question = State(initialValue: card.question)
        _answer = State(initialValue: card.answer)
        _subject = State(initialValue: card.subject)
        _isMastered = State(initialValue: card.isMastered)
    }
    
    var body: some View {
        NavigationStack {
            Form {
                Section("Subject") {
                    Picker("Subject", selection: $subject) {
                        ForEach(FlashcardSubject.allCases) { item in
                            Text(item.rawValue).tag(item)
                        }
                    }
                    Toggle("Mastered", isOn: $isMastered)
                }
                
                Section("Question (Front)") {
                    TextField("Enter question", text: $question, axis: .vertical)
                }
                
                Section("Answer (Back)") {
                    TextEditor(text: $answer)
                        .frame(minHeight: 140)
                }
            }
            .navigationTitle("Edit Flashcard")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        saveChanges()
                    }
                }
            }
            .alert("Invalid Input", isPresented: Binding(
                get: { validationError != nil },
                set: { if !$0 { validationError = nil } }
            )) {
                Button("OK", role: .cancel) { validationError = nil }
            } message: {
                Text(validationError ?? "")
            }
        }
    }
    
    private func saveChanges() {
        let cleanedQ = question.trimmingCharacters(in: .whitespacesAndNewlines)
        let cleanedA = answer.trimmingCharacters(in: .whitespacesAndNewlines)
        
        guard !cleanedQ.isEmpty, !cleanedA.isEmpty else {
            validationError = "Both the question and answer are required."
            return
        }
        
        var updated = card
        updated.question = cleanedQ
        updated.answer = cleanedA
        updated.subject = subject
        updated.isMastered = isMastered
        
        onSave(updated)
        dismiss()
    }
}
