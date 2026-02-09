import SwiftUI
import SwiftData
import PencilKit

struct CreateNewTagView: View {
    @Environment(\.dismiss) private var dismiss
    
    var onTagCreated: (Tag) -> Void
    
    // MARK: Creating New Tag
    @State private var newTagName: String = ""
    @State private var newTagColor: Color = .blue
    @State private var newTagIcon: String = "pencil"

    
    var body: some View {
        VStack(spacing: 16) {
            Text("Create New Tag")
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
                
                Button("Create") {
                    let name = newTagName.trimmingCharacters(in: .whitespacesAndNewlines)
                    if !name.isEmpty {
                        let tag = Tag(tagName: name, color: newTagColor)
                        onTagCreated(tag)
                        newTagName = ""
                        dismiss()
                    }
                }
                .buttonStyle(.borderedProminent)
                .padding(.horizontal)
                .disabled(newTagName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }
        }
    }
}