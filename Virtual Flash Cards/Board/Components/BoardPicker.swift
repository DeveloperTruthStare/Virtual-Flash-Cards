//
//  BoardPicker.swift
//  Virtual Flash Cards
//
//  Created by Miles  on 1/21/26.
//


import SwiftUI
import PencilKit
import SwiftData

struct BoardPicker: View {
    @Query(sort: \FlashCard.dateCreated) private var cards: [FlashCard]
    @Query(sort: \Board.name) private var boards: [Board]

    @Binding var selectedFilter: BoardFilter
    var onSelectionChanged: ([FlashCard]) -> Void
    
    var filteredCards: [FlashCard] {
        switch selectedFilter {
        case BoardFilter.all:
            return cards
        case BoardFilter.orphaned:
            return cards.filter { ($0.instances?.isEmpty ?? true) }
        case BoardFilter.board(let board):
            return board.requiredCards.map { card in card.requiredCard }
        case BoardFilter.boards( _): return []
        }
    }
    
    var body: some View {
        Picker("Select Board", selection: $selectedFilter) {
            Text("All Cards").tag(BoardFilter.all)
            Text("Orphaned Cards").tag(BoardFilter.orphaned)
            ForEach(boards) { board in
                Text(board.name).tag(BoardFilter.board(board))
            }
        }
        .pickerStyle(.menu)
        .onChange(of: selectedFilter) { oldFilter, newFilter in
            onSelectionChanged(filteredCards)
        }
    }
}

