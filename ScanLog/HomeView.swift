import SwiftUI
import PhotosUI

struct HomeView: View {
    @StateObject private var viewModel = FlashcardViewModel()
    @State private var selectedPhotoItem: PhotosPickerItem?
    @State private var editingCard: Flashcard?
    
    var body: some View {
        NavigationStack {
            Group {
                if viewModel.isLoading {
                    ProgressView()
                } else {
                    ScrollView {
                        VStack(alignment: .leading, spacing: 16) {
                            progressSection
                            creatorSection
                            filterSection
                            cardsSection
                        }
                        .padding(16)
                    }
                }
            }
            .navigationTitle("StudyScan")
            .task {
                viewModel.loadCards()
            }
            .sheet(item: $editingCard) { card in
                EditFlashcardView(card: card) { updatedCard in
                    viewModel.updateCard(updatedCard)
                }
            }
            .alert(
                "StudyScan",
                isPresented: Binding(
                    get: { viewModel.errorMessage != nil },
                    set: { if !$0 { viewModel.errorMessage = nil } }
                )
            ) {
                Button("OK", role: .cancel) {
                    viewModel.errorMessage = nil
                }
            } message: {
                Text(viewModel.errorMessage ?? "")
            }
            .onChange(of: selectedPhotoItem) { _, newItem in
                guard let newItem else { return }
                
                Task {
                    await loadImageFromPhotoItem(newItem)
                    selectedPhotoItem = nil
                }
            }
        }
    }
    
    private var progressSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("Study Progress")
                    .font(.headline)
                Spacer()
                Text("\(viewModel.masteredCount) / \(viewModel.filteredCards.count) Mastered")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            
            ProgressView(value: viewModel.masteryProgress)
                .tint(.green)
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(Color(.secondarySystemBackground))
        )
    }
    
    private var creatorSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Create Flashcard")
                .font(.headline)
            
            Picker("Subject", selection: $viewModel.draftSubject) {
                ForEach(FlashcardSubject.allCases) { subject in
                    Text(subject.rawValue).tag(subject)
                }
            }
            .pickerStyle(.segmented)
            
            TextField("Question (Front of card)", text: $viewModel.draftQuestion)
                .textFieldStyle(.roundedBorder)
            
            TextEditor(text: $viewModel.draftAnswer)
                .frame(minHeight: 120)
                .padding(8)
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color(.separator), lineWidth: 1)
                )
                .overlay(alignment: .topLeading) {
                    if viewModel.draftAnswer.isEmpty {
                        Text("Answer (Back): Type here or scan notes from your gallery...")
                            .foregroundStyle(.secondary)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 16)
                            .allowsHitTesting(false)
                    }
                }
            
            if viewModel.isScanning {
                ProgressView("Scanning notes...")
                    .frame(maxWidth: .infinity)
            }
            
            HStack(spacing: 12) {
                PhotosPicker(
                    selection: $selectedPhotoItem,
                    matching: .images,
                    photoLibrary: .shared()
                ) {
                    Label("Scan Notes", systemImage: "doc.text.viewfinder")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
                .disabled(viewModel.isScanning)
                
                Button {
                    viewModel.addCard()
                } label: {
                    Label("Save Card", systemImage: "plus.circle.fill")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .disabled(viewModel.isScanning)
            }
        }
    }
    
    private var filterSection: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                filterPill(title: "All", subject: nil)
                
                ForEach(FlashcardSubject.allCases) { subject in
                    filterPill(title: subject.rawValue, subject: subject)
                }
            }
        }
    }
    
    private func filterPill(title: String, subject: FlashcardSubject?) -> some View {
        let isSelected = viewModel.selectedFilter == subject
        return Button {
            viewModel.selectedFilter = subject
        } label: {
            Text(title)
                .font(.subheadline)
                .fontWeight(isSelected ? .semibold : .regular)
                .padding(.horizontal, 14)
                .padding(.vertical, 6)
                .background(
                    Capsule().fill(isSelected ? Color.accentColor : Color(.secondarySystemBackground))
                )
                .foregroundStyle(isSelected ? .white : .primary)
        }
    }
    
    private var cardsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Flashcards (\(viewModel.filteredCards.count))")
                .font(.headline)
            
            if viewModel.cards.isEmpty {
                Text("No flashcards yet. Scan a photo of your notes or type a card above to get started!")
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(18)
                    .background(
                        RoundedRectangle(cornerRadius: 14)
                            .fill(Color(.secondarySystemBackground))
                    )
            } else if viewModel.filteredCards.isEmpty {
                Text("No flashcards in this subject yet.")
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(18)
                    .background(
                        RoundedRectangle(cornerRadius: 14)
                            .fill(Color(.secondarySystemBackground))
                    )
            } else {
                ForEach(viewModel.filteredCards) { card in
                    FlashcardView(
                        card: card,
                        onToggleMastered: { viewModel.toggleMastered(card) },
                        onEdit: { editingCard = card },
                        onDelete: { viewModel.deleteCard(card) }
                    )
                }
            }
        }
    }
    
    private func loadImageFromPhotoItem(_ item: PhotosPickerItem) async {
        do {
            guard let data = try await item.loadTransferable(type: Data.self),
                  let image = UIImage(data: data) else {
                viewModel.errorMessage = "Could not load the selected image!"
                return
            }
            
            await viewModel.recognizeText(from: image)
        } catch {
            viewModel.errorMessage = "Could not read the selected image!"
        }
    }
}

#Preview {
    HomeView()
}
