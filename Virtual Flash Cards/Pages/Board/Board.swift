//
//  Board.swift
//  Virtual Flash Cards
//
//  Created by Miles  on 1/14/26.
//


import SwiftData
import PencilKit
import CoreGraphics

@Model
class Board {
    var id: UUID = UUID()
    var name: String = "New Board"
    
    var dateCreated: Date = Date.now

    @Relationship(deleteRule: .cascade, inverse: \FlashCardInstance.board,)
    var cards: [FlashCardInstance]? = []
    
    @Relationship(deleteRule: .cascade, inverse: \AttachmentInstance.board)
    var attachments: [AttachmentInstance]? = []
    
    init(name: String) {
        self.name = name
        self.cards = []
        self.attachments = []
    }
}

extension Board {
    static func addNewFlashCard(to board: Board, position: CGPoint,
                         zIndex: Int = 0,
                         in context: ModelContext) {
        
        let card = FlashCard(front: PKDrawing().dataRepresentation(),
                             back: PKDrawing().dataRepresentation())
        
        let instance = FlashCardInstance(card: card,
                                         positionX: position.x,
                                         positionY: position.y,
                                         board: board,
                                         zIndex: zIndex)
        
        if board.cards == nil { board.cards = [] }
        
        board.cards!.append(instance)
        
        context.insert(card)
        context.insert(instance)
        
        do {
            try context.save()
        } catch {
            fatalError("Failed to add flash card: \(error)")
        }
    }
    
    static func addNewPhoto(to board: Board, position: CGPoint, in context: ModelContext) {
        let attachment = Attachment(attachmentType: .image)
        
        let instance = AttachmentInstance(attachment: attachment, board: board, positionX: position.x, positionY: position.y)
        
        if board.attachments == nil { board.attachments = [] }
        
        board.attachments!.append(instance)
        
        context.insert(attachment)
        context.insert(instance)
        
        do {
            try context.save()
        } catch {
            fatalError("Failed to add photo: \(error)")
        }
    }
    
    var requiredCards: [FlashCardInstance] {
        guard let cards = self.cards else {
            fatalError("Invariant Violated: Board.cards should never be nil")
        }
        return cards
    }
    
    var requiredAttachments: [AttachmentInstance] {
        guard let attachments = self.attachments else { fatalError("Invariant Violated: Board.attachments should never be nil") }
        return attachments
    }
}
