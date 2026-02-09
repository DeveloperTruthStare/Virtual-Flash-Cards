//
//  AttachmentInstance.swift
//  Virtual Flash Cards
//
//  Created by Miles  on 1/20/26.
//


import SwiftData
import PencilKit
import CoreGraphics

@Model
class AttachmentInstance {
    var id: UUID = UUID()
    var positionX: Double = 0.0
    var positionY: Double = 0.0
    var scale: Double = 1.0
    
    var board: Board?
    var attachment: Attachment?
    
    var dateCreated: Date = Date.now
    
    init(attachment: Attachment, board: Board?, positionX: Double, positionY: Double) {
        self.attachment = attachment
        self.board = board
        self.positionX = positionX
        self.positionY = positionY
        self.scale = 1.0
    }
}


extension AttachmentInstance {
    var requiredAttachment: Attachment {
        guard let attachment else { fatalError("Attachment is nil") }
        return attachment
    }
    
    var position: CGPoint {
        get {
            return CGPoint(x: self.positionX, y: self.positionY)
        }
        set {
            self.positionX = newValue.x
            self.positionY = newValue.y
        }
    }
    
    static var ImagePreview: AttachmentInstance {
        AttachmentInstance(attachment: Attachment.ImagePreview, board: nil, positionX: 0.0, positionY: 0.0)
    }
}
