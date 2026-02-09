//
//  BoardView.swift
//  Virtual Flash Cards
//
//  Created by Miles  on 1/14/26.
//


import SwiftUI
import PencilKit
import SwiftData

struct BoardView: View {
    @Environment(DataContainer.self) private var dataContainer
    @Query(sort: \FlashCard.dateCreated) private var flashCards: [FlashCard]
    @Query(sort: \Tag.dateCreated) private var tags: [Tag]
    @State private var selectedTags: [Tag] = []
    
    private var computedTagSections: [PickerSection<Tag>] {
        var tagsInBoard: [Tag] = []
        
        var allTags = tags
        
        for card in board.requiredCards {
            for tag in card.requiredCard.requiredTags {
                if !tagsInBoard.contains(tag) {
                    tagsInBoard.append(tag)
                    allTags.removeAll { $0.id == tag.id }
                }
            }
        }
                
        return  [
            PickerSection<Tag>(name: "Tags In Board", options: tagsInBoard),
            PickerSection<Tag>(name: "All Tags", options: allTags)
        ]
    }
    
    @StateObject private var orientationObserver = DeviceOrientationObserver()
    
    // MARK: Conditional Popup Windows
    @State private var showingExistingCards = false
    @State private var creatingNewTag = false
    
    // MARK: Board Renaming
    @State private var isEditingBoardName = false
    @State private var tempBoardName = ""
    
    @Binding var board: Board
    
    @State private var selectedCardID: UUID? = nil
    @State private var topMostCard: Int = 1
    
    let coordinator = InfiniteCanvasCoordinator()
    @Binding var toolPicker: PKToolPicker
    
    var body: some View {
        ZStack {
            VStack {
                HStack {
                    Text(board.name)
                        .font(Font.largeTitle.bold())
                        .onTapGesture {
                            tempBoardName = board.name
                            isEditingBoardName = true
                        }
                                        
                    MultiPicker(sections: .constant(computedTagSections), selectedOptions: $selectedTags) { option in
                        Text(option.tagName)
                            .multilineTextAlignment(.leading)
                    }
                }
                
                InfiniteCanvas(coordinator: coordinator) {
                    ZStack {
                        ForEach(board.requiredCards) { card in
                            buildFlashCard(card: card)
                                .zIndex(card.zIndex)
                        }
                        
                        ForEach(board.requiredAttachments) { attachment in
                            switch attachment.requiredAttachment.attachmentType{
                            case .image:
                                buildImageAttachment(attachment: attachment)
                                    .zIndex(0)
                            default:
                                Text("Unsupported Attachment Type")
                            }
                        }
                    }
                    .coordinateSpace(.named("BoardSpace"))
                }
            }
            .background(.ultraThinMaterial)
            .popover(isPresented: $showingExistingCards, attachmentAnchor: .rect(.bounds), arrowEdge: .trailing) {
                // we need a reference to all cards that don't have an instance in this board
                VStack {
                    Text("Add an existing card to this board")
                    ScrollView {
                        LazyVStack(spacing: 16) {
                            ForEach(flashCards) { card in
                                if board.requiredCards.map({ $0.requiredCard }).contains(where: { $0.id == card.id }) {
                                    // board contains card
                                } else {
                                    FlashCardCanvas(flashCard: .constant(card), isFlipped: .constant(false), toolPicker: $toolPicker)
                                        .frame(width: 500, height: 300)
                                    Divider()
                                }
                            }
                        }
                    }
                }
                .frame(minWidth: 550)
                .padding(50)
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                .presentationCompactAdaptation(.popover) // better on iPhone in landscape
            }


            RadialMenu(
                alignment: .topTrailing,
                actions: createRadialMenuItems()
            )
            .padding()
            .sheet(isPresented: $creatingNewTag) {
                TagEditor { newTag in
                    dataContainer.context.insert(newTag)
                    try? dataContainer.context.save()
                }
            }
        }
        .sheet(isPresented: $isEditingBoardName) {
            VStack(spacing: 16) {
                Text("Update Board Name")
                    .font(.title2)
                    .bold()
                TextField("Board name", text: $tempBoardName)
                    .textFieldStyle(.roundedBorder)
                    .padding(.horizontal)
                HStack {
                    Button("Cancel") {
                        tempBoardName = ""
                        isEditingBoardName = false
                    }
                    Button("Save") {
                        let name = tempBoardName.trimmingCharacters(in: .whitespacesAndNewlines)
                        if !name.isEmpty {
                            board.name = name
                        }
                        isEditingBoardName = false
                    }
                    .buttonStyle(.borderedProminent)
                    .disabled(tempBoardName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
            .padding()
            .presentationDetents([.fraction(0.25)])
        }
    }
    
    @ViewBuilder
    func buildImageAttachment(attachment: AttachmentInstance) -> some View {
        ImageInstanceView(imageInstance: attachment) { delta in
            attachment.positionX = attachment.positionX + delta.width
            attachment.positionY = attachment.positionY + delta.height
        }
        .id(attachment.id)
        .frame(width: attachment.width, height: attachment.height)
        .position(x: attachment.positionX + (attachment.width / 2), y: attachment.positionY + (attachment.height / 2))
    }
    
    @ViewBuilder
    func buildFlashCard(card: FlashCardInstance) -> some View {
        FlashCardView(
            toolPicker: $toolPicker,
            flashCard: card,
            requestSelection: {
                selectedCardID = card.id
                topMostCard += 1
                card.zIndex = Double(topMostCard)
            }
        )
        .id(card.id)
        .frame(width: card.width, height: card.height)
        .position(x: card.positionX + (card.width / 2), y: card.positionY + (card.height / 2))
    }
    
    private func createRadialMenuItems() -> [MenuAction] {
        return [
            MenuAction(iconName: "star", label: "Add Existing Card") { _ in
                showingExistingCards = true
            },
            MenuAction(
                iconName: "pencil",
                label: "New Card",
                action: { screenPoint in
                    print("Screen Point: \(screenPoint)")
                    let worldPoint = coordinator.screenToWorld(screenPoint)
                    
                    let instance = Board.addNewFlashCard(to: board, position: CGPoint(x: worldPoint.x - 250, y: worldPoint.y - 130), in: dataContainer.context)
                    
                    for tag in selectedTags {
                        instance.requiredCard.addTag(tag)
                    }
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
                    let worldPoint = coordinator.screenToWorld(screenPoint)
                    
                    Board.addNewPhoto(to: board, position: CGPoint(x: worldPoint.x - 250, y: worldPoint.y - 75), in: dataContainer.context)
                }, preview: AnyView(
                    ImageInstanceView.Preview()
                        .offset(x: 250, y: 250)
                        .opacity(0.5)
                )
            )
        ]
    }
}

