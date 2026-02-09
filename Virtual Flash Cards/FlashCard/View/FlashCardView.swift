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
    @Bindable var flashCard: FlashCardInstance
        
    // MARK: Methods
    var requestSelection: () -> Void
    var onFinishedDrag: (CGSize) -> Void = { _ in }
    
    // MARK: Internal State Variables
    @State private var isFlipped: Bool = false
    @State private var dragOffset: CGSize = .zero

    // MARK: Constants
    let CANVAS_SIZE = CGSize(width: 500, height: 300)
        
    var body: some View {
        ZStack(alignment: .top) {
            
            RoundedRectangle(cornerRadius: 20)
                .fill(.blue)
                .frame(width: 502, height: 302)
                .offset(x: dragOffset.width, y: dragOffset.height - 1)
            
            FlashCardCanvas(flashCard: $flashCard.requiredCard, isFlipped: $isFlipped, toolPicker: $toolPicker)
                .offset(x: dragOffset.width, y: dragOffset.height)
            
            DragHandle(
                dragOffset: $dragOffset,
                onStartDragging: requestSelection,
                onFinishDragging: onFinishedDrag,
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
        .frame(width: CANVAS_SIZE.width, height: CANVAS_SIZE.height)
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
