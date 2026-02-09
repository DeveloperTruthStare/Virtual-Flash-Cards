//
//  iPadHomeScreen.swift
//  Virtual Flash Cards
//
//  Created by Miles  on 1/16/26.
//

import SwiftUI
import SwiftData
import PencilKit

enum Sections {
    case cards
    case boards
    case review
}

struct iPadHomeScreen: View {
    @Environment(DataContainer.self) private var dataContainer
    @Query(sort: \Board.name) private var boards: [Board]
    @Query(sort: \Tag.tagName) private var tags: [Tag]
    @Query(sort: \FlashCardInstance.id) var flashCards: [FlashCardInstance]
    
    // MARK: Navigation State
    @State private var currentSection: Sections = .cards
    @State private var currentBoard: Board = Board(name: "Temporary")
    
    // MARK: Conditional Popup Windows
    @State private var creatingNewBoard = false
    @State private var showingBoardEditor = false
    @State private var boardEditing: Board? = nil
    
    @State private var creatingNewTag = false
    @State private var showingTagEditor = false
    @State private var tagEditing: Tag? = nil
    
    @State var toolPicker = PKToolPicker()
        
    var body: some View {
        ZStack(alignment: .top) {
            switch currentSection {
            case .boards:
                BoardView(board: $currentBoard, toolPicker: $toolPicker)
            case .cards:
                AllCardsView(toolPicker: $toolPicker)
            case .review:
                iPadReviewPage(toolPicker: $toolPicker)
            }
        }
        .overlay(alignment: .topLeading) {
            SideMenu(alignment: .leading, menuSections: [
                createReviewSection(),
                createCardSection(),
                MenuSection(header: "Views", actions: []),
                createBoardSection(),
                createTagSection()
            ])
            .sheet(isPresented: $creatingNewBoard) {
                CreateNewBoardView { newBoard in
                    dataContainer.context.insert(newBoard)
                    try? dataContainer.context.save()
                    currentBoard = newBoard
                    currentSection = .boards
                }
            }
            .sheet(isPresented: $creatingNewTag) {
                TagEditor { newTag in
                    dataContainer.context.insert(newTag)
                    try? dataContainer.context.save()
                }
            }
            .sheet(isPresented: $showingTagEditor) {
                if let tag = tagEditing {
                    TagEditor(state: TagEditingState.edit(tag))
                }
            }
        }
    }
    
    // MARK: Create Side Menu
    private func createReviewSection() -> MenuSection {
        return MenuSection(header: "Review", actions: [
            MenuAction(iconName: "graduationcap.fill", label: "All Random SRS") { _ in
                currentSection = .review
            }
        ])
    }
    
    private func createCardSection() -> MenuSection {
        return MenuSection(header: "Cards", actions: [
            MenuAction(iconName: "clipboard", label: "View All Cards") { _ in
                currentSection = .cards
            }
        ])
    }
    
    private func createBoardSection() -> MenuSection {
        var section = MenuSection(header: "Boards", actions: [])
        
        section.actions.append(
            MenuAction(
                iconName: "plus",
                label: "Create New Board",
            ) { _ in
                creatingNewBoard = true
            }
        )
        
        for board in boards {
            section.actions.append(
                MenuAction(
                    iconName: "folder.fill",
                    label: board.name,
                    contextMenu: ContextMenu(
                        options: .vertical,
                        sections: [
                            MenuSection(
                                header: "Cards - \(board.requiredCards.count)",
                                actions: [
                                    MenuAction(iconName: "pencil", label: "Rename") { _ in
                                        boardEditing = board
                                        showingBoardEditor = true
                                    },
                                    MenuAction(iconName: "trash", label: "Delete", foregroundColor: .red) { _ in
                                        dataContainer.context.delete(board)
                                        try? dataContainer.context.save()
                                    }
                                ]
                            )
                        ]
                    )
                ) { _ in
                    currentSection = .boards
                    currentBoard = board
                }
            )
        }
        return section
    }
    
    private func createTagSection() -> MenuSection {
        var section = MenuSection(header: "Tags", actions: [
            MenuAction(iconName: "plus", label: "Create New Tag") { _ in
                creatingNewTag = true
            }
        ])
        
        for tag in tags {
            section.actions.append(
                MenuAction(
                    iconName: tag.icon,
                    label: tag.tagName,
                    foregroundColor: tag.color
                ) { _ in
                    // Show Tag Editor
                    tagEditing = tag
                    showingTagEditor = true
                }
            )
        }
        
        return section
    }
}

#Preview {
    iPadHomeScreen()
        .sampleDataContainer()
}
