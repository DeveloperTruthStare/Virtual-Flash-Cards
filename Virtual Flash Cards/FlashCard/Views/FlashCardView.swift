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
    @Environment(FlashCardStore.self) private var cardStore: FlashCardStore
    // MARK: Bindings
    @Binding var toolPicker: PKToolPicker
    @State var flashCard: FlashCardInstance
    
    // MARK: Methods
    var requestSelection: () -> Void
    
    // MARK: Internal State Variables
    @State private var isFlipped: Bool = false
    @State private var dragOffset: CGSize = .zero
    
    var borderThickness: CGFloat = 1
    
    @State private var sizeOffset: CGSize = .zero
    
    var body: some View {
        ZStack(alignment: .top) {
            RoundedRectangle(cornerRadius: 20)
                .fill(.blue)
                .frame(width: flashCard.width + (2 * borderThickness) + sizeOffset.width, height: flashCard.height + (2 * borderThickness) + sizeOffset.height)
                .offset(x: dragOffset.width+sizeOffset.width/2, y: dragOffset.height - borderThickness + max(0, sizeOffset.height)/2)
            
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
            
            Circle()
                .fill(.red)
                .frame(width: 25, height: 25)
                .offset(x: flashCard.width/2-12.5 + sizeOffset.width, y: flashCard.height-25 + sizeOffset.height)
                .gesture(
                    DragGesture(minimumDistance: 0)
                        .onChanged { value in
                            sizeOffset = value.translation
                            
                        }
                        .onEnded { _ in
                            // Apply translation to the main position
                            flashCard.width += sizeOffset.width
                            flashCard.height += sizeOffset.height
                            sizeOffset = .zero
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
                cardStore.deleteCard(id: flashCard.id)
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
            flashCard.requiredCard.backDrawing = PKDrawing()
        } else {
            flashCard.requiredCard.frontDrawing = PKDrawing()
        }
    }
    
    var activeCanvas: PKDrawing {
        isFlipped ? flashCard.card!.backDrawing : flashCard.card!.frontDrawing
    }
}

extension FlashCardView {
    static func Preview() -> some View {
        let CANVAS_SIZE = CGSize(width: DEFAULT_WIDTH, height: DEFAULT_HEIGHT)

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
