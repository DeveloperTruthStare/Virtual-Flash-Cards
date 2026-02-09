//
//  MyColorPicker.swift
//  Virtual Flash Cards
//
//  Created by Miles  on 1/24/26.
//


import SwiftUI
import SwiftData
import PencilKit

struct MyColorPicker: View {
    @Binding var sections: [ColorSection]
    @Binding var selectedColors: [UIColor]
    @State var expanded = false
    
    var body: some View {
        VStack(alignment: .leading) {
            Button("\(selectedColors.count) Colors Selected") {
                expanded.toggle()
            }
            .buttonStyle(.glass)
            .popover(isPresented: $expanded, attachmentAnchor: .rect(.bounds), arrowEdge: .top) {
                VStack {
                    Button("No Selection") {
                        selectedColors = []
                    }
                    
                    ForEach(Array(sections.enumerated()), id: \.offset) { index, section in
                        VStack(alignment: .leading, spacing: 8) {
                            Text(section.sectionName)
                                .font(.subheadline)
                                .padding([.trailing], 20)
                            ForEach(Array(section.colors.enumerated()), id: \.offset) { _, color in
                                let isSelected = selectedColors.contains(where: { $0 === color })
                                Button {
                                    if let existingIndex = selectedColors.firstIndex(where: { $0 === color }) {
                                        selectedColors.remove(at: existingIndex)
                                    } else {
                                        selectedColors.append(color)
                                    }
                                } label: {
                                    HStack {
                                        if isSelected {
                                            Image(systemName: "checkmark")
                                        }
                                        
                                        RoundedRectangle(cornerRadius: 8)
                                            .fill(Color(color))
                                            .padding(.horizontal, 10)
                                            .frame(height: 20)
                                    }
                                }
                            }
                            if section.colors.isEmpty {
                                Text("None")
                                    .font(.footnote)
                            }
                            Divider()
                        }
                    }
                }
                .padding(32)
                .background(.ultraThinMaterial) // glass effect
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                .presentationCompactAdaptation(.popover) // better on iPhone in landscape
            }
        }
    }
}