//
//  RadialMenuAction.swift
//  Virtual Flash Cards
//
//  Created by Miles  on 1/14/26.
//


import SwiftUI

struct MenuAction {
    let iconName: String
    let label: String
    let foregroundColor: Color
    
    // Tap Action
    let action: ((CGPoint) -> Void)?
    // Drag Action
    let preview: AnyView?
    // Hold Action
    let contextMenu: ContextMenu?
    
    
    init(
        iconName: String,
        label: String,
        foregroundColor: Color = Color.white,
        contextMenu: ContextMenu? = nil,
        action: ((CGPoint) -> Void)? = nil,
        preview: AnyView? = nil
    ) {
        self.iconName = iconName
        self.label = label
        self.action = action
        self.preview = preview
        self.foregroundColor = foregroundColor
        self.contextMenu = contextMenu
    }
}
