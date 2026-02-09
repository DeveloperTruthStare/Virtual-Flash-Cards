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
    
    @State private var currentSection: Sections = .cards
    
    @State var currentBoard: Board = Board(name: "Temporary")
    
    @State private var showingExistingCards = false
    
    @State private var creatingNewBoard = false
    @State private var newBoardName: String = ""
    
    @State private var scrollOffset: CGPoint = .zero
    
    let canvasCoordinator = InfiniteCanvasCoordinator()
    @State var toolPicker = PKToolPicker()
    
    var body: some View {
        ZStack(alignment: .top) {
            switch currentSection {
            case .boards:
                Group {
                    BoardView(board: $currentBoard, coordinator: canvasCoordinator, toolPicker: $toolPicker)
                    
                    RadialMenu(
                        alignment: .topTrailing,
                        actions: createRadialMenuItems()
                    )
                    .padding()
                }
            case .cards:
                AllCardsView(toolPicker: $toolPicker)
            case .review:
                ReviewPage(toolPicker: $toolPicker)
            }
        }
        .sheet(isPresented: $creatingNewBoard) {
            createNewBoardView
        }
        .overlay(alignment: .topLeading) {
            SideMenu(alignment: .leading, menuSections: [createReviewSection(), createCardSection(), createBoardSection()])
        }
    }
    
    var createNewBoardView: some View {
        VStack(spacing: 16) {
            Text("Create New Board")
                .font(.title2)
                .bold()
            TextField("Board name", text: $newBoardName)
                .textFieldStyle(.roundedBorder)
                .padding(.horizontal)
            HStack {
                Button("Cancel") {
                    newBoardName = ""
                    creatingNewBoard = false
                }
                Button("Create") {
                    let name = newBoardName.trimmingCharacters(in: .whitespacesAndNewlines)
                    if !name.isEmpty {
                        let board = Board(name: name)
                        dataContainer.context.insert(board)
                        try? dataContainer.context.save()
                        newBoardName = ""
                        creatingNewBoard = false
                        currentBoard = board
                        currentSection = .boards
                    }
                }
                .buttonStyle(.borderedProminent)
                .disabled(newBoardName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }
        }
        .padding()
        .presentationDetents([.fraction(0.25)])
    }
    
    private func createRadialMenuItems() -> [MenuAction] {
        return [
            MenuAction(iconName: "clipboard", label: "New Board") { _ in
                creatingNewBoard = true
            },
            MenuAction(iconName: "star", label: "Add Existing Card") { _ in
                showingExistingCards = true
            },
            MenuAction(
                iconName: "pencil",
                label: "New Card",
                action: { screenPoint in
                    let worldPoint = canvasCoordinator.screenToWorld(screenPoint)
                    
                    Board.addNewFlashCard(to: currentBoard, position: CGPoint(x: worldPoint.x - 250, y: worldPoint.y - 130), in: dataContainer.context)
                }, preview: AnyView(
                    FlashCardView.Preview()
                        .offset(x: 250, y: 250)
                        .opacity(0.5)
                )
            ),
            MenuAction(
                iconName: "photo",
                label: "Add an Image",
                action: { screenPoint in
                    let worldPoint = canvasCoordinator.screenToWorld(screenPoint)
                    
                    Board.addNewPhoto(to: currentBoard, position: CGPoint(x: worldPoint.x - 250, y: worldPoint.y - 75), in: dataContainer.context)
                }, preview: AnyView(
                    ImageInstanceView.Preview()
                        .offset(x: 250, y: 250)
                        .opacity(0.5)
                )
            )
        ]
    }
    
    func createReviewSection() -> MenuSection {
        return MenuSection(header: "Review", actions: [
            MenuAction(iconName: "graduationcap.fill", label: "All Random SRS") { _ in
                currentSection = .review
            }
        ])
    }
    
    func createCardSection() -> MenuSection {
        return MenuSection(header: "Cards", actions: [
            MenuAction(iconName: "clipboard", label: "View All Cards") { _ in
                currentSection = .cards
            }
        ])
    }
    
    func createBoardSection() -> MenuSection {
        var section = MenuSection(header: "Boards", actions: [])
        
        section.actions.append(
            MenuAction(iconName: "plus", label: "Create New Board") { _ in
                creatingNewBoard = true
            }
        )
        
        for board in boards {
            section.actions.append(
                MenuAction(iconName: "folder.fill", label: board.name) { _ in
                    currentSection = .boards
                    currentBoard = board
                }
            )
        }
        return section
    }
}


