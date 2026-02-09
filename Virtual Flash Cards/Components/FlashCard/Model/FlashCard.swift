//
//  FlashCardModel.swift
//  Virtual Flash Cards
//
//  Created by Miles  on 1/13/26.
//

import SwiftData
import PencilKit
import CoreGraphics
import SwiftUI



@Model
class FlashCard {
    var id: UUID = UUID()
    var front: Data = PKDrawing().dataRepresentation()
    var back: Data = PKDrawing().dataRepresentation()
    var dateCreated: Date = Date.now
    
    var bucket: Int = 0
    var dateLastReviewed: Date? = nil
    
    @Relationship(deleteRule: .nullify, inverse: \Tag.cards)
    var tags: [Tag]? = []
    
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
    static let sampleData: [FlashCard] = [
        FlashCard(front: PKDrawing().dataRepresentation(), back: PKDrawing().dataRepresentation()),
        FlashCard(front: PKDrawing().dataRepresentation(), back: PKDrawing().dataRepresentation()),
        FlashCard(front: PKDrawing().dataRepresentation(), back: PKDrawing().dataRepresentation())
    ]
    static var Preview: FlashCard {
        FlashCard(front: PKDrawing().dataRepresentation(), back: PKDrawing().dataRepresentation())
    }
    
    var requiredInstances: [FlashCardInstance] {
        guard let instances = self.instances else { fatalError("FlashCard.instances cannot be nil") }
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
    
    var requiredTags: [Tag] {
        get {
            if let tags = self.tags {
                return tags
            } else {
                self.tags = []
                return tags!
            }
        }
        set {
            tags = newValue
        }
    }
    
    func addTag(_ tag: Tag) {
        if !requiredTags.contains(where: { $0.id == tag.id } ) {
            requiredTags.append(tag)
        }
    }
    func removeTag(_ tag: Tag) {
        requiredTags.removeAll { $0.id == tag.id }
    }
    
    func hasTag(_ tagFilter: TagFilter) -> Bool {
        switch tagFilter {
        case .all:
            return true
        case .none:
            return requiredTags.isEmpty
        case .tag(let tag):
            return requiredTags.contains(tag)
        }
    }
    
    func hasColor(_ color: UIColor) -> Bool {
        return (backDrawing.strokes + frontDrawing.strokes).contains { $0.ink.color == color }
    }
}
