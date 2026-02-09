//
//  ScaledCanvasView.swift
//  Virtual Flash Cards
//
//  Created by Miles  on 1/18/26.
//


import SwiftUI
import SwiftData
import PencilKit

struct ScaledFlashCardView: View {
    private let baseSize = CGSize(width: 500, height: 300)
    
    @Binding var flashCard: FlashCard
    @State private var isFlipped = false
    @Binding var toolPicker: PKToolPicker
    
    var body: some View {
        GeometryReader { geometry in
            let scale = min(geometry.size.width / baseSize.width, geometry.size.height / baseSize.height)
            FlashCardCanvas(flashCard: $flashCard, isFlipped: $isFlipped, toolPicker: $toolPicker)
                .frame(width: baseSize.width, height: baseSize.height)
                .scaleEffect(scale, anchor: .topLeading)
        }
        .aspectRatio(baseSize, contentMode: .fit)
    }
}
