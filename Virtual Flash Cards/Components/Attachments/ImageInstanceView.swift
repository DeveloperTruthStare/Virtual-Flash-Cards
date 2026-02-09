//
//  ImageInstanceView.swift
//  Virtual Flash Cards
//
//  Created by Miles  on 1/20/26.
//

import SwiftUI
import PhotosUI

struct ImageInstanceView: View {
    var imageInstance: AttachmentInstance
    @State private var newImage: PhotosPickerItem?
    @State private var dragOffset: CGSize = .zero
    var onDragFinished: (CGSize) -> Void
    
    var body: some View {
        ZStack(alignment: .top) {
            photoPicker
                .clipShape(RoundedRectangle(cornerRadius: 20))
                .offset(x: dragOffset.width, y: dragOffset.height)
            
            DragHandle(dragOffset: $dragOffset, onFinishDragging: onDragFinished) {
                Text("")
            }
        }
        .frame(width: 500, height: 300)
    }
    
    private var photoPicker: some View {
        PhotosPicker(selection: $newImage) {
            Group {
                if let uiImage = imageInstance.requiredAttachment.image {
                    Image(uiImage: uiImage)
                        .resizable()
                        .scaledToFit()
                } else {
                    Image(systemName: "photo.badge.plus.fill")
                        .font(.largeTitle)
                        .frame(height: 250)
                        .frame(maxWidth: .infinity)
                        .background(Color(white: 0.4, opacity: 0.32))
                }
            }
        }
        .onChange(of: newImage) {
            guard let newImage else { return }
            Task {
                imageInstance.requiredAttachment.attachmentData = try await newImage.loadTransferable(type: Data.self)
            }
        }
    }
}

extension ImageInstanceView {
    static func Preview() -> some View {
        ImageInstanceView(imageInstance: AttachmentInstance.ImagePreview, onDragFinished: { _ in })
            .position(x: 0)
    }
}


#Preview {
    ImageInstanceView(imageInstance: AttachmentInstance.ImagePreview, onDragFinished: { delta in
        
    })
}
