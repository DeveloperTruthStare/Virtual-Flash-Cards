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
    /* reviewDueDate
     *      - nil = previously/newly created card. Set it to now
     *      - past/current time = card due for review
     *      - future time = review not due yet
     * Should be set to future time when successfully reviewed or delayed
     */
    var reviewDueDate: Date? = nil
    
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
    static var Preview: FlashCard {
        FlashCard(front: PKDrawing().dataRepresentation(), back: PKDrawing().dataRepresentation())
    }
    
    var requiredInstances: [FlashCardInstance] {
        if instances == nil {
            instances = []
        }
        return instances!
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
        case .tags( _): return false
        }
    }
    
    func hasColor(_ color: UIColor) -> Bool {
        return (backDrawing.strokes + frontDrawing.strokes).contains { $0.ink.color == color }
    }
    
    var getReviewDate: Date {
        if self.reviewDueDate == nil {
            self.reviewDueDate = Date()
        }
        return self.reviewDueDate!
    }
    
    func timeUntilReview() -> TimeInterval {
        let hoursElapsed = Date.now.timeIntervalSince(self.dateLastReviewed ?? Date.now) / 3600.0
        let expectedInterval = Double(pow(2.0, Double(self.bucket)))-1
        let timeUntilReview = expectedInterval - hoursElapsed
        return timeUntilReview
    }
    
    // Bucket must be updated before this func is called
    func updateReviewDate() {
        guard let _ = self.dateLastReviewed else {
            print("⚠️ Warning: date last reviewed should not be nil when calling updateReviewDate")
            return
        }
        
        let timeUntilNextReview = Double(pow(2.0, Double(self.bucket)))-1
        self.reviewDueDate = self.dateLastReviewed!.addingTimeInterval(TimeInterval(timeUntilNextReview * 3600.0))
    }
}
