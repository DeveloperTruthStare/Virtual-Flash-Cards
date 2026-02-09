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
    @Binding var toolPicker: PKToolPicker
    
    @State var selectedFilter: BoardFilter = .all
    @State var filteredCards: [FlashCard] = []
    
    var body: some View {
        VStack {
            Text("\(selectedFilter.title)")
                .font(Font.largeTitle.bold())
            
            BoardPicker(selectedFilter: $selectedFilter) { cards in
                filteredCards = cards
            }
            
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
