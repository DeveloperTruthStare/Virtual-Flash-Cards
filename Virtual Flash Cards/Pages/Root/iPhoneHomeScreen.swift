//
//  iPhoneHomeScreen.swift
//  Virtual Flash Cards
//
//  Created by Miles  on 1/16/26.
//

import SwiftUI
import SwiftData
import PencilKit


struct iPhoneHomeScreen: View {
    @State private var toolPicker = PKToolPicker()
    var body: some View {
        NavigationStack {
            NavigationLink(destination: iPhoneAllCardView()) {
                Text("All Cards")
                    .padding()
            }
            NavigationLink(destination: iPhoneReviewPage(toolPicker: $toolPicker)) {
                Text("Review")
                    .padding()
            }
        }
    }
}

#Preview {
    iPhoneHomeScreen()
        .sampleDataContainer()
}



