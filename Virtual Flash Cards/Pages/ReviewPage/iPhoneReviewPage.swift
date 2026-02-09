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
    
    @State private var cardPool: [FlashCard] = []
    @State private var reviewableCards: [FlashCard] = []
    
    var body: some View {
        VStack(alignment: .leading) {
            
            FlashCardFilterBar(filteredCards: $cardPool)
            
            ZStack {
                ScaledFlashCardView(flashCard: $selectedCard, isFlipped: .constant(showingAnswer), toolPicker: $toolPicker)
                    .padding()
            }
            
            // MARK: Card Stats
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
                .padding(.horizontal)
            
            // MARK: Bottom Buttons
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
        .onChange(of: cardPool) {
            getDueCards()
            nextCard()
        }
    }
    
    private func getDueCards() {
        var tmp: [FlashCard] = []
        
        for card in cardPool {
            if isReviewDue(card: card) {
                tmp.append(card)
            } else {
                print(timeUntilReviewDue(card: card))
            }
        }
        
        reviewableCards = tmp
    }
    
    private func isReviewDue(card: FlashCard) -> Bool {
        return timeUntilReviewDue(card: card) < 0
    }
    
    private func timeUntilReviewDue(card: FlashCard) -> Double {
        let hoursElapsed = Date.now.timeIntervalSince(card.dateLastReviewed ?? Date.now) / 3600.0
        let expectedInterval = Double(pow(2.0, Double(card.bucket)))-1
        let timeUntilReview = expectedInterval - hoursElapsed
        return timeUntilReview
    }
    
    private func correctTap() {
        selectedCard.bucket += 1
        reviewableCards.removeAll(where: { $0.id == selectedCard.id } )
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
        print(reviewableCards.count)
        if reviewableCards.count == 0 {
            getDueCards()
        }
        
        if reviewableCards.count == 0 {
            // No more cards due
        }
        
        selectedCard = reviewableCards.randomElement() ?? selectedCard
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
