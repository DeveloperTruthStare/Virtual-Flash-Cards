//
//  iPhoneAllCardView.swift
//  Virtual Flash Cards
//
//  Created by Miles  on 2/5/26.
//


import SwiftUI
import SwiftData
import PencilKit

struct iPhoneAllCardView: View {
    @State var toolPicker = PKToolPicker()

    @State private var filteredCards: [FlashCard] = []

    var body: some View {
        NavigationStack {
            VStack {
                FlashCardFilterBar(filteredCards: $filteredCards)
                
                ScrollView {
                    LazyVStack {
                        ForEach(filteredCards) { card in
                            iPhoneDetailCardView(toolPicker: $toolPicker, card: card)
                        }
                    }
                    .padding()
                    .frame(maxWidth: .infinity)
                }
            }
        }
        .frame(maxWidth: .infinity)
    }
}

struct iPhoneDetailCardView: View {
    @State private var isFlipped = false
    @Binding var toolPicker: PKToolPicker
    @State var card: FlashCard
    @State private var showingDetails = false
    var body: some View {
        ScaledFlashCardView(flashCard: $card, isFlipped: $isFlipped, toolPicker: $toolPicker)
            .clipShape(RoundedRectangle(cornerRadius: 15))
            .simultaneousGesture(LongPressGesture(minimumDuration: 0.25)
                .onEnded { _ in
                    UIImpactFeedbackGenerator(style: .soft).impactOccurred()
                }
            )
            .padding(5)
            .background(.blue)
            .clipShape(RoundedRectangle(cornerRadius: 10))
    }
}
