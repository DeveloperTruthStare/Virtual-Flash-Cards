//
//  ContextMenu.swift
//  Virtual Flash Cards
//
//  Created by Miles  on 2/9/26.
//


import SwiftUI

enum ContextMenuOptions {
    case vertical
    case horizontal
}

struct ContextMenu {
    var options: ContextMenuOptions
    var sections: [MenuSection]
}
