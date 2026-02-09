import SwiftUI
import SwiftData
import PencilKit

struct iPhoneAllCardView: View {
    @State var toolPicker = PKToolPicker()

    @State private var showingMenuForCard: FlashCard? = nil
    
    @State private var filteredCards: [FlashCard] = []

    
    var body: some View {
        NavigationStack {
            VStack {
                FlashCardFilterBar(filteredCards: $filteredCards)
                
                ScrollView {
                    LazyVStack {
                        ForEach(filteredCards) { card in
                            ScaledFlashCardView(flashCard: .constant(card), toolPicker: $toolPicker)
                                .clipShape(RoundedRectangle(cornerRadius: 15))
                                .simultaneousGesture(LongPressGesture(minimumDuration: 0.25)
                                    .onEnded { _ in
                                        UIImpactFeedbackGenerator(style: .soft).impactOccurred()
                                        showingMenuForCard = card
                                        print("Long Press Card")
                                    }
                                )
                                .padding(5)
                                .background(.blue)
                                .clipShape(RoundedRectangle(cornerRadius: 10))
                        }
                    }
                    .popover(item: $showingMenuForCard, attachmentAnchor: .rect(.bounds), arrowEdge: .top) { card in
                        LazyVStack {
                            Button("Add Tag") {
                                
                            }
                            ForEach(card.requiredTags) { tag in
                                HStack {
                                    Text(tag.tagName)
                                        .foregroundColor(tag.color)
                                    Button {
                                        print("Deleting tag \(tag.tagName)")
                                    } label: {
                                        Image(systemName: "trash")
                                    }
                                }
                            }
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