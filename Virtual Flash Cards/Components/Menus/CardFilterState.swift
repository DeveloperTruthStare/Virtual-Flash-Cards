//
//  CardFilterState.swift
//  Virtual Flash Cards
//
//  Created by Miles  on 2/5/26.
//


import SwiftUI
import SwiftData
import PencilKit
internal import Combine

final class CardFilterState: ObservableObject, Equatable {
    static func == (lhs: CardFilterState, rhs: CardFilterState) -> Bool {
        return lhs.selectedBoard == rhs.selectedBoard && lhs.selectedTags == rhs.selectedTags && lhs.selectedColors == rhs.selectedColors
    }
    
    @Published var selectedBoard: BoardFilter = .all
    @Published var selectedBoards: [Board] = []
    @Published var selectedTags: [Tag] = []
    
    @Published var availableColors: [UIColor] = []
    @Published var selectedColors: [UIColor] = []
    
    @Published var visibleCards: [FlashCard] = []
    
    @Published var colorSections: [PickerSection<UIColor>] = []
    
    // This should be recomputed whenever cardsInBoard(selectedBoard), selectedTag, or selectedColors is changed
    var sortedCards: [FlashCard] {
        let visibleCards: [FlashCard] = visibleCards.filter { card in selectedTags.filter { tag in card.requiredTags.contains(tag) }.count > 0 }
        guard !selectedColors.isEmpty else { return visibleCards }
        var contains: [FlashCard] = []
        var doesNotContain: [FlashCard] = []
        for card in visibleCards {
            let allStrokes = card.frontDrawing.strokes + card.backDrawing.strokes
            let hasSelected = allStrokes.contains { selectedColors.contains($0.ink.color) }
            if hasSelected {
                contains.append(card)
            } else {
                doesNotContain.append(card)
            }
        }
        
        return contains + doesNotContain
    }
}
