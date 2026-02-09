//
//  AllCardsView.swift
//  Virtual Flash Cards
//
//  Created by Miles  on 1/16/26.
//


import SwiftUI
import PencilKit
import SwiftData



struct AllCardsView: View {
    @Environment(DataContainer.self) private var dataContainer
    @Query(sort: \FlashCard.id) private var cards: [FlashCard]
    @Query(sort: \Board.name) private var boards: [Board]
    
    @State private var showingAllCards: Bool = true
    
    @State private var selectedFilter: BoardFilter = .all
    @Binding var toolPicker: PKToolPicker
    
    var filteredCards: [FlashCard] {
        switch selectedFilter {
        case BoardFilter.all:
            return cards
        case BoardFilter.orphaned:
            return cards.filter { ($0.instances?.isEmpty ?? true) }
        case BoardFilter.board(let board):
            return board.requiredCards.map { card in card.requiredCard }
        }
    }
    
    var body: some View {
        VStack {
            Text("\(selectedFilter.title)")
                .font(Font.largeTitle.bold())
            
            Picker("Select Board", selection: $selectedFilter) {
                Text("All Cards").tag(BoardFilter.all)
                Text("Orphaned Cards").tag(BoardFilter.orphaned)
                ForEach(boards) { board in
                    Text(board.name).tag(BoardFilter.board(board))
                }
            }
            .pickerStyle(.menu)
            
            ScrollView {
                LazyVStack {
                    ForEach(filteredCards) { card in
                        DetailedCardView(card: card, toolPicker: $toolPicker)
                            .padding(10)
                    }
                }
            }
            .padding(.horizontal)
            .background(.thinMaterial)
            .clipShape(RoundedRectangle(cornerRadius: 20))
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(.ultraThinMaterial)
    }
}
