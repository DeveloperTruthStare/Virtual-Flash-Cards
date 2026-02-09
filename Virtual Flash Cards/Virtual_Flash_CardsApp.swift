//
//  Virtual_Flash_CardsApp.swift
//  Virtual Flash Cards
//
//  Created by Miles  on 1/13/26.
//

import SwiftUI
import SwiftData

@main
struct Virtual_Flash_CardsApp: App {    
    private var dataContainer = DataContainer()
    
    var body: some Scene {
        WindowGroup {
            switch UIDevice.current.userInterfaceIdiom {
            case .pad:
                iPadHomeScreen()
                    .environment(dataContainer)
                    .modelContainer(dataContainer.modelContainer)
                    .modelContext(dataContainer.context)
            case .phone:
                iPhoneHomeScreen()
                    .environment(dataContainer)
                    .modelContainer(dataContainer.modelContainer)
                    .modelContext(dataContainer.context)
            default:
                Text("Unsupported Device Type")
            }
        }
    }
}
