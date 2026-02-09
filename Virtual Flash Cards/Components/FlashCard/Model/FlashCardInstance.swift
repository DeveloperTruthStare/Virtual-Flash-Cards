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
    var width: Double = 500.0
    var height: Double = 300.0
    var zIndex: Double = 0
        
    var dateCreated: Date = Date.now
    
    var card: FlashCard?
    var board: Board?
    
    init(card: FlashCard, position: CGPoint, board: Board? = nil, zIndex: Double = 0) {
        self.card = card
        self.positionX = max(position.x, 0)
        self.positionY = max(position.y, 0)
        self.zIndex = zIndex
        
        self.board = board
    }
}

extension FlashCardInstance {
    static let sampleData: [FlashCardInstance] = []
    static var Preview: FlashCardInstance {
        FlashCardInstance(card: FlashCard.Preview, position: CGPoint(x: 200, y: 200))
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
}

