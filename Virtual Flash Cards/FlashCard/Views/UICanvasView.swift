//
//  MyCanvas.swift
//  Virtual Flash Cards
//
//  Created by Miles  on 1/13/26.
//

import PencilKit
import SwiftUI

struct UICanvasView : UIViewRepresentable {
    var id = UUID()
    
    @Binding var drawing: PKDrawing
    @Binding var toolPicker: PKToolPicker
    
    func makeCoordinator() -> Coordinator { return Coordinator(self) }

    func makeUIView(context: Context) -> PKCanvasView {
        let view = PKCanvasView()
        let gestureRecognizer = UITapGestureRecognizer(
            target: context.coordinator,
            action: #selector(Coordinator.handleTap)
        )
        
        gestureRecognizer.numberOfTouchesRequired = 2
        view.addGestureRecognizer(gestureRecognizer)
        
        switch UIDevice.current.userInterfaceIdiom {
        case .pad:
            view.drawingPolicy = .pencilOnly
            view.tool = PKInkingTool(.pen, color: .black, width: 5)
            toolPicker.addObserver(view)
            toolPicker.setVisible(true, forFirstResponder: view)
            view.becomeFirstResponder()
        case .phone:
            view.drawingPolicy = .default
        default:
            print("Unsupported Device Type")
        }
        
        view.drawing = drawing
        view.delegate = context.coordinator
        

        return view
    }
    
    func updateUIView(_ canvasView: PKCanvasView, context: Context) {
        if canvasView.drawing != drawing {
            canvasView.drawing = drawing
        }
    }
    
    final class Coordinator: NSObject, PKCanvasViewDelegate {
        var parent: UICanvasView
        
        init(_ parent: UICanvasView) {
            self.parent = parent
        }
        
        func canvasViewDrawingDidChange(_ canvasView: PKCanvasView) {
            parent.drawing = canvasView.drawing
        }
        
        @objc func handleTap() {
            self.parent.drawing.strokes.removeLast()
        }
    }
}
