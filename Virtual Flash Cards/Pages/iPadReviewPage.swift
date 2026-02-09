//
//  ReviewPage.swift
//  Virtual Flash Cards
//
//  Created by Miles  on 1/21/26.
//


import SwiftUI
import SwiftData
import PencilKit

struct iPadReviewPage: View {
    @Binding var toolPicker: PKToolPicker
    
    @State var showingAnswer = false
    
    @State var selectedCard: FlashCard = FlashCard(
        front: PKDrawing().dataRepresentation(),
        back: PKDrawing().dataRepresentation()
    )
    
    @State var scratchPaper: PKDrawing = PKDrawing()
    
    @Environment(DataContainer.self) private var dataContainer
    
    @Query(sort: \Board.dateCreated) private var boards: [Board]
    @State private var selectedBoards: [Board] = []
    
    @Query(sort: \Tag.dateCreated) private var tags: [Tag]
    @State private var selectedTags: [Tag] = []
    
    private var calculatedTags: [PickerSection<Tag>] {
        var availableTags: [Tag] = []
        for board in selectedBoards {
            for card in board.requiredCards {
                for tag in card.requiredCard.requiredTags {
                    if !availableTags.contains(tag) {
                        availableTags.append(tag)
                    }
                }
            }
        }
        
        return [PickerSection<Tag>(name: "Available Tags", options: availableTags)]
    }
    
    var body: some View {
        VStack {
            Text("Reviewing Cards from: \(selectedBoards.map { $0.name }.joined(separator: ", "))")
                .font(Font.largeTitle.bold())
            
            HStack {
                Text("Boards: ")
                MultiPicker(sections: .constant([PickerSection<Board>(name: "Boards", options: boards)]), selectedOptions: $selectedBoards) { option in
                    Text(option.name)
                }
                
                Text("Tags: ")
                MultiPicker(sections: .constant(calculatedTags), selectedOptions: $selectedTags) { option in
                    Text(option.tagName)
                }
            }
            
            HStack(alignment: .top) {
                // Left Hand Column
                VStack {
                    FlashCardCanvas(flashCard: $selectedCard, isFlipped: .constant(showingAnswer), toolPicker: $toolPicker)
                        .padding()
                        .frame(width: 500, height: 300)

                    HStack {
                        Text("Level:")
                        Text("\(selectedCard.bucket)")
                    }
                    
                    HStack {
                        Text("Last Reviewed:")
                        if let last = selectedCard.dateLastReviewed {
                            Text("\(Date.now.timeIntervalSince(last)) seconds ago")
                        } else {
                            Text("Never")
                        }
                    }

                    Text("Boards + Tags")
                        .font(Font.title.bold())
                        .padding()
                    Divider()
                    HStack {
                        // Boards
                        boardList
                        
                        // Tags
                        tagList
                    }
                    Divider()

                    showAnswerButton
                        .padding()
                    
                    HStack {
                        wrongButton
                            .padding([.leading])
                        
                        correctButton
                            .padding([.trailing])
                    }
                }
                
                // Scratch Paper
                ZStack(alignment: .topLeading) {
                    scratchPaperCanvas
                    clearButton
                        .padding()
                }
                .padding()
            }
            .background(.thinMaterial)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(.ultraThinMaterial)
        .onChange(of: selectedBoards) {
            updatePool()
        }
        .onChange(of: selectedTags) {
            updatePool()
        }
    }
    
    // MARK: Board List
    var boardList: some View {
        VStack {
            if selectedCard.requiredInstances.isEmpty {
                Text("No Boards")
            } else {
                ForEach(selectedCard.requiredInstances, id: \FlashCardInstance.id) { instance in
                    if let board = instance.board {
                        Text(board.name)
                            .padding()
                    }
                }
            }
        }
    }
    
    // MARK: Tags List
    var tagList: some View {
        VStack {
            if selectedCard.requiredTags.isEmpty {
                Text("No Tags")
            } else {
                ForEach(selectedCard.requiredTags) { tag in
                    Text(tag.tagName)
                        .foregroundColor(tag.color)
                }
            }
        }
    }
    
    // MARK: Review Buttons
    var showAnswerButton: some View {
        Button {
            showingAnswer.toggle()
        } label: {
            Text(showingAnswer ? "Back" : "Show Answer")
                .font(.title)
                .padding()
                .frame(maxWidth: .infinity)
        }
        .buttonStyle(.glass)
    }
    
    var correctButton: some View {
        Button {
            // Mark as correct
            correct()
        } label: {
            Image(systemName: "checkmark")
                .padding()
                .frame(maxWidth: .infinity)
        }
        .buttonStyle(.glass)
        .disabled(!showingAnswer)
    }
    
    var wrongButton: some View {
        Button {
            // Mark as wrong
            wrong()
        } label: {
            Image(systemName: "xmark")
                .padding()
                .frame(maxWidth: .infinity)
        }
        .buttonStyle(.glass)
        .disabled(!showingAnswer)
    }
    
    // MARK: Scratch Paper
    var scratchPaperCanvas: some View {
        IndexCardCanvas(drawing: $scratchPaper, toolPicker: $toolPicker)
            .clipShape(RoundedRectangle(cornerRadius: 20))
            .padding(5)
            .background(.blue)
            .clipShape(RoundedRectangle(cornerRadius: 20))
    }
    
    var clearButton: some View {
        Button {
            scratchPaper.strokes.removeAll()
        } label: {
            Text("Clear")
                .font(.title)
                .padding()
        }
        .buttonStyle(.glass)
    }
    
    @State private var poolOfCards: Set<FlashCard> = []
    
    @State private var cardsToReview: Set<FlashCard> = []
    @State private var reviewedCards: Set<FlashCard> = []
    
    private func updatePool() {
        poolOfCards.removeAll()
        cardsToReview.removeAll()
        for board in selectedBoards {
            for card in board.requiredCards {
                if card.requiredCard.requiredTags.contains(where: { tag in
                    selectedTags.contains(tag)
                }) {
                    poolOfCards.insert(card.requiredCard)
                }
            }
        }
        
        // Now we have all the cards we want to review, check which ones are due
        for card in poolOfCards {
            if card.dateLastReviewed == nil {
                cardsToReview.insert(card)
            } else if let last = card.dateLastReviewed {
                let hoursElapsed = Date.now.timeIntervalSince(last) / 3600.0
                if Double(pow(2.0, Double(card.bucket)))-1 < hoursElapsed {
                    cardsToReview.insert(card)
                }
            }
        }
        
        nextCard()
    }
    
    private func correct() {
        selectedCard.bucket += 1
        selectedCard.dateLastReviewed = Date.now
        
        
        do {
            try dataContainer.context.save()
        } catch {
            print(error)
        }
        
        cardsToReview.remove(selectedCard)
        nextCard()
    }
    
    private func wrong() {
        selectedCard.bucket = 0
        selectedCard.dateLastReviewed = Date.now

        do {
            try dataContainer.context.save()
        } catch {
            print(error)
        }
        nextCard()
    }
    
    private func nextCard() {
        showingAnswer = false
        selectedCard = cardsToReview.randomElement() ?? selectedCard
    }
}


#Preview {
    iPadReviewPage(toolPicker: .constant(PKToolPicker()))
        .sampleDataContainer()
}
