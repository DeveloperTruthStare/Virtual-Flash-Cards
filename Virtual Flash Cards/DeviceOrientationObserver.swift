//
//  DeviceOrientationObserver.swift
//  Virtual Flash Cards
//
//  Created by Miles  on 1/24/26.
//


import SwiftUI
internal import Combine

final class DeviceOrientationObserver: ObservableObject {
    @Published var angle: Angle = .degrees(0)
    
    init() {
        NotificationCenter.default.addObserver(
            forName: UIDevice.orientationDidChangeNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            self?.updateAngle()
        }
        self.updateAngle()
    }
    
    private func updateAngle() {
        switch UIDevice.current.orientation {
        case .portrait, .faceUp, .faceDown, .unknown:
            angle = .degrees(0)
        case .landscapeLeft:
            angle = .degrees(-90)
        case .landscapeRight:
            angle = .degrees(90)
        case .portraitUpsideDown:
            angle = .degrees(180)
        @unknown default:
            angle = .degrees(0)
        }
        print("Updated angle to \(angle)")
    }
}
