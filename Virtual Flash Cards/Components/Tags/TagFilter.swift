//
//  TagFilter.swift
//  Virtual Flash Cards
//
//  Created by Miles  on 1/21/26.
//

enum TagFilter: Hashable, Identifiable {
    case all
    case none
    case tag(Tag)
    case tags([Tag])
    
    var id: String {
        switch self {
        case .all: "all"
        case .none: "none"
        case .tag(let tag): "tag:\(tag.tagName)"
        case .tags(let tags): "tags:\(tags.map(\.tagName).joined(separator: ","))"
        }
    }
    
    var title: String {
        switch self {
        case .all: "all"
        case .none: "none"
        case .tag(let tag): tag.tagName
        case .tags(let tags): "tags:\(tags.map(\.tagName).joined(separator: ", "))"
        }
    }
}
