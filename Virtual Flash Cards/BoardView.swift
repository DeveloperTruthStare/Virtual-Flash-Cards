//
//  BoardView.swift
//  Virtual Flash Cards
//
//  Created by Miles  on 1/14/26.
//


import SwiftUI
import PencilKit

struct BoardView: View {
    var board: Board
    @State private var toolPicker = PKToolPicker()
    @State private var selectedCardID: UUID? = nil
    
    var body: some View {
        ZStack {
            ForEach(board.cards) { instance in
                FlashCardView(
                    flashCard: Binding(for: instance),
                    toolPicker: $toolPicker,
                    isEditing: Binding(
                        get: { selectedCardID == instance.id },
                        set: { newValue in
                            selectedCardID == newValue ? instance.id : nil
                        }
                    ),
                    requestSelect: {
                        selectedCardID = instance.id
                    }
                )
            }
        }
    }
}
