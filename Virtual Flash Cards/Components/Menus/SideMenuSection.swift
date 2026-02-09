//
//  SideMenuSection.swift
//  Virtual Flash Cards
//
//  Created by Miles  on 2/6/26.
//


import SwiftUI
import SwiftData

struct SideMenuSection: View {
    var menuSection: MenuSection
    // TODO: Enable collapsing
    @State private var expanded = false
    var body: some View {
        LazyVStack {
            switch menuSection.actions.count {
            case 0:
                noOptionSection
            case 1:
                singleOptionSection
            default:
                multiOptionSection
            }
        }
    }
    var noOptionSection: some View {
        Text(menuSection.header)
            .font(.title)
    }
    var singleOptionSection: some View {
        SideMenuItem(menuAction: menuSection.actions[0])
    }
    
    var multiOptionSection: some View {
        VStack {
            HStack {
                Image(systemName: expanded ? "chevron.down" : "chevron.right")
                Text(menuSection.header)
                    .font(.headline)
                Spacer()
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 16)
            .background(.black.opacity(0.01))
            .onTapGesture {
                expanded.toggle()
            }
            .glassEffect()

            if expanded {
                ForEach(menuSection.actions.indices, id: \.self) { actionIndex in
                    SideMenuItem(menuAction: menuSection.actions[actionIndex])
                        .padding([.leading], 8)
                }
            }
        }
    }
}

#Preview {
    SideMenuSection(
        menuSection: MenuSection(
            header: "Test",
            actions: [
                // Button with Action
                MenuAction(iconName: "folder", label: "First Button") { _ in
                    print("First Button")
                },
                // Button with Context Menu
                MenuAction(
                    iconName: "pencil",
                    label: "Second Button",
                    contextMenu: ContextMenu(
                        options: .vertical,
                        sections: [
                            MenuSection(
                                header: "Actions",
                                actions: [
                                    MenuAction(iconName: "folder", label: "Context Menu Button 1") { _ in
                                        print("Context Menu Item 1")
                                    },
                                    MenuAction(iconName: "folder", label: "Context Menu Button 2") { _ in
                                        print("Context Menu Item 2")
                                    }
                                ]
                            )
                        ]
                    )
                ) { _ in
                    print("Second Button")
                }
            ]
        )
    )
    .padding()
    .background(.thinMaterial)
}
