//
//  MyColorPicker.swift
//  Virtual Flash Cards
//
//  Created by Miles  on 1/24/26.
//


import SwiftUI
import SwiftData
import PencilKit


struct PickerSection<Option: Equatable>: Identifiable {
    let id = UUID()
    var name: String
    var options: [Option]
}

struct MultiPicker<Option: Equatable, SelectionView: View>: View {
    @Binding var sections: [PickerSection<Option>]
    @Binding var selectedOptions: [Option]
    @State var expanded = false
    @ViewBuilder var content: (Option) -> SelectionView
    
    var body: some View {
        VStack(alignment: .leading) {
            Button {
                expanded.toggle()
            } label: {
                if selectedOptions.count == 0 {
                    Text("None")
                } else if selectedOptions.count == 1 {
                    Text("One option selected")
                } else {
                    Text("\(selectedOptions.count) selected")
                }
            }
            .buttonStyle(.glass)
            .popover(isPresented: $expanded, attachmentAnchor: .rect(.bounds), arrowEdge: .top) {
                ScrollView {
                    VStack {
                        Button ("No Selection") {
                            selectedOptions = []
                        }
                        
                        ForEach(sections) { section in
                            VStack(alignment: .leading, spacing: 8) {
                                Text(section.name)
                                    .multilineTextAlignment(.leading)
                                    .font(.subheadline)
                                    .padding([.trailing], 20)
                                ForEach(section.options.indices, id: \.self) { optionIndex in
                                    let option = section.options[optionIndex]
                                    let isSelected = selectedOptions.contains(where: { $0 == option })
                                    Button {
                                        if let existingIndex = selectedOptions.firstIndex(of: option) {
                                            selectedOptions.remove(at: existingIndex)
                                        } else {
                                            selectedOptions.append(option)
                                        }
                                    } label: {
                                        HStack {
                                            if isSelected {
                                                Image(systemName: "checkmark")
                                            }
                                            
                                            content(option)
                                                .padding(.horizontal, 10)
                                                .frame(height: 20)
                                        }
                                    }
                                }
                            }
                        }
                    }
                    .padding(16)
                    .background(.ultraThinMaterial)
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                }
            }
        }
    }
}
