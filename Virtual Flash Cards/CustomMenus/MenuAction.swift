//
//  RadialMenuAction.swift
//  Virtual Flash Cards
//
//  Created by Miles  on 1/14/26.
//


import SwiftUI

struct MenuSection {
    let header: String
    var actions: [MenuAction]
    
    init(header: String, actions: [MenuAction]) {
        self.header = header
        self.actions = actions
    }
}

struct MenuAction {
    let iconName: String
    let label: String
    let action: ((CGPoint) -> Void)?
    let preview: AnyView?
    
    init(iconName: String, label: String, action: ((CGPoint) -> Void)? = nil, preview: AnyView? = nil) {
        self.iconName = iconName
        self.label = label
        self.action = action
        self.preview = preview
    }
}
