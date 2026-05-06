//
//  ReviewDeck.swift
//  Virtual Flash Cards
//
//  Created by Miles  on 3/6/26.
//


import SwiftUI
import SwiftData
import PencilKit
internal import Combine

class ReviewDeck : ObservableObject, Observable {
    @Published var deckLoaded = false
    @Published var deckFinished = false
    
    
    private var cards: [FlashCard] = []
    private var currentCard: Int = -1
    
    private var poolOfCards: Set<FlashCard> = []
    private var cardsToReview: Set<FlashCard> = []
    @Published var cardsNeedingReview: [FlashCard] = []

    @Published var selectedBoards: [Board] = []
    @Published var selectedTags: [Tag] = []
    
    @Published var showingAnswer = false
    
    @Published var selectedCard: FlashCard = FlashCard(
        front: PKDrawing().dataRepresentation(),
        back: PKDrawing().dataRepresentation()
    )
    
    var calculatedTags: [PickerSection<Tag>] {
        var availableTags: [Tag] = []
        for board in selectedBoards {
            for card in board.requiredCards {
                for tag in card.requiredCard.requiredTags {
                    if !availableTags.contains(tag) {
                        availableTags.append(tag)
                    }
                }
            }
        }
        
        return [PickerSection<Tag>(name: "Available Tags", options: availableTags)]
    }

    func updatePool() {
        poolOfCards.removeAll()
        cardsToReview.removeAll()
        for board in selectedBoards {
            for card in board.requiredCards {
                if card.requiredCard.requiredTags.contains(where: { tag in
                    selectedTags.contains(tag)
                }) {
                    poolOfCards.insert(card.requiredCard)
                }
            }
        }
        
        // Now we have all the cards we want to review, check which ones are due
        for card in poolOfCards {
            if card.dateLastReviewed == nil {
                cardsToReview.insert(card)
            } else if let last = card.dateLastReviewed {
                let hoursElapsed = Date.now.timeIntervalSince(last) / 3600.0
                if Double(pow(2.0, Double(card.bucket)))-1 < hoursElapsed {
                    cardsToReview.insert(card)
                }
            }
        }
        
        cardsNeedingReview = cardsToReview.shuffled()
        deckLoaded = cardsNeedingReview.count > 0
        deckFinished = false
        nextCard()
    }
    
    func correct() {
        selectedCard.bucket += 1
        selectedCard.dateLastReviewed = Date.now
        
        cardsNeedingReview.removeFirst()
        
        nextCard()
    }
    
    func wrong() {
        selectedCard.bucket = 0
        selectedCard.dateLastReviewed = Date.now

        cardsNeedingReview.removeFirst()
        cardsNeedingReview.append(selectedCard)
        
        nextCard()
    }
    
    func nextCard() {
        showingAnswer = false
        
        if let first = cardsNeedingReview.first {
            selectedCard = first
        } else {
            deckFinished = true
            selectedCard = FlashCard.Preview
        }
    }
}