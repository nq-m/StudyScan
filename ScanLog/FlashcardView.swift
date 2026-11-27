import SwiftUI

struct FlashcardView: View {
    let card: Flashcard
    let onToggleMastered: () -> Void
    let onEdit: () -> Void
    let onDelete: () -> Void
    
    @State private var showingAnswer = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(card.subject.rawValue)
                    .font(.caption)
                    .fontWeight(.semibold)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(Capsule().fill(Color.accentColor.opacity(0.15)))
                    .foregroundStyle(Color.accentColor)
                
                Text(showingAnswer ? "ANSWER" : "QUESTION")
                    .font(.caption2)
                    .fontWeight(.bold)
                    .foregroundStyle(.secondary)
                
                Spacer()
                
                if card.isMastered {
                    Label("Mastered", systemImage: "checkmark.circle.fill")
                        .font(.caption)
                        .foregroundStyle(.green)
                }
            }
            
            Text(showingAnswer ? card.answer : card.question)
                .font(showingAnswer ? .body : .headline)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.vertical, 6)
            
            Text(showingAnswer ? "Tap card to show question" : "Tap card to reveal answer")
                .font(.caption2)
                .foregroundStyle(.secondary)
            
            Divider()
            
            HStack(spacing: 16) {
                Button(action: onToggleMastered) {
                    Label(
                        card.isMastered ? "Review Again" : "Mark Mastered",
                        systemImage: card.isMastered ? "arrow.uturn.backward" : "checkmark.circle"
                    )
                }
                .font(.subheadline)
                
                Spacer()
                
                Button(action: onEdit) {
                    Label("Edit", systemImage: "pencil")
                }
                .font(.subheadline)
                
                Button(role: .destructive, action: onDelete) {
                    Label("Delete", systemImage: "trash")
                }
                .font(.subheadline)
            }
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(Color(.secondarySystemBackground))
        )
        .contentShape(Rectangle())
        .onTapGesture {
            withAnimation(.easeInOut(duration: 0.2)) {
                showingAnswer.toggle()
            }
        }
    }
}
