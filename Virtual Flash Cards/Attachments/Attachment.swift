//
//  Attachment.swift
//  Virtual Flash Cards
//
//  Created by Miles  on 1/20/26.
//


import SwiftData
import PencilKit
import CoreGraphics


extension Attachment {
    enum AttachmentType: String, CaseIterable, Codable {
        case image = "Image"
        case webpage = "Webpage"
        case pdf = "PDF"
    }
}

@Model
class Attachment {
    var id: UUID = UUID()
    var attachmentType: AttachmentType = AttachmentType.image
    var attachmentData: Data? = nil
    
    var dateCreated: Date = Date.now
    
    @Relationship(deleteRule: .cascade, inverse: \AttachmentInstance.attachment)
    var instances: [AttachmentInstance]?
    
    
    init(attachmentType: AttachmentType, data: Data? = nil) {
        self.attachmentType = attachmentType
        self.attachmentData = data
        self.instances = []
    }
}


extension Attachment {
    var image: UIImage? {
        attachmentData.flatMap {
            UIImage(data: $0)
        }
    }
    
    static var ImagePreview: Attachment {
        Attachment(attachmentType: .image)
    }
}
