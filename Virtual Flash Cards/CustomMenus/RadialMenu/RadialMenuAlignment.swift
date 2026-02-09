//
//  RadialMenuAlignment.swift
//  Virtual Flash Cards
//
//  Created by Miles  on 1/15/26.
//


import SwiftUI

enum RadialMenuAlignment {
    case topLeading
    case topTrailing
    case bottomLeading
    case bottomTrailing
    
    var startingAngle: CGFloat {
        switch self {
        case .topLeading:
            return 2 * CGFloat.pi * 3 / 4
        case .topTrailing:
            return 2 * CGFloat.pi / 2
        case .bottomLeading:
            return 0.0
        case .bottomTrailing:
            return 2 * CGFloat.pi / 4
        }
    }
    
    var endingAngle: CGFloat {
        switch self {
        case .topLeading:
            return 2 * CGFloat.pi
        case .topTrailing:
            return CGFloat.pi * 3 / 2
        case .bottomLeading:
            return CGFloat.pi / 2
        case .bottomTrailing:
            return CGFloat.pi
        }
    }
    
    var isBottom: Bool {
        self == .bottomLeading || self == .bottomTrailing
    }
    
    var isTop: Bool {
        self == .topLeading || self == .topTrailing
    }
    
    var isLeading: Bool {
        self == .topLeading || self == .bottomLeading
    }
    
    var isTrailing: Bool {
        self == .topTrailing || self == .bottomTrailing
    }
}
