//
//  BoardCardList.swift
//  Virtual Flash Cards
//
//  Created by Miles  on 2/9/26.
//


import SwiftUI
import PencilKit
import SwiftData

internal import Combine



struct BoardCardList: View {
    @Binding var toolPicker: PKToolPicker
    let board: Board
    @Binding var searchFilter: SearchFilter
    
    @State private var expanded = false
    
    var body: some View {
        LazyVStack {
            HStack(spacing: 12) {
                HStack(spacing: 8) {
                    Image(systemName: expanded ? "chevron.down" : "chevron.right")
                        .padding()
                    Text(board.name)
                        .lineLimit(1)
                        .truncationMode(.tail)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                Text("\(searchFilter.filter(instances: board.requiredCards).count) cards")
                    .frame(width: 160, alignment: .trailing)
                    .foregroundStyle(.secondary)
            }
            .padding(.horizontal)
            .background(.thickMaterial)
            .contentShape(Rectangle())
            .onTapGesture { expanded.toggle() }

            if expanded {
                Divider()
                ForEach(board.requiredCards) { card in
                    DetailedCardView(card: card.requiredCard, toolPicker: $toolPicker)
                }
            }
        }
    }
}
