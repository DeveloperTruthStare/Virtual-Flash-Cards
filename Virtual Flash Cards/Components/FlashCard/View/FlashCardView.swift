//
//  FlashCardView.swift
//  Virtual Flash Cards
//
//  Created by Miles  on 1/13/26.
//

import SwiftUI
import PencilKit
import SwiftData


struct FlashCardView: View {
    @Environment(DataContainer.self) private var dataContainer
    
    // MARK: Bindings
    @Binding var toolPicker: PKToolPicker
    @State var flashCard: FlashCardInstance
    
    // MARK: Methods
    var requestSelection: () -> Void
    
    // MARK: Internal State Variables
    @State private var isFlipped: Bool = false
    @State private var dragOffset: CGSize = .zero
    
    var borderThickness: CGFloat = 1
        
    var body: some View {
        ZStack(alignment: .top) {
            RoundedRectangle(cornerRadius: 20)
                .fill(.blue)
                .frame(width: flashCard.width + (2 * borderThickness), height: flashCard.height + (2 * borderThickness))
                .offset(x: dragOffset.width, y: dragOffset.height - borderThickness)
            
            FlashCardCanvas(flashCard: $flashCard.requiredCard, isFlipped: $isFlipped, toolPicker: $toolPicker)
                .offset(x: dragOffset.width, y: dragOffset.height)
                .frame(width: flashCard.width, height: flashCard.height)

            
            DragHandle(
                dragOffset: $dragOffset,
                onStartDragging: requestSelection,
                onFinishDragging: { delta in
                    flashCard.positionX = flashCard.positionX + delta.width
                    flashCard.positionY = flashCard.positionY + delta.height
                },
                onDoubleTap: {
                    isFlipped.toggle()
                },
                title: {
                    Text("\(isFlipped ? "Back" : "Front")")
                }
            )
        }
        .overlay(alignment: .topLeading) {
            trashButton
                .padding([.leading, .top], 5)
                .offset(x: dragOffset.width, y: dragOffset.height)
        }
    }
    
    // MARK: UI Elements
    var trashButton: some View {
        RadialMenu(alignment: .topTrailing, actions: [
            MenuAction(iconName: "trash", label: "Trash Instance", action: { _ in
                dataContainer.context.delete(flashCard)
            }),
            MenuAction(iconName: "arrow.counterclockwise", label: "Flip Canvas", action: { _ in
                isFlipped.toggle()
            }),
            MenuAction(iconName: "xmark", label: "Clear Canvas", action: { _ in
                clearActiveCanvas()
            })
        ], mainIcon: "trash", outerRadius: 120, mainIconSmallRadius: 15)
    }
    
    // MARK: Actions
    func clearActiveCanvas() {
        if isFlipped {
            flashCard.card!.backDrawing = PKDrawing()
        } else {
            flashCard.card!.frontDrawing = PKDrawing()
        }
    }
    
    var activeCanvas: PKDrawing {
        isFlipped ? flashCard.card!.backDrawing : flashCard.card!.frontDrawing
    }
}

extension FlashCardView {
    static func Preview() -> some View {
        let CANVAS_SIZE = CGSize(width: 500, height: 300)

        return ZStack(alignment: .top) {
            // Shadow
            RoundedRectangle(cornerRadius: 20)
                .fill(.blue)
                .frame(width: CANVAS_SIZE.width + 2, height: CANVAS_SIZE.height + 2)
            // Canvas Preview
            RoundedRectangle(cornerRadius: 20)
                .fill(.black)
                .frame(width: CANVAS_SIZE.width, height: CANVAS_SIZE.height)
            // Drag Bar Handler
            RoundedRectangle(cornerRadius: 20)
                .fill(.blue)
                .frame(width: CANVAS_SIZE.width + 2, height: 30)
        }
        .position(x: 0, y: CANVAS_SIZE.height/2)
    }
}
