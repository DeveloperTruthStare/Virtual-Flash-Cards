//
//  TagEditingState.swift
//  Virtual Flash Cards
//
//  Created by Miles  on 2/9/26.
//


import SwiftUI
import SwiftData

enum TagEditingState {
    case new
    case edit(Tag)
    
    var header: String {
        switch self {
        case .new: return "Create New Tag"
        case .edit(let tag): return "Editing: \(tag.tagName) - Instances (\(tag.requiredCards.count))"
        }
    }
    
    var confirmText: String {
        switch self {
        case .new: return "Create"
        case .edit: return "Save"
        }
    }
}
