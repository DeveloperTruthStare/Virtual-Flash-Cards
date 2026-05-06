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
    
    func getName() -> String {
        name
    }
}

extension Board {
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
