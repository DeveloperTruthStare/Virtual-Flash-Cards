//
//  TagStore.swift
//  Virtual Flash Cards
//
//  Created by Miles  on 2/9/26.
//

import SwiftUI
import SwiftData
internal import Combine

@MainActor
final class TagStore: ObservableObject, Observable {
    
    // MARK: - Published signals (lightweight)
    @Published private(set) var tagIDs: [UUID] = []
    
    // MARK: - Internal indexes (not published)
    private var tagsByIDs: [UUID: Tag] = [:]
    private let context: ModelContext
    
    // MARK: - Init
    init(context: ModelContext) {
        self.context = context
        loadFromDisk()
    }
    
    // MARK: - Public Access
    func tag(id: UUID) -> Tag {
        tagsByIDs[id]!
    }
    
    // MARK: - CRUD
    func create(name: String, color: Color) -> UUID {
        let tag = Tag(tagName: name, color: color)
        context.insert(tag)
        
        tagsByIDs[tag.id] = tag
        tagIDs.append(tag.id)
        
        save()
        
        return tag.id
    }
    
    func delete(id: UUID) {
        guard let tag = tagsByIDs[id] else { return }
        
        context.delete(tag)
        tagsByIDs[id] = nil
        tagIDs.removeAll { $0 == id }
        
        save()
    }
    
    // MARK: - Loading / Persistence
    private func loadFromDisk() {
        let descriptor = FetchDescriptor<Tag>()
        let tags = (try? context.fetch(descriptor)) ?? []
        
        tagsByIDs = Dictionary(uniqueKeysWithValues: tags.map { ($0.id, $0) })
        tagIDs = tags.map(\.id)
    }
    
    private func save() {
        try? context.save()
    }
}
