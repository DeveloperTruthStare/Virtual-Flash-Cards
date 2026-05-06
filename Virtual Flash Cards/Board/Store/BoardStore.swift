//
//  BoardStore.swift
//  Virtual Flash Cards
//
//  Created by Miles  on 2/9/26.
//


import SwiftUI
import SwiftData
internal import Combine

@MainActor
final class BoardStore: ObservableObject, Observable {

    // MARK: - Published signals (lightweight)
    @Published private(set) var boardIDs: [UUID] = []

    // MARK: - Internal indexes (not published)
    private var boardsByID: [UUID: Board] = [:]
    private let context: ModelContext

    // MARK: - Init
    init(context: ModelContext) {
        self.context = context
        loadFromDisk()
    }

    // MARK: - Public access
    func board(id: UUID) -> Board {
        boardsByID[id]!
    }

    // MARK: - CRUD
    func createBoard(name: String) -> UUID {
        let board = Board(name: name)
        context.insert(board)

        boardsByID[board.id] = board
        boardIDs.append(board.id)

        save()
        return board.id
    }

    func renameBoard(id: UUID, to name: String) {
        boardsByID[id]?.name = name
        save()
    }

    func deleteBoard(id: UUID) {
        guard let board = boardsByID[id] else { return }

        context.delete(board)
        boardsByID[id] = nil
        boardIDs.removeAll { $0 == id }

        save()
    }
    
    // MARK: - Flash Card
    func createInstance(of card: FlashCard, on boardID: UUID, at location: CGPoint) -> UUID {
        let board = boardsByID[boardID]!
        let newInstance = FlashCardInstance(card: card, position: location, board: board)
        
        board.cards!.append(newInstance)
        
        context.insert(newInstance)
        
        save()
        
        return newInstance.id
    }

    // MARK: - Loading / Persistence
    private func loadFromDisk() {
        let descriptor = FetchDescriptor<Board>()
        let boards = (try? context.fetch(descriptor)) ?? []
        print("Retrieved \(boards.count) boards")

        boardsByID = Dictionary(uniqueKeysWithValues: boards.map { ($0.id, $0) })
        boardIDs = boards.map(\.id)
    }

    private func save() {
        try? context.save()
    }
}
