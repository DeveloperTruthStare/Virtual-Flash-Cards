//
//  CreateNewBoardView.swift
//  Virtual Flash Cards
//
//  Created by Miles  on 1/21/26.
//


import SwiftUI

struct CreateNewBoardView: View {
    @Environment(\.dismiss) private var dismiss
    var onBoardCreated: (Board) -> Void

    // MARK: Creating New Board
    @State private var newBoardName: String = ""

    var body: some View {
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
                    dismiss()
                }
                Button("Create") {
                    let name = newBoardName.trimmingCharacters(in: .whitespacesAndNewlines)
                    if !name.isEmpty {
                        let board = Board(name: name)
                        onBoardCreated(board)
                        dismiss()
                    }
                }
                .buttonStyle(.borderedProminent)
                .disabled(newBoardName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }
        }
        .padding()
        .presentationDetents([.fraction(0.25)])
    }
}
