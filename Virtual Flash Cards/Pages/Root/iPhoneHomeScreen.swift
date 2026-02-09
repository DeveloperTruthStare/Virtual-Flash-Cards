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
    @State var filteredCards: [FlashCard] = []
    @State var selectedBoard: BoardFilter = .all
    @State var toolPicker = PKToolPicker()
    
    var body: some View {
        VStack {
            Text("iPhone Home Screen")
            BoardPicker(selectedFilter: $selectedBoard) { newCards in
                filteredCards = newCards
            }
            ScrollView {
                LazyVStack {
                    ForEach(filteredCards) { card in
                        ScaledFlashCardView(flashCard: .constant(card), toolPicker: $toolPicker)
                            .clipShape(RoundedRectangle(cornerRadius: 15))
                            .padding(5)
                            .background(.blue)
                            .clipShape(RoundedRectangle(cornerRadius: 10))
                    }
                }
                .padding()
                .frame(maxWidth: .infinity)
            }
        }
    }
}

#Preview {
    iPhoneHomeScreen()
        .environment(DataContainer())
}
