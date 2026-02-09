//
//  FlashCardInstance.swift
//  Virtual Flash Cards
//
//  Created by Miles  on 1/14/26.
//


import SwiftData
import PencilKit
import CoreGraphics

@Model
class FlashCardInstance {
    var id: UUID = UUID()
    
    var positionX: Double = 400
    var positionY: Double = 400
    var zIndex: Int = 0
    
    var dateCreated: Date = Date.now
    
    var card: FlashCard?
    var board: Board?
    
    init(card: FlashCard, positionX: Double, positionY: Double, board: Board? = nil, zIndex: Int = 0) {
        self.card = card
        self.positionX = positionX
        self.positionY = positionY
        self.board = board
        self.zIndex = zIndex
    }
}

extension FlashCardInstance {
    static var Preview: FlashCardInstance {
        FlashCardInstance(card: FlashCard.Preview, positionX: 200, positionY: 200)
    }
    
    var requiredCard: FlashCard {
        get {
            guard let card = self.card else {
                fatalError("Invariant Violated: FlashCardInstance.card should never be nil")
            }
            return card
        }
        set {
            self.card = newValue
        }
    }
    
    var requiredBoard: Board {
        guard let board = self.board else {
            fatalError("Invariant Violated: FlashCardInstance.board should never be nil.")
        }
        return board
    }
    
    var position: CGPoint {
        get { CGPoint(x: positionX, y: positionY) }
        set {
            positionX = newValue.x
            positionY = newValue.y
        }
    }
}

