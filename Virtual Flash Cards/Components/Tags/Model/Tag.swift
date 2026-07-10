//
//  Tag.swift
//  Virtual Flash Cards
//
//  Created by Miles  on 1/21/26.
//


import SwiftData
import CoreGraphics
import SwiftUI

@Model
class Tag {
    var id: UUID = UUID()
    var tagName: String = "Unknown"
    var dateCreated: Date = Date.now
    
    // Persistable color representation
    var colorRed: Double = 0
    var colorGreen: Double = 1
    var colorBlue: Double = 0
    var colorAlpha: Double = 1

    var icon: String = "pencil"
    
    var cards: [FlashCard]? = []
    
    init(tagName: String, color: Color = .green, icon: String = "pencil") {
        self.tagName = tagName
        self.icon = icon
        self.setColor(color)
    }

    var color: Color {
        Color(red: colorRed, green: colorGreen, blue: colorBlue, opacity: colorAlpha)
    }
    func setColor(_ color: Color) {
        // Extract RGBA. If you have a helper to read components, use it; otherwise pick a known palette.
        // For simplicity, assume sRGB here:
        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        
        UIColor(color).getRed(&r, green: &g, blue: &b, alpha: &a)
        colorRed = Double(r)
        colorGreen = Double(g)
        colorBlue = Double(b)
        colorAlpha = Double(a)
    }
    
    func getName() -> String {
        tagName
    }
}


extension Tag {
    static let sampleData: [Tag] = [
        Tag(tagName: "Vocab", color: Color.red),
        Tag(tagName: "Grammar", color: Color.blue),
        Tag(tagName: "Alphabet", color: Color.green),
    ]
    
    var requiredCards: [FlashCard] {
        cards ?? []
    }
}
