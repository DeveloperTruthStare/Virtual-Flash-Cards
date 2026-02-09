//
//  FlashCardCanvas.swift
//  Virtual Flash Cards
//
//  Created by Miles  on 1/21/26.
//


import SwiftUI
import PencilKit

/*
 * Takes in a binding to a flash card and a isFlipped Bool
 * Manages the display and transition from one side of the flash card to the other
 * also passes allong the coordinator for
 */
struct FlashCardCanvas: View {
    @Binding var flashCard: FlashCard
    @Binding var isFlipped: Bool
    @Binding var toolPicker: PKToolPicker

    var body: some View {
        HStack {
            if isFlipped {
                IndexCardCanvas(drawing: $flashCard.backDrawing, toolPicker: $toolPicker)
                    .frame(width: 500, height: 300)
                    .transition(.move(edge: .trailing))
            } else {
                IndexCardCanvas(drawing: $flashCard.frontDrawing, toolPicker: $toolPicker)
                    .frame(width: 500, height: 300)
                    .transition(.move(edge: .leading))
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .animation(.easeInOut(duration: 0.3), value: isFlipped)
        .onTapGesture(count: 2) {
            isFlipped.toggle()
        }
    }
}
