//
//  FlashCardStore.swift
//  Virtual Flash Cards
//
//  Created by Miles  on 2/9/26.
//

import SwiftUI
import SwiftData
internal import Combine
import PencilKit

@MainActor
final class FlashCardStore: ObservableObject, Observable {
    
    // MARK: - Published signals (lightweight)
    @Published private(set) var cardIDs: [UUID] = []
    
    // MARK: - Internal indexes (not published)
    private var cardsByID: [UUID: FlashCard] = [:]
    private let context: ModelContext
    
    // MARK: - Init
    init(context: ModelContext) {
        self.context = context
        loadFromDisk()
    }
    
    // MARK: - Public access
    func card(id: UUID) -> FlashCard {
        cardsByID[id]!
    }
    
    // MARK: - CRUD
    func createCard() -> UUID {
        let card = FlashCard(front: PKDrawing().dataRepresentation(), back: PKDrawing().dataRepresentation())
        context.insert(card)
        
        cardsByID[card.id] = card
        cardIDs.append(card.id)
        
        save()
        return card.id
    }
    
    func deleteCard(id: UUID) {
        guard let card = cardsByID[id] else { return }
        
        context.delete(card)
        cardsByID[id] = nil
        cardIDs.removeAll { $0 == id }
        
        save()
    }
    
    // MARK: - Loading / Persistence
    private func loadFromDisk() {
        let descriptor = FetchDescriptor<FlashCard>()
        let flashCards = (try? context.fetch(descriptor)) ?? []
        
        cardsByID = Dictionary(uniqueKeysWithValues: flashCards.map { ($0.id, $0) })
        cardIDs = flashCards.map(\.id)
    }
    
    private func save() {
        try? context.save()
    }
}
