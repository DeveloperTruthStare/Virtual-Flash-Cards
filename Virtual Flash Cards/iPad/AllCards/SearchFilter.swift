//
//  SearchFilter.swift
//  Virtual Flash Cards
//
//  Created by Miles  on 2/9/26.
//


import SwiftData
internal import Combine

class SearchFilter: ObservableObject, Observable {
    @Published var board: BoardFilter
    @Published var tag: TagFilter
    
    init(board: BoardFilter, tag: TagFilter) {
        self.board = board
        self.tag = tag
    }
    
    func filter(instances: [FlashCardInstance]) -> [FlashCard] {
        instances.map { $0.requiredCard }.filter(allows(card:))
    }
    
    func filter(cards: [FlashCard]) -> [FlashCard] {
        cards.filter(allows(card:))
    }
    
    func allows(card: FlashCard) -> Bool {
        switch board {
        case .all:
            return card.hasTag(tag)
        case .orphaned:
            if !card.requiredInstances.isEmpty { return false }
        case .board(let board):
            if !card.requiredInstances.map(\.requiredBoard.id).contains(board.id) {
                return false
            }
        case .boards(let boards):
            if !boards.map(\.id).contains(card.id) { return false }
        }
        
        return card.hasTag(tag)
    }
}
