//
//  RootCardView.swift
//  Virtual Flash Cards
//
//  Created by Miles  on 1/18/26.
//


import SwiftUI
import SwiftData
import PencilKit

struct DetailedCardView: View {
    @Environment(DataContainer.self) private var dataContainer
    @State var card: FlashCard
    @State private var isFlipped = false
    @Binding var toolPicker: PKToolPicker
    
    var body: some View {
        HStack {
            Spacer()
                .frame(width: 200)
            ScrollView {
                LazyVStack {
                    if card.requiredInstances.isEmpty {
                        Text("No Instances")
                            .font(Font.subheadline.bold())
                            .padding()
                        if card.frontDrawing.strokes.count == 0 {
                            Text("Front drawing is blank")
                        }
                        if card.backDrawing.strokes.count == 0 {
                            Text("Back Drawing is blank")
                        }
                    } else {
                        ForEach(card.requiredInstances, id: \.id) { instance in
                            if instance.board == nil {
                                Text("Board is nil")
                            } else {
                                HStack {
                                    Text(instance.requiredBoard.name)
                                        .font(Font.subheadline.bold())
                                        .padding()
                                    Spacer()
                                    Button("", systemImage: "trash") {
                                        
                                    }
                                }
                            }
                            Divider()
                        }
                    }
                    Button("Add to Board", systemImage: "plus") {
                        
                    }
                }
            }
            .background(.ultraThinMaterial)
            .clipShape(RoundedRectangle(cornerRadius: 20))
            .padding()
            .zIndex(1)
            
            Button {
                isFlipped = false
            } label: {
                VStack {
                    Spacer()
                    Image(systemName: "chevron.left")
                    Spacer()
                }
                .padding(5)
            }
            .buttonStyle(.glass)
            .disabled(!isFlipped)
            
            FlashCardCanvas(flashCard: $card, isFlipped: $isFlipped, toolPicker: $toolPicker)
            
            Button {
                isFlipped = true
            } label: {
                VStack {
                    Spacer()
                    Image(systemName: "chevron.right")
                    Spacer()
                }
                .padding(5)
            }
            .buttonStyle(.glass)
            .disabled(isFlipped)

            
            Button {
                dataContainer.context.delete(card)
            } label: {
                Image(systemName: "trash")
                    .padding(30)
            }
            .buttonStyle(.glass)
            .padding()
        }
    }
}



