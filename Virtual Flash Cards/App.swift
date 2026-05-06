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
    private let dataContainer = DataContainer()
    @StateObject private var boardStore: BoardStore
    @StateObject private var flashCardStore: FlashCardStore
    @StateObject private var tagStore: TagStore
    
    init() {
        let context = dataContainer.context
        _boardStore = StateObject(wrappedValue: BoardStore(context: context))
        _flashCardStore = StateObject(wrappedValue: FlashCardStore(context: context))
        _tagStore = StateObject(wrappedValue: TagStore(context: context))
    }
    
    var body: some Scene {
        WindowGroup {
            switch UIDevice.current.userInterfaceIdiom {
            case .pad:
                iPadHomeScreen()
                    .environment(boardStore)
                    .environment(flashCardStore)
                    .environment(tagStore)
                    .modelContainer(dataContainer.modelContainer)
                    .modelContext(dataContainer.context)
            case .phone:
                iPhoneHomeScreen()
                    .environment(boardStore)
                    .environment(flashCardStore)
                    .environment(tagStore)
                    .modelContainer(dataContainer.modelContainer)
                    .modelContext(dataContainer.context)
            default:
                Text("Unsupported Device Type")
            }
        }
    }
}


