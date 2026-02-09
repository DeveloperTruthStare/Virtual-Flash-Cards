//
//  DataContainer.swift
//  Virtual Flash Cards
//
//  Created by Miles  on 1/16/26.
//


import SwiftUI
import SwiftData
import CoreData

@Observable
@MainActor
class DataContainer {
    var modelContainer: ModelContainer
    
    var context: ModelContext {
        modelContainer.mainContext
    }
    
    init(includeSampleData: Bool = false) {
        let schema = Schema([
            FlashCard.self,
            FlashCardInstance.self,
            Board.self,
            Attachment.self,
            AttachmentInstance.self,
            Tag.self
        ])
        
        let config = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)
        
        do {            
            modelContainer = try ModelContainer(for: schema, configurations: config)
            
            if includeSampleData {
                //loadSampleData()
            }
            
        } catch {
            fatalError("Could not Create Model Container: \(error)")
        }
    }
    
    private func loadSampleData() {
        for board in Board.sampleData {
            context.insert(board)
        }
        
        for flashCard in FlashCard.sampleData {
            context.insert(flashCard)
        }
        for instance in FlashCardInstance.sampleData {
            context.insert(instance)
        }
        for tag in Tag.sampleData {
            context.insert(tag)
        }
    }
}

private let sampleContainer = DataContainer(includeSampleData: true)

extension View {
    func sampleDataContainer() -> some View {
        self.environment(sampleContainer).modelContainer(sampleContainer.modelContainer)
    }
}
