//
//  FlashCardModel.swift
//  Virtual Flash Cards
//
//  Created by Miles  on 1/13/26.
//

import SwiftData
import PencilKit
import CoreGraphics

@Model
class FlashCard {
    var id: UUID = UUID()
    var front: Data = PKDrawing().dataRepresentation()
    var back: Data = PKDrawing().dataRepresentation()
    var dateCreated: Date = Date.now
    
    @Relationship(deleteRule: .cascade, inverse: \FlashCardInstance.card)
    var instances: [FlashCardInstance]? = []
    
    init(front: Data, back: Data) {
        self.front = front
        self.back = back
        self.dateCreated = Date.now
        self.instances = []
    }
}

extension FlashCard {
    static var Preview: FlashCard {
        FlashCard(front: PKDrawing().dataRepresentation(), back: PKDrawing().dataRepresentation())
    }
    
    var requiredInstances: [FlashCardInstance] {
        guard let instances = self.instances else {
            fatalError("Invariant violated: FlashCard.instances should never be nil")
        }
        return instances
    }
    
    var frontDrawing: PKDrawing {
        get { (try? PKDrawing(data: front)) ?? PKDrawing() }
        set {
            front = newValue.dataRepresentation()
        }
    }
    
    var backDrawing: PKDrawing {
        get { (try? PKDrawing(data: back)) ?? PKDrawing() }
        set {
            back = newValue.dataRepresentation()
        }
    }
}
