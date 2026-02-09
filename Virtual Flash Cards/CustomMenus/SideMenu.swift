//
//  ControlPanel.swift
//  Virtual Flash Cards
//
//  Created by Miles  on 1/13/26.
//

import SwiftUI
import SwiftData

enum SideMenuAlignment {
    case leading
    case trailing
}

struct SideMenu: View {
    var alignment: SideMenuAlignment = .leading
    var menuSections: [MenuSection]
    
    @State private var showingSidePanel = false
    private let panelWidth: CGFloat = 260

    var body: some View {
        // Morphing panel container (header + optional body)
        VStack(alignment: .leading, spacing: 0) {
            // Header row (always visible)
            Button(action: { withAnimation(.spring(response: 0.28, dampingFraction: 0.9)) { showingSidePanel.toggle() } }) {
                HStack(spacing: 8) {
                    Image(systemName: "sidebar.leading")
                        .imageScale(.medium)
                        .foregroundStyle(.primary)
                    Text("Notes")
                        .font(.subheadline)
                        .foregroundStyle(.primary.opacity(0.9))
                        .lineLimit(1)
                        .frame(maxWidth: .infinity)
                        .multilineTextAlignment(.leading)
                                            
                    Image(systemName: showingSidePanel ? "chevron.left" : "chevron.right")
                        .imageScale(.medium)
                        .font(.system(size: 13, weight: .semibold))
                        .padding(6)
                        .background(
                            RoundedRectangle(cornerRadius: 8, style: .continuous)
                                .fill(Color.primary.opacity(0.06))
                        )
                        .contentShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                }
                .contentShape(Rectangle())
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 8)
            .buttonStyle(.plain)
            .background(.brown)
            .help(showingSidePanel ? "Hide" : "Show")

            // Body (only when expanded)
            if showingSidePanel {
                Divider()
                    .overlay(Color.primary.opacity(0.08))
                    .transition(.opacity)
                ScrollView {
                    VStack {
                        ForEach(menuSections.indices, id: \.self) { index in
                            Text(menuSections[index].header)
                            
                            ForEach(menuSections[index].actions.indices, id: \.self) { actionIndex in
                                Button {
                                    menuSections[index].actions[actionIndex].action?(.zero)
                                    showingSidePanel = false
                                } label: {
                                    HStack {
                                        Image(systemName: menuSections[index].actions[actionIndex].iconName)
                                        Text(menuSections[index].actions[actionIndex].label)
                                        Spacer()
                                    }
                                }
                                .padding()
                                .background(.ultraThinMaterial)
                                .clipShape(RoundedRectangle(cornerRadius: 16))
                                .padding(.horizontal)
                            
                            }
                            
                        }
                    }
                    .padding(.vertical)
                }
                .frame(width: panelWidth)
                .transition(.asymmetric(
                    insertion: .move(edge: .leading).combined(with: .opacity),
                    removal: .move(edge: .leading).combined(with: .opacity)
                ))
            }
        }
        .frame(width: panelWidth) // compact width when collapsed
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .stroke(Color.primary.opacity(0.08), lineWidth: 1)
        )
        .shadow(color: .black.opacity(0.10), radius: 10, x: 0, y: 6)
        .padding(.leading, 8)
        .zIndex(3)
        .animation(.easeInOut(duration: 0.2), value: showingSidePanel)
    }
    
    var sidebarToggleButton: some View {
        Button(action: { withAnimation(.easeInOut(duration: 0.2)) { showingSidePanel.toggle() } }) {
            HStack(spacing: 6) {
                Image(systemName: "sidebar.leading")
                    .imageScale(.medium)
                Text("Controls")
                    .font(.subheadline)
                    .lineLimit(1)
                    .opacity(0.9)
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(
                Group {
                    if showingSidePanel {
                        RoundedRectangle(cornerRadius: 8, style: .continuous)
                            .fill(Color.accentColor.opacity(0.15))
                    } else {
                        Color.clear
                    }
                }
            )
            .contentShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
        }
        .buttonStyle(.plain)
        .help(showingSidePanel ? "Hide Controls" : "Show Controls")
    }
}

#Preview {
    ContentView()
        .environment(DataContainer())
}
