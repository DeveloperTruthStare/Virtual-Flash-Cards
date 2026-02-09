//
//  MenuSection.swift
//  Virtual Flash Cards
//
//  Created by Miles  on 2/9/26.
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