//
//  TagPicker.swift
//  Virtual Flash Cards
//
//  Created by Miles  on 1/21/26.
//

import SwiftUI
import SwiftData

struct TagPicker: View {
    @Binding var selectedTag: TagFilter
    @Query(sort: \Tag.dateCreated) var tags: [Tag]
    var showAllOption: Bool = false
    
    var body: some View {
        Picker("Tag Picker", selection: $selectedTag) {
            if showAllOption {
                Text("No Filter").tag(TagFilter.all)
            }
            Text("No Tags").tag(TagFilter.none)
            ForEach(tags) { tag in
                Text(tag.tagName).tag(TagFilter.tag(tag))
            }
        }
        .pickerStyle(.menu)
    }
}
