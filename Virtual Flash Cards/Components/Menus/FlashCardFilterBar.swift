//
//  FlashCardFilterBar.swift
//  Virtual Flash Cards
//
//  Created by Miles  on 2/5/26.
//


import SwiftUI
import SwiftData
import PencilKit
internal import Combine

struct FlashCardFilterBar: View {
    @Query(sort: \Board.name) private var boards: [Board]
    @Query(sort: \Tag.tagName) private var tags: [Tag]
    @Query(sort: \FlashCard.dateCreated) private var flashCards: [FlashCard]

    @StateObject private var filterState: CardFilterState = CardFilterState()

    @Binding var filteredCards: [FlashCard]
    
    
    func calculateBoardSections() -> [PickerSection<Board>] {
        return [PickerSection<Board>(name: "Boards", options: boards)]
    }
    
    func calculateTagSections() -> [PickerSection<Tag>] {
        var allTags = tags
        // Tags in board
        var tagsInBoard = PickerSection<Tag>(name: "Tags in Board", options: [])
        switch filterState.selectedBoard {
        case .all:
            tagsInBoard.options = tags
            allTags = []
        case .orphaned:
            return []
        case .board(let board):
            for instance in board.requiredCards {
                for tag in instance.requiredCard.requiredTags {
                    allTags.removeAll { $0.id == tag.id }
                    if !tagsInBoard.options.contains(tag) {
                        tagsInBoard.options.append(tag)
                    }
                }
            }
        case .boards( _):
            print("Unhandled boards")
            return []
        }

        return [
            tagsInBoard,
            PickerSection<Tag>(name: "Other Tags", options: allTags)
        ]
    }
    
    var body: some View {
        HStack {
            // Show all Boards, allow multiple selections
            MultiPicker(sections: .constant(calculateBoardSections()), selectedOptions: $filterState.selectedBoards) { board in
                Text(board.name)
            }
            
            // Show all tags that appear in any card in any selected board
            MultiPicker(sections: .constant(calculateTagSections()), selectedOptions: $filterState.selectedTags) { tag in
                Text(tag.tagName)
            }
            
            // Sort by colors, don't filter
            MultiPicker(sections: $filterState.colorSections, selectedOptions: $filterState.selectedColors) { option in
                RoundedRectangle(cornerRadius: 8)
                    .fill(Color(option))
            }
        }
        .padding()
        .frame(maxWidth: .infinity)
        .background(.ultraThinMaterial)
        .onAppear {
            for card in flashCards {
                let allStrokes = card.frontDrawing.strokes + card.backDrawing.strokes
                let allColors: [UIColor] = allStrokes.compactMap(\.ink.color)
                for color in allColors {
                    if !filterState.availableColors.contains(color) {
                        filterState.availableColors.append(color)
                    }
                }
            }
        }
        .onChange(of: filterState.selectedBoards) {
            updateCards()
        }
        .onChange(of: filterState.selectedTags) {
            updateCards()
        }
    }
    
    private func updateCards() {
        var tmp = Set<FlashCard>()
        
        for board in filterState.selectedBoards {
            for instance in board.requiredCards {
                tmp.insert(instance.requiredCard)
            }
        }
        
        var cardsWithTag: [FlashCard] = []
        
        for card in tmp {
            if filterState.selectedTags.isEmpty || cardHasOneOfTags(card: card, tags: filterState.selectedTags) {
                cardsWithTag.append(card)
            }
        }
        
        filteredCards = cardsWithTag
    }
    
    // MARK: Helper function
    private func cardHasOneOfTags(card: FlashCard, tags: [Tag]) -> Bool {
        for tag in tags {
            if card.hasTag(TagFilter.tag(tag)) {
                return true
            }
        }
        
        return false
    }
    
    // Board Filters
    private func getCardsInBoard(_ board: Board) -> [FlashCard] {
        var result = Set<FlashCard>()
        for board in filterState.selectedBoards {
            for instance in board.requiredCards {
                result.insert(instance.requiredCard)
            }
        }
        // Result has all the cards in the selected boards, but only once
        for card in result {
            var hasTag = false
            for tag in filterState.selectedTags {
                if card.requiredTags.contains(tag) {
                    hasTag = true
                    break
                }
            }
            if !hasTag {
                result.remove(card)
            }
        }
        var list: [FlashCard] = []
        list.reserveCapacity(result.count)
        list.append(contentsOf: result)
        return list
    }
    
    private func getColorsInSelection(filteredCards: [FlashCard]) -> [UIColor] {
        var colorsInFilter = Set<UIColor>()
        for card in filteredCards {
            for stroke in card.frontDrawing.strokes + card.backDrawing.strokes {
                colorsInFilter.insert(stroke.ink.color)
            }
        }
        var list: [UIColor] = []
        list.reserveCapacity(colorsInFilter.count)
        list.append(contentsOf: colorsInFilter)
        return list
    }
}

#Preview {
    FlashCardFilterBar(filteredCards: .constant([]))
        .sampleDataContainer()
}
