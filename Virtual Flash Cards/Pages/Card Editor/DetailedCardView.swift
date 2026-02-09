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
    @Query(sort: \Tag.tagName) private var allTags: [Tag]
    
    @State var card: FlashCard
    @State private var isFlipped = false
    @Binding var toolPicker: PKToolPicker
    
    @State var addingTag: Bool = false
    
    var body: some View {
        HStack {
            Spacer()
                .frame(width: 200)
            ScrollView {
                LazyVStack {
                    if card.frontDrawing.strokes.count == 0 {
                        Text("Front drawing is blank")
                    }
                    if card.backDrawing.strokes.count == 0 {
                        Text("Back Drawing is blank")
                    }
                    if !card.requiredInstances.isEmpty {
                        Text("Boards")
                        Divider()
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
                        }
                    } else {
                        Text("No Instances")
                            .font(Font.subheadline.bold())
                            .padding()
                    }
                    Text("Tags")
                    Divider()
                    ForEach(card.requiredTags, id: \.id) { tag in
                        HStack {
                            Text(tag.tagName)
                                .foregroundColor(tag.color)
                            Button {
                                card.removeTag(tag)
                            } label: {
                                Image(systemName: "trash")
                            }
                            .buttonStyle(.glass)
                        }
                    }
                    Button("Add Tag", systemImage: "plus") {
                        addingTag = true
                    }
                    .buttonStyle(.glass)
                    .popover(isPresented: $addingTag) {
                        ScrollView {
                            VStack {
                                Text("Select a tag!")
                                Divider()
                                ForEach(allTags) { tag in
                                    if !card.hasTag(TagFilter.tag(tag)) {
                                        Button {
                                            card.addTag(tag)
                                        } label: {
                                            HStack {
                                                Text(tag.tagName)
                                                    .foregroundColor(tag.color)
                                                Spacer()
                                                Image(systemName: "plus")
                                            }
                                        }
                                        .buttonStyle(.glass)
                                    }
                                }
                            }
                        }
                        .padding(8)
                    }

                    HStack {
                        Text("Bucket:")
                        Text("\(card.bucket)")
                        Text("Last Reviewed:")
                        if card.dateLastReviewed == nil {
                            Text("Never")
                        }
                        if let last = card.dateLastReviewed {
                            Text("\(Date.now.timeIntervalSince(last))")
                        }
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
                .frame(width: 500, height: 300)
            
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
                try? dataContainer.context.save()
            } label: {
                Image(systemName: "trash")
                    .padding(30)
            }
            .buttonStyle(.glass)
            .padding()
        }
    }
}



