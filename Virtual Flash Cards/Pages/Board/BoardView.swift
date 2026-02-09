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
    @State private var selectedCardID: UUID? = nil
    @State private var topMostCard: Int = 1
    
    let coordinator: InfiniteCanvasCoordinator
    @Binding var toolPicker: PKToolPicker
    
    var body: some View {
        VStack {
            Text(board.name)
                .font(Font.largeTitle.bold())
            
            InfiniteCanvas(coordinator: coordinator) {
                ZStack {
                    ForEach(board.requiredCards) { card in
                        FlashCardView(
                            toolPicker: $toolPicker,
                            flashCard: card,
                            requestSelection: {
                                selectedCardID = card.id
                                topMostCard += 1
                                card.zIndex = topMostCard
                            },
                            onFinishedDrag: { delta in
                                card.position = CGPoint(x: card.positionX + delta.width, y: card.positionY + delta.height)
                            }
                        )
                        .id(card.id)
                        .frame(width: 500, height: 300)
                        .position(x: card.position.x + 250, y: card.position.y + 150)
                        .zIndex(Double(card.zIndex))
                    }
                    
                    ForEach(board.requiredAttachments) { attachment in
                        if attachment.requiredAttachment.attachmentType == .image {
                            ImageInstanceView(imageInstance: attachment) { delta in
                                attachment.position = CGPoint(x: attachment.positionX + delta.width, y: attachment.positionY + delta.height)
                            }
                            .id(attachment.id)
                            .frame(width: 500, height: 300)
                            .position(x: attachment.position.x + 250, y: attachment.position.y + 150)
                            .zIndex(0)
                        }
                    }
                }
                .coordinateSpace(.named("BoardSpace"))
            }
        }
        .background(.ultraThinMaterial)
    }
}

