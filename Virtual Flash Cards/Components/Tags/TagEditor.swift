//
//  CreateNewTagView.swift
//  Virtual Flash Cards
//
//  Created by Miles  on 1/21/26.
//


import SwiftUI

enum TagEditingState {
    case new
    case edit(Tag)
    
    var header: String {
        switch self {
        case .new: return "Create New Tag"
        case .edit(let tag): return "Editing \(tag.tagName)"
        }
    }
    
    var confirmText: String {
        switch self {
        case .new: return "Create"
        case .edit: return "Save"
        }
    }
}

struct TagEditor: View {
    @Environment(\.dismiss) private var dismiss
    
    var state: TagEditingState = .new
    var onTagCreated: ((Tag) -> Void)?
    
    // MARK: Creating New Tag
    @State private var newTagName: String = ""
    @State private var newTagColor: Color = .blue
    @State private var newTagIcon: String = "pencil"
    
    var body: some View {
        VStack(spacing: 16) {
            Text(state.header)
                .font(.title2)
                .bold()
            
            TextField("Tag Name", text: $newTagName)
                .textFieldStyle(.roundedBorder)
                .padding(.horizontal)
            
            ColorPicker(selection: $newTagColor) {
                Text("Tag Color")
            }
            .padding()
            
            HStack {
                Button("Cancel") {
                    newTagName = ""
                    dismiss()
                }
                .padding(.horizontal)
                
                Button(state.confirmText) {
                    let name = newTagName.trimmingCharacters(in: .whitespacesAndNewlines)
                    if !name.isEmpty {
                        switch self.state {
                        case .new:
                            let tag = Tag(tagName: name, color: newTagColor)
                            onTagCreated?(tag)
                        case .edit(let tag):
                            tag.tagName = name
                            tag.setColor(newTagColor)
                            tag.icon = newTagIcon
                        }
                        newTagName = ""
                        dismiss()
                    }
                }
                .buttonStyle(.borderedProminent)
                .padding(.horizontal)
                .disabled(newTagName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }
        }
        .onAppear {
            switch self.state {
            case .new: break
            case .edit(let tag):
                newTagName = tag.tagName
                newTagColor = tag.color
                newTagIcon = tag.icon
            }
        }
    }
}
