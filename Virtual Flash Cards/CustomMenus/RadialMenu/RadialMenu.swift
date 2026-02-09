//
//  RadialMenu.swift
//  Virtual Flash Cards
//
//  Created by Miles  on 1/14/26.
//

import SwiftUI

struct RadialMenu: View {
    // MARK: Parameters
    private var alignment: RadialMenuAlignment = .bottomLeading
    private let actions: [MenuAction]
    
    private let mainIcon: String
    private let outerRadius: CGFloat
    private let mainIconSmallRadius: CGFloat
    private let mainIconLargeRadius: CGFloat
    private let mainIconBackground: Color
    private let spacing: CGFloat
    
    init(
        alignment: RadialMenuAlignment,
        actions: [MenuAction],
        mainIcon: String = "plus",
        outerRadius: CGFloat = 150,
        mainIconBackground: Color = .blue,
        mainIconSmallRadius: CGFloat = -1,
        spacing: CGFloat = 10
    ) {
        self.alignment = alignment
        self.actions = actions
        self.mainIcon = mainIcon
        self.outerRadius = outerRadius
        self.mainIconBackground = mainIconBackground
        self.spacing = spacing
        
        if mainIconSmallRadius == -1 {
            self.mainIconSmallRadius = outerRadius * 0.25
            self.mainIconLargeRadius = outerRadius * 0.35
        } else {
            self.mainIconSmallRadius = mainIconSmallRadius
            self.mainIconLargeRadius = mainIconSmallRadius * 1.25
        }
    }
        
    // MARK: Internal State Variables
    @State private var isActive = false
    @State private var dragLocation: CGPoint = .zero
    @State private var showActionPreview = false
    @State private var hoveredIndex: Int? = nil
    
    @State private var menuFrame: CGRect = .zero
    
    private var mainIconRadius: CGFloat {
        isActive ? mainIconLargeRadius : mainIconSmallRadius
    }

    
    var mainButton: some View {
        // MARK: Main Button
        return Circle()
            .fill(self.mainIconBackground)
            .frame(width: mainIconRadius*2, height: mainIconRadius*2)
            .overlay(
                ZStack {
                    // MARK: Background
                    if isActive {
                        Circle()
                            .fill(.gray.opacity(0.25))
                            .frame(width: outerRadius*2, height: outerRadius*2)
                    }
                    
                    // MARK: Icon
                    Image(systemName: mainIcon)
                        .rotationEffect(.degrees(isActive ? 45 : 0))
                        .foregroundColor(.white)
                    
                    // MARK: Preview
                    if showActionPreview && actions[hoveredIndex!].preview != nil {
                        actions[hoveredIndex!].preview!
                            .position(x: dragLocation.x, y: dragLocation.y)
                    }
                }
            )
            .gesture(dragGesture)
    }
    
    var body: some View {
        VStack {
            if alignment.isBottom { Spacer() }

            HStack {
                if alignment.isTrailing { Spacer() }

                content
                    .background(
                        GeometryReader { geo in
                            Color.clear
                                .onAppear {
                                    menuFrame = geo.frame(in: .named("BoardSpace"))
                                }
                                .onChange(of: geo.frame(in: .named("BoardSpace"))) { _, newValue in
                                    menuFrame = newValue
                                }
                        }
                    )

                if alignment.isLeading { Spacer() }
            }

            if alignment.isTop { Spacer() }
        }
    }
    
    var content: some View {
        ZStack {
            mainButton
            
            // MARK: Action Buttons
            let n = max(actions.count - 1, 1)
            let dTheta = 2 * CGFloat.pi / CGFloat(4 * n)
            let s = sin(dTheta / 2)
            let innerRadius = (outerRadius * (s) / (1 + s)) - spacing
            let distanceFromCenter = outerRadius - innerRadius
            
            ForEach(actions.indices, id: \.self) { index in
                let theta: CGFloat = dTheta * CGFloat(index) + alignment.startingAngle
                
                let progress = isActive ? 1.0 : 0.0
                let r = distanceFromCenter * progress
                
                Image(systemName: actions[index].iconName)
                    .frame(width: innerRadius*2, height: innerRadius*2)
                    .background(Circle().fill(hoveredIndex == index ? Color.blue : Color.black.opacity(0.5)))
                    .scaleEffect(progress)
                    .opacity(progress)
                    .offset(x: cos(Double(theta)) * r, y: -(sin(Double(theta)) * r))
            }
        }
    }
    
    var dragGesture: some Gesture {
        DragGesture(minimumDistance: 0)
            .onChanged { value in
                if !isActive {
                    withAnimation(.spring(response: 0.5, dampingFraction: 0.75)) {
                        isActive = true
                    }
                }
                dragLocation = value.location
                hitTest(location: value.location)
            }
            .onEnded { value in
                let local = value.location

                let boardPoint = CGPoint(
                    x: menuFrame.minX + local.x,
                    y: menuFrame.minY + local.y
                )

                if let hoveredIndex {
                    actions[hoveredIndex].action?(boardPoint)
                }
                withAnimation(.spring(response: 1, dampingFraction: 0.75)) {
                    isActive = false
                }
                hoveredIndex = nil
                showActionPreview = false
                dragLocation = .zero
            }
    }
    
    private func angle(for index: Int) -> CGFloat {
        let step = (alignment.endingAngle - alignment.startingAngle) / CGFloat(actions.count)
        return (alignment.startingAngle + step * CGFloat(index)) * CGFloat.pi
    }
        
    private func hitTest(location: CGPoint) {
        let center = CGPoint(x: mainIconLargeRadius, y: mainIconLargeRadius)
        let dx = location.x - center.x
        let dy = -(location.y - center.y)
        let distance = hypot(dx, dy)

        if distance >= outerRadius && hoveredIndex != nil {
            showActionPreview = true
            return
        } else {
            showActionPreview = false
        }
        
        if distance < mainIconLargeRadius {
            showActionPreview = false
            hoveredIndex = nil
            return
        }
        
        let angle = atan2(dy, dx)
        let normalized = angle < 0 ? angle + 2 * .pi : angle

        let step = (alignment.endingAngle - alignment.startingAngle) / CGFloat(actions.count)

        let index = Int((normalized - alignment.startingAngle) / step)
        hoveredIndex = actions.indices.contains(index) ? index : nil
    }
}

#Preview {
    ZStack(alignment: .center) {
        RoundedRectangle(cornerRadius: 20)
            .fill(.thinMaterial)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        
        RadialMenu(alignment: .bottomLeading, actions: [
            MenuAction(iconName: "pencil", label: "New Card"),
            MenuAction(iconName: "star", label: "Add Existing Card"),
            MenuAction(iconName: "folder", label: "New Board"),
            MenuAction(iconName: "folder", label: "Save Board"),
        ], outerRadius: 100)
    }
    .frame(maxWidth: .infinity, maxHeight: .infinity)
}

