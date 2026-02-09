//
//  iPhoneReviewPage.swift
//  Virtual Flash Cards
//
//  Created by Miles  on 2/5/26.
//


import SwiftUI
import SwiftData
import PencilKit

struct iPhoneReviewPage: View {
    @Binding var toolPicker: PKToolPicker
    
    @Query(sort: \FlashCard.dateCreated) private var flashCards: [FlashCard]
    @State private var selectedCard: FlashCard = FlashCard.Preview
    @State private var showingAnswer = false
    
    var body: some View {
        VStack(alignment: .leading) {
            ScaledFlashCardView(flashCard: $selectedCard, isFlipped: .constant(showingAnswer), toolPicker: $toolPicker)
                .padding()
            // card stats
            ScrollView {
                LazyVStack {
                    Text("Boards")
                        .font(.headline)
                        .padding(10)
                    Divider()                    
                        .padding([.leading, .bottom, .trailing])
                    if selectedCard.requiredInstances.isEmpty {
                        Text("No Instances")
                    }
                    ForEach(selectedCard.requiredInstances) { card in
                        Text(card.requiredBoard.name)
                    }
                    Text("Tags")
                        .font(.headline)
                        .padding(10)
                    Divider()
                        .padding([.leading, .bottom, .trailing])
                    if selectedCard.requiredTags.isEmpty {
                        Text("No Tags")
                    }
                    ForEach(selectedCard.requiredTags) { tag in
                        Text(tag.tagName)
                            .foregroundColor(tag.color)
                    }
                }
            }
            .background(.ultraThinMaterial)
            .clipShape(RoundedRectangle(cornerRadius: 20))
            .padding()
            
            Text("Last Reviewed: \(relativeTimeString(since: selectedCard.dateLastReviewed ?? Date.now))")
            
            if !showingAnswer {
                Button {
                    showingAnswer = true
                } label: {
                    Text("Reveal")
                        .padding()
                }
                .frame(maxWidth: .infinity)
                .buttonStyle(.glass)
            } else {
                HStack {
                    Button {
                        incorrectTap()
                    } label: {
                        Image(systemName: "xmark")
                            .padding()
                    }
                    .buttonStyle(.glass)
                    .padding()
                    Spacer()
                    Button {
                        correctTap()
                    } label: {
                        Image(systemName: "checkmark")
                            .padding()
                    }
                    .buttonStyle(.glass)
                    .padding()
                }
            }
        }
        .navigationTitle("Review")
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(.thinMaterial)
    }
    
    private func correctTap() {
        selectedCard.bucket += 1
        nextCard()
    }
    
    private func incorrectTap() {
        selectedCard.bucket = 0
        nextCard()
    }
    
    private func nextCard() {
        showingAnswer = false
        selectedCard.dateLastReviewed = Date.now
        // Get Next Card
        selectedCard = flashCards.randomElement() ?? selectedCard
    }
    
    private func relativeTimeString(since date: Date) -> String {
        // If the date is in the future or essentially now, show "Just now"
        let now = Date()
        guard date < now else { return "Just now" }
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .full
        return formatter.localizedString(for: date, relativeTo: now)
    }
}

#Preview {
    iPhoneReviewPage(toolPicker: .constant(PKToolPicker()))
        .sampleDataContainer()
}
