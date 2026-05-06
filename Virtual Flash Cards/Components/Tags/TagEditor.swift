//
//  CreateNewTagView.swift
//  Virtual Flash Cards
//
//  Created by Miles  on 1/21/26.
//


import SwiftUI
import SwiftData

struct TagEditor: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(TagStore.self) private var tagStore: TagStore
    
    @State private var showingDeleteConfirmation = false

    var state: TagEditingState = .new
    var onTagCreated: ((Tag) -> Void)?
    
    // MARK: Creating New Tag
    @State private var newTagName: String = ""
    @State private var newTagColor: Color = .blue
    @State private var newTagIcon: String = "pencil"
    
    
    var body: some View {
        NavigationStack {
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
                                _ = tagStore.create(name: name, color: newTagColor)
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
            .toolbar {
                switch state {
                case .new:
                    ToolbarItem(placement: .topBarLeading) {
                        Button {
                            dismiss()
                        } label: {
                            Image(systemName: "xmark")
                        }
                    }
                case .edit(let tag):
                    ToolbarItem(placement: .destructiveAction) {
                        Button {
                            showingDeleteConfirmation = true
                        } label: {
                            Image(systemName: "trash")
                        }
                        .confirmationDialog("Delete Tag", isPresented: $showingDeleteConfirmation) {
                            Button("Delete", role: .destructive) {
                                tagStore.delete(id: tag.id)
                                dismiss()
                            }
                        } message: {
                            Text("This will permanently delete the tag. This action cannot be reversed")
                        }
                    }
                }
            }
        }
    }
}

#Preview {
    ZStack {
        
    }
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .background(.blue)
    .sheet(isPresented: .constant(true)) {
        TagEditor(state: .edit(Tag(tagName: "Test Tag", color: Color.red)))
            .sampleDataContainer()
    }
}
