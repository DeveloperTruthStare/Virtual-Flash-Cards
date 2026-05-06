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
    private let baseSize = CGSize(width: DEFAULT_WIDTH, height: DEFAULT_HEIGHT)
    
    @Binding var flashCard: FlashCard
    @Binding var isFlipped: Bool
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
