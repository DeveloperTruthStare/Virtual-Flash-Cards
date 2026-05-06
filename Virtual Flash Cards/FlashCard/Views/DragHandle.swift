//
//  DraggableView.swift
//  Virtual Flash Cards
//
//  Created by Miles  on 1/14/26.
//


import SwiftUI
import SwiftData


struct DraggableView: View {
    @Binding var offSet: CGSize
    
    var onStart: () -> Void?
    var onFinished: (CGSize) -> Void?
    var onDoubleTap: () -> Void?
    @State var onDrag: (CGPoint, CGSize) -> Void?
    
    var body: some View {
        ZStack(alignment: .center) {
            
        }
    }
}

struct DragHandle<Title: View>: View {
    @Binding var dragOffset: CGSize

    var onStartDragging: () -> Void = { }
    var onFinishDragging: (CGSize) -> Void = { _ in }
    var onDoubleTap: () -> Void = { }
    let title: (() -> Title)?

    @State var viewWidth: CGFloat = DEFAULT_WIDTH
    @State var viewHeight: CGFloat = DEFAULT_HEIGHT

    var body: some View {
        ZStack(alignment: .top) {
            
            // MARK: Drag Handle View
            RoundedRectangle(cornerRadius: 20)
                .fill(Color.blue)
                .frame(width: dragOffset == .zero ? 150 : viewWidth, height: dragOffset == .zero ? 25 : 40)
                .offset(x: dragOffset.width, y: dragOffset == .zero ? 5 : dragOffset.height)
                .animation(.easeInOut(duration: 0.25), value: dragOffset == .zero)
                .allowsHitTesting(false)
                .overlay(alignment: .top) {
                    if let title {
                        title()
                            .offset(x: dragOffset.width, y: dragOffset.height + 10)
                            .allowsHitTesting(false)
                    }
                }
            
            // MARK: Hit Test Region
            RoundedRectangle(cornerRadius: 20)
                .fill(Color.black.opacity(0.1))
                .frame(width: 200, height: 30)
                .onTapGesture(count: 2) {
                    onDoubleTap()
                }
                .gesture(dragGesture)
        }
    }
    
    private var dragGesture: some Gesture {
        DragGesture(minimumDistance: 0)
            .onChanged { value in
                if dragOffset == .zero {
                    onStartDragging()
                }
                dragOffset = value.translation
                
            }
            .onEnded { _ in
                // Apply translation to the main position
                onFinishDragging(dragOffset)
                dragOffset = .zero
            }
    }
}
