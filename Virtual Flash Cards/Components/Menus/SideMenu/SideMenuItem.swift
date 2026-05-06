//
//  SideMenuItem.swift
//  Virtual Flash Cards
//
//  Created by Miles  on 2/6/26.
//


import SwiftUI
import SwiftData

struct SideMenuItem: View {
    @Environment(\.dismiss) private var dismiss
    var menuAction: MenuAction
    @State private var showingDeleteMenu: Bool = false
    
    var body: some View {
        let longPress = LongPressGesture(minimumDuration: 0.5)
            .onEnded { _ in
                guard menuAction.contextMenu != nil else { return }
                showingDeleteMenu = true
            }
        Button {
            if !showingDeleteMenu {
                menuAction.action?(.zero)
            }
        } label: {
            HStack {
                Image(systemName: menuAction.iconName)
                Text(menuAction.label)
                    .foregroundColor(menuAction.foregroundColor)
                Spacer()
            }
            .padding(8)
        }
        .buttonStyle(.glass)
        .simultaneousGesture(longPress)
        .popover(isPresented: $showingDeleteMenu, attachmentAnchor: .rect(.bounds), arrowEdge: .leading) {
            VStack {
                if let contextMenu = menuAction.contextMenu {
                    ForEach(contextMenu.sections.indices, id: \.self) { index in
                        switch contextMenu.options {
                        case .vertical:
                            VStack {
                                Text(contextMenu.sections[index].header)
                                ForEach(contextMenu.sections[index].actions.indices, id: \.self) { itemIdx in
                                    SideMenuItem(menuAction: contextMenu.sections[index].actions[itemIdx])
                                }
                            }
                        case .horizontal:
                            HStack {
                                Text(contextMenu.sections[index].header)
                                ForEach(contextMenu.sections[index].actions.indices, id: \.self) { itemIdx in
                                    SideMenuItem(menuAction: contextMenu.sections[index].actions[itemIdx])
                                }
                            }

                        }
                    }
                }
            }
            .padding()
        }
    }
}
