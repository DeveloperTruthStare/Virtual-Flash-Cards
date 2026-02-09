//
//  AllCardsView.swift
//  Virtual Flash Cards
//
//  Created by Miles  on 1/16/26.
//


import SwiftUI
import PencilKit
import SwiftData

enum FlashCardType {
    case FrontBack
    case FrontBackBidirectional
    case ManyToOne
    case OneToMany
}

struct AllCardsView: View {
    @Binding var toolPicker: PKToolPicker
    
    @State var filteredCards: [FlashCard] = []
    
    @Query(sort: \Board.name) private var boards: [Board]
    
    
    var body: some View {
        VStack {
            FlashCardFilterBar(filteredCards: $filteredCards)
                .padding([.leading], 300)
                .padding([.trailing], 50)
            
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

#Preview {
    AllCardsView(toolPicker: .constant(PKToolPicker()))
        .sampleDataContainer()
}
