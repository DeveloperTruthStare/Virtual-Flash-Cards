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
    
    @Query(sort: \Tag.tagName) private var allTags: [Tag]
    
    @State private var selectedCard: FlashCard = FlashCard.Preview
    
    @State private var cardPool: [FlashCard] = []
    @State private var reviewableCards: [FlashCard] = []
    @State private var addingTag = false
    
    // MARK: True State
    @State private var showingAnswer = false
    
    var body: some View {
        VStack(alignment: .leading) {
            FlashCardFilterBar(filteredCards: $cardPool)
            
            HStack(spacing: 0) {
                Text("Reviewing ")
                Text("\(reviewableCards.count)")
                    .foregroundStyle(.red)
                Text(" out of \(cardPool.count) cards")
            }
            .padding(.horizontal)
            
            ZStack {
                ScaledFlashCardView(flashCard: $selectedCard, isFlipped: .constant(showingAnswer), toolPicker: $toolPicker)
                    .padding(8)
            }
            if cardPool.count > 0 {
                Text("Bucket: \(selectedCard.bucket)")
                    .padding(.horizontal, 8)
                    .padding([.leading], 20)
            }
            // MARK: Card Stats
            ScrollView {
                LazyVStack {
                    if cardPool.count == 0 {
                        Text("Select a Deck to Start!")
                            .fontWeight(.bold)
                            .padding()
                    } else {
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
                        Button("Add Tag", systemImage: "plus") {
                            addingTag = true
                        }
                        .buttonStyle(.glass)
                        .popover(isPresented: $addingTag) {
                            ScrollView {
                                VStack {
                                    Text("Select a tag!")
                                    Divider()
                                    ForEach(allTags) { tag in
                                        if !selectedCard.hasTag(TagFilter.tag(tag)) {
                                            Button {
                                                selectedCard.addTag(tag)
                                            } label: {
                                                HStack {
                                                    Text(tag.tagName)
                                                        .foregroundColor(tag.color)
                                                    Spacer()
                                                    Image(systemName: "plus")
                                                }
                                            }
                                            .buttonStyle(.glass)
                                        }
                                    }
                                }
                            }
                            .padding(8)
                        }
                    }
                }
            }
            .background(.ultraThinMaterial)
            .clipShape(RoundedRectangle(cornerRadius: 20))
            .padding(8)
            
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
                .disabled(cardPool.count == 0)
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
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    showingAnswer = false
                } label: {
                    Image(systemName: "arrow.uturn.backward")
                }
                .disabled(!showingAnswer)
            }
        }
    }
    
    private func getDueCards() {
        var tmp: [FlashCard] = []
        
        for card in cardPool {
            if isReviewDue(card: card) {
                tmp.append(card)
            } else {
                print(card.getReviewDate)
            }
        }
        
        reviewableCards = tmp
    }
    
    private func isReviewDue(card: FlashCard) -> Bool {
        return card.timeUntilReview() < 0
    }
        
    private func correctTap() {
        selectedCard.bucket += 1
        selectedCard.updateReviewDate()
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
