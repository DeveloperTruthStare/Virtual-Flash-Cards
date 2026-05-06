//
//  CardDetails.swift
//  Virtual Flash Cards
//
//  Created by Miles  on 3/6/26.
//


import SwiftUI
import SwiftData
import PencilKit

struct CardDetails: View {
    @Binding var card: FlashCard
    
    var body: some View {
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

    }
    
    // MARK: Board List
    var boardList: some View {
        VStack {
            if card.requiredInstances.isEmpty {
                Text("No Boards")
            } else {
                ForEach(card.requiredInstances, id: \FlashCardInstance.id) { instance in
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
            if card.requiredTags.isEmpty {
                Text("No Tags")
            } else {
                ForEach(card.requiredTags) { tag in
                    Text(tag.tagName)
                        .foregroundColor(tag.color)
                }
            }
        }
    }
}

#Preview {
    CardDetails(card: .constant(FlashCard.Preview))
}
