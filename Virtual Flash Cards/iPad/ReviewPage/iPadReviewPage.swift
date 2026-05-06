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
    
    @State var scratchPaper: PKDrawing = PKDrawing()
    
    @Query(sort: \Board.dateCreated) private var boards: [Board]
    
    @Query(sort: \Tag.dateCreated) private var tags: [Tag]
    
    @StateObject var state = ReviewDeck()
    
    var body: some View {
        VStack {
            Text("Reviewing Cards from: \(state.selectedBoards.map { $0.name }.joined(separator: ", "))")
                .font(Font.largeTitle.bold())
            
            HStack {
                Text("Boards: ")
                MultiPicker(sections: .constant([PickerSection<Board>(name: "Boards", options: boards)]), selectedOptions: $state.selectedBoards) { option in
                    Text(option.name)
                }
                
                Text("Tags: ")
                MultiPicker(sections: .constant(state.calculatedTags), selectedOptions: $state.selectedTags) { option in
                    Text(option.tagName)
                }
            }
            if !state.deckLoaded {
                Text("No Deck Loaded")
            } else {
                HStack(alignment: .top) {
                    flashCardArea
                    
                    scratchPaperArea
                }
                .background(.thinMaterial)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(.ultraThinMaterial)
        .onChange(of: state.selectedBoards) {
            state.updatePool()
        }
        .onChange(of: state.selectedTags) {
            state.updatePool()
        }
    }
    
    var scratchPaperArea: some View {
        ZStack(alignment: .topLeading) {
            scratchPaperCanvas
            clearButton
                .padding()
        }
        .padding()
    }
    
    var flashCardArea: some View {
        VStack {
            
            Text("Remaining Cards: \(state.cardsNeedingReview.count)")
            
            ZStack {
                FlashCardCanvas(flashCard: $state.selectedCard, isFlipped: .constant(state.showingAnswer), toolPicker: $toolPicker)
                    .padding()
                    .frame(width: 500, height: 300)
                if state.deckFinished {
                    Text("Finished Deck, Select a new one!")
                }
            }
            
            HStack {
                Text("Level:")
                Text("\(state.selectedCard.bucket)")
            }
            
            CardDetails(card: $state.selectedCard)
            
            HStack {
                Text("Last Reviewed:")
                if let last = state.selectedCard.dateLastReviewed {
                    let timeElapsed = Date.now.timeIntervalSince(last)
                    
                    Text("\(relativeTimeString(since: Date.now.addingTimeInterval(-timeElapsed))) ago")
                } else {
                    Text("Never")
                }
            }
            
            
            showAnswerButton
                .padding()
            
            HStack {
                againButton
                    .padding([.leading])
                
                wrongButton
                    .padding(.horizontal)
                
                goodButton
                    .padding(.horizontal)
                
                correctButton
                    .padding(.horizontal)
            }
        }
    }
    
    private func relativeTimeString(since date: Date) -> String {
        // If the date is in the future or essentially now, show "Just now"
        let now = Date()
        guard date < now else { return "Just now" }
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .full
        return formatter.localizedString(for: date, relativeTo: now)
    }

    
    // MARK: Review Buttons
    var showAnswerButton: some View {
        Button {
            state.showingAnswer.toggle()
        } label: {
            Text(state.showingAnswer ? "Back" : "Show Answer")
                .font(.title)
                .padding()
                .frame(maxWidth: .infinity)
        }
        .buttonStyle(.glass)
    }
    
    var correctButton: some View {
        Button {
            // Mark as correct
            state.correct()
        } label: {
            Text("Correct + 5")
                .padding()
                .frame(maxWidth: .infinity)
        }
        .buttonStyle(.glass)
        .disabled(!state.showingAnswer)
    }
    
    var goodButton: some View {
        Button {
            
        } label: {
            Text("Good + 1")
                .padding()
                .frame(maxWidth: .infinity)
        }
        .buttonStyle(.glass)
        .disabled(!state.showingAnswer)
    }
    
    var wrongButton: some View {
        Button {
            // Mark as wrong
            state.wrong()
        } label: {
            Text("Wrong -1")
                .padding()
                .frame(maxWidth: .infinity)
        }
        .buttonStyle(.glass)
        .disabled(!state.showingAnswer)
    }
    
    var againButton: some View {
        Button {
            
        } label: {
            Text("Again = 0")
                .padding()
                .frame(maxWidth: .infinity)
        }
        .buttonStyle(.glass)
        .disabled(!state.showingAnswer)
    }
    
    // MARK: Scratch Paper
    var scratchPaperCanvas: some View {
        UICanvasView(drawing: $scratchPaper, toolPicker: $toolPicker)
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
    
}

#Preview {
    iPadReviewPage(toolPicker: .constant(PKToolPicker()))
        .sampleDataContainer()
}
