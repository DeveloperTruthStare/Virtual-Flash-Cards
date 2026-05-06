//
//  iPhoneHomeScreen.swift
//  Virtual Flash Cards
//
//  Created by Miles  on 1/16/26.
//

import SwiftUI
import SwiftData
import PencilKit
import AVFoundation


struct iPhoneHomeScreen: View {
    @State private var toolPicker = PKToolPicker()
    
    var isAuthorized: Bool {
        get async {
            let status = AVCaptureDevice.authorizationStatus(for: .video)
            
            var isAuthorized = status == .authorized
            
            if status == .notDetermined {
                isAuthorized = await AVCaptureDevice.requestAccess(for: .video)
            }
            
            return isAuthorized
        }
    }
    
    func setupCaptureSession() async {
        guard await isAuthorized else { return }
    }

    var body: some View {
        NavigationStack {
            List {
                NavigationLink(destination: iPhoneAllCardView()) {
                    Text("All Cards")
                        .padding()
                }
                NavigationLink(destination: iPhoneReviewPage(toolPicker: $toolPicker)) {
                    Text("Review")
                        .padding()
                }
                Button {
                    Task {
                        await setupCaptureSession()
                    }
                } label: {
                    Text("Setup Camera")
                }
            }
            .navigationTitle("Home")
        }
    }
}

#Preview {
    iPhoneHomeScreen()
        .sampleDataContainer()
}



