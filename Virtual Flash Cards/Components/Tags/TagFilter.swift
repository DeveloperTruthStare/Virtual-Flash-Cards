//
//  TagFilter.swift
//  Virtual Flash Cards
//
//  Created by Miles  on 1/21/26.
//


import SwiftData
import CoreGraphics
import SwiftUI

enum TagFilter: Hashable, Identifiable {
    case none
    case tag(Tag)
    
    var id: String {
        switch self {
        case .none: "none"
        case .tag(let tag): "tag:\(tag.tagName)"
        }
    }
    
    var title: String {
        switch self {
        case .none: "none"
        case .tag(let tag): tag.tagName
        }
    }
}