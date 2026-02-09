import SwiftUI
import SwiftData

@Observable
@MainActor
class DataContainer {
    var modelContainer: ModelContainer
    
    var context: ModelContext {
        modelContainer.mainContext
    }
    
    init() {
        let schema = Schema([
            FlashCard.self,
            FlashCardInstance.self,
            Board.self
        ])
        let config = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)
        do {
            modelContainer = try ModelContainer(for: schema, configurations: config)
        } catch {
            fatalError("Could not Create Model Container: \(error.localizedDescription)")
        }
    }
}