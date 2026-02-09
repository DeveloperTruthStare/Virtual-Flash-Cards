//
//  BoardView.swift
//  Virtual Flash Cards
//
//  Created by Miles  on 1/14/26.
//


import SwiftUI
import PencilKit
import SwiftData

struct BoardView: View {    
    @Binding var board: Board
    @State private var toolPicker = PKToolPicker()
    @State private var selectedCardID: UUID? = nil
    
    var body: some View {
        ZStack {
            VStack {
                Text(board.name)
                Spacer()
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(.ultraThinMaterial)
            ScrollView([.vertical, .horizontal]) {
                ZStack {
                    ForEach(board.cards.indices, id: \.self) { idx in
                        FlashCardView(
                            flashCard: $board.cards[idx],
                            toolPicker: $toolPicker,
                            isEditing: Binding(get: { selectedCardID == $board.cards[idx].id }, set: { _ in }),
                            requestSelection: {
                                selectedCardID = $board.cards[idx].id
                            }
                        )
                        .id(board.cards[idx].id)
                    }
                }
                .frame(width: 1500 * Double(board.cards.count)/2, height: 2000 * Double(board.cards.count) / 5)
            }
        }
    }
}
