import SwiftUI
import SwiftData

struct SideMenuItem: View {
    var menuAction: MenuAction
    @State private var showingDeleteMenu: Bool = false
    
    var body: some View {
        let longPress = LongPressGesture(minimumDuration: 0.5)
            .onEnded { _ in
                print("Long Press Detected")
                guard menuAction.contextMenu != nil else { return }
                showingDeleteMenu = true
            }
        Button {
            menuAction.action?(.zero)
        } label: {
            HStack {
                Image(systemName: menuAction.iconName)
                Text(menuAction.label)
                    .foregroundColor(menuAction.foregroundColor)
                Spacer()
            }
        }
        .padding()
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .padding(.horizontal)
        .simultaneousGesture(longPress)
        .popover(isPresented: $showingDeleteMenu, attachmentAnchor: .rect(.bounds), arrowEdge: .leading) {
            HStack {
                if let sections = menuAction.contextMenu {
                    ForEach(sections.indices, id: \.self) { index in
                        Text(sections[index].header)
                        ForEach(sections[index].actions.indices, id: \.self) { itemIdx in
                            SideMenuItem(menuAction: sections[index].actions[itemIdx])
                        }
                    }
                }
            }
            .padding()
        }
    }
}