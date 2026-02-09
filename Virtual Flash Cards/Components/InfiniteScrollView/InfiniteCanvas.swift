//
//  InfiniteCanvas.swift
//  Virtual Flash Cards
//
//  Created by Miles  on 1/18/26.
//

import SwiftUI

struct InfiniteCanvas<Content: View>: UIViewRepresentable {
    let coordinator: InfiniteCanvasCoordinator
    let content: Content

    init(coordinator: InfiniteCanvasCoordinator, @ViewBuilder content: () -> Content) {
        self.coordinator = coordinator
        self.content = content()
    }

    func makeCoordinator() -> InfiniteCanvasCoordinator {
        return coordinator
    }
    
    func makeUIView(context: Context) -> UIScrollView {
        let scrollView = UIScrollView()

        scrollView.bounces = true
        scrollView.alwaysBounceVertical = true
        scrollView.alwaysBounceHorizontal = true

        scrollView.minimumZoomScale = 0.1
        scrollView.maximumZoomScale = 4.0
        
        coordinator.scrollView = scrollView
        scrollView.delegate = context.coordinator

        let hosting = context.coordinator.hostingController
        hosting.view.translatesAutoresizingMaskIntoConstraints = false

        scrollView.addSubview(hosting.view)

        NSLayoutConstraint.activate([
            hosting.view.leadingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.leadingAnchor),
            hosting.view.trailingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.trailingAnchor),
            hosting.view.topAnchor.constraint(equalTo: scrollView.contentLayoutGuide.topAnchor),
            hosting.view.bottomAnchor.constraint(equalTo: scrollView.contentLayoutGuide.bottomAnchor),

            hosting.view.widthAnchor.constraint(equalToConstant: 100_000),
            hosting.view.heightAnchor.constraint(equalToConstant: 100_000)
        ])

        scrollView.contentOffset = CGPoint(x: 0, y: 0)

        return scrollView
    }

    func updateUIView(_ uiView: UIScrollView, context: Context) {
        context.coordinator.hostingController.rootView = content
        coordinator.scrollView = uiView
    }

    func makeCoordinator() -> Coordinator {
        return Coordinator(content: self.content)
    }
    
    final class Coordinator: NSObject, UIScrollViewDelegate {
        let hostingController: UIHostingController<Content>
        
        init(content: Content) {
            hostingController = UIHostingController(rootView: content)
            hostingController.view.backgroundColor = .clear
        }
        
        func viewForZooming(in scrollView: UIScrollView) -> UIView? {
            hostingController.view
        }
    }
}

final class InfiniteCanvasCoordinator: NSObject, UIScrollViewDelegate {
    weak var scrollView: UIScrollView?
    
    override init() {
        super.init()
    }
    
    func screenToWorld(_ point: CGPoint) -> CGPoint {
        guard let scrollView else {
            print("No Scroll View in Coordinator")
            return .zero
        }
        
        return CGPoint(
                x: (scrollView.contentOffset.x + point.x) / scrollView.zoomScale,
                y: (scrollView.contentOffset.y + point.y) / scrollView.zoomScale
            )
    }
}
