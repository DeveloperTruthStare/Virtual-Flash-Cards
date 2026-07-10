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
    @Environment(BoardStore.self) private var boardStore: BoardStore
    @Query(sort: \Board.name) private var boards: [Board]
    @Query(sort: \Tag.tagName) private var tags: [Tag]
    @Query(sort: \FlashCardInstance.id) var flashCards: [FlashCardInstance]
    
    // MARK: Navigation State
    @State private var currentSection: Sections = .cards
    @State private var currentBoard: UUID = UUID()
    
    // MARK: Conditional Popup Windows
    @State private var creatingNewBoard = false
    @State private var showingBoardEditor = false
    @State private var boardEditing: Board? = nil
    @State private var newBoardName: String = ""
    
    @State private var creatingNewTag = false
    @State private var showingTagEditor = false
    @State private var tagEditing: Tag? = nil
    
    @State var toolPicker = PKToolPicker()
        
    var body: some View {
        ZStack(alignment: .top) {
            switch currentSection {
            case .boards:
                BoardView(boardID: $currentBoard, toolPicker: $toolPicker)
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
                CreateNewBoardView { newBoardName in
                    let newBoardUUID = boardStore.createBoard(name: newBoardName)
                    currentBoard = newBoardUUID
                    currentSection = .boards
                }
            }
            .sheet(isPresented: $creatingNewTag) {
                TagEditor(state: .new)
            }
            .sheet(isPresented: $showingTagEditor) {
                if let tag = tagEditing {
                    TagEditor(state: TagEditingState.edit(tag))
                }
            }
            .popover(isPresented: $showingBoardEditor) {
                if let board = boardEditing {
                    VStack {
                        Text("Editing \(board.name)")
                            .font(.title2)
                        TextField("Enter new name for \(board.name)", text: $newBoardName)
                        HStack {
                            Button("Cancel") {
                                newBoardName = ""
                                showingBoardEditor = false
                            }
                            Button("Save") {
                                board.name = newBoardName
                                showingBoardEditor = false
                            }
                            .disabled(newBoardName.isEmpty)
                        }
                    }
                    .padding(8)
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
                                        boardStore.deleteBoard(id: board.id)
                                    }
                                ]
                            )
                        ]
                    )
                ) { _ in
                    currentSection = .boards
                    currentBoard = board.id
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
