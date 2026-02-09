//
//  BoardFilter.swift
//  Virtual Flash Cards
//
//  Created by Miles  on 1/21/26.
//


import SwiftUI
import PencilKit
import SwiftData

enum BoardFilter: Hashable, Identifiable {
    case all
    case orphaned
    case board(Board)
    
    var id: String {
        switch self {
        case .all: return "all"
        case .orphaned: return "orphaned"
        case .board(let board): return board.name
        }
    }
    
    var title: String {
        switch self {
        case .all: return "All Cards"
        case .orphaned: return "Orphaned Cards"
        case .board(let board): return "\(board.name) Cards"
        }
    }
}