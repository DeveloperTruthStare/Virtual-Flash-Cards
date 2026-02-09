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
    var width: Double = 250.0
    var height: Double = 250.0
    
    var board: Board?
    var attachment: Attachment?
    
    var dateCreated: Date = Date.now
    
    init(attachment: Attachment, board: Board?, position: CGPoint, size: CGSize) {
        self.attachment = attachment
        self.board = board
        self.positionX = max(position.x, 0)
        self.positionY = max(position.y, 0)
        self.width = size.width
        self.height = size.height
        self.scale = 1.0
    }
}

extension AttachmentInstance {
    var requiredAttachment: Attachment {
        guard let attachment else { fatalError("Attachment is nil") }
        return attachment
    }

    static var ImagePreview: AttachmentInstance {
        AttachmentInstance(attachment: Attachment.ImagePreview, board: nil, position: .zero, size: CGSize(width: 250, height: 250))
    }
}
