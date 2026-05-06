//
//  AllCardsView.swift
//  Virtual Flash Cards
//
//  Created by Miles  on 1/16/26.
//


import SwiftUI
import PencilKit
import SwiftData

protocol Filterable: Identifiable {
    func getName() -> String
}

enum Filter<T: Filterable> {
    case all
    case none
    case one(T)
    case many([T])
    
    var id: String {
        switch self {
        case .all: return "all"
        case .none: return "none"
        case .one(let thing): return thing.getName()
        case .many(let things): return things.map{$0.getName()}.joined(separator: ",")
        }
    }
    
    var title: String {
        switch self {
        case .all: return "All"
        case .none: return "None"
        case .one(let thing): return thing.getName()
        case .many(let things): return "\(things.count) Selected"
        }
    }
}

struct FilterSelector<T: Filterable>: View {
    @Binding var filter: Filter<T>
    @State var expanded = false
    @State var options: [T] = []
    
    var body: some View {
        Button {
            expanded.toggle()
        } label: {
            Text(filter.title)
        }
        .popover(isPresented: $expanded) {
            ForEach(options) { option in
                
            }
        }
    }
}

struct SearchFilterView: View {
    @Binding var searchFilter: SearchFilter
    
    var body: some View {
        
    }
}

struct AllCardsView: View {
    @Binding var toolPicker: PKToolPicker
    
    @Query(sort: \Board.name) private var boards: [Board]
    @Query(sort: \FlashCard.dateCreated) private var cards: [FlashCard]
    
    @State private var searchFilter: SearchFilter = SearchFilter(
        board: BoardFilter.all,
        tag: TagFilter.all
    )
    private let orphanedFilter = SearchFilter(board: .orphaned, tag: .all)
    
    var orphanedCards: [FlashCard] {
        orphanedFilter.filter(cards: cards)
    }
    
    @State private var expanded = false
    
    var body: some View {
        VStack {
            SearchFilterView(searchFilter: $searchFilter)
            
            ScrollView {
                LazyVStack {
                    
                    HStack(spacing: 12) {
                        HStack(spacing: 8) {
                            Image(systemName: expanded ? "chevron.down" : "chevron.right")
                                .padding()
                            Text("Orphaned Cards")
                                .lineLimit(1)
                                .truncationMode(.tail)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        Text("\(orphanedFilter.filter(cards: cards).count) cards")
                            .frame(width: 160, alignment: .trailing)
                            .foregroundStyle(.secondary)
                    }
                    .padding(.horizontal)
                    .background(.thickMaterial)
                    .contentShape(Rectangle())
                    .onTapGesture { expanded.toggle() }
                    
                    if expanded {
                        Divider()
                        ForEach(orphanedCards) { card in
                            DetailedCardView(card: card, toolPicker: $toolPicker)
                        }
                    }
                    
                    ForEach(boards) { board in
                        BoardCardList(toolPicker: $toolPicker, board: board, searchFilter: $searchFilter)
                    }
                }
            }
            .padding([.top], 50)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(.ultraThinMaterial)
        }
    }
}

#Preview {
    AllCardsView(toolPicker: .constant(PKToolPicker()))
        .sampleDataContainer()
}

