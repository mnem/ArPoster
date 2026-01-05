//
//  ImagePicker.swift
//  ArPoster
//
//  Created by David Wagner on 05/01/2026.
//

import SwiftUI
import PhotosUI

/// A SwiftUI wrapper for selecting images from the photo library
struct ImagePicker: UIViewControllerRepresentable {
    /// Binding to control the presentation
    @Binding var isPresented: Bool
    
    /// Callback when an image is selected
    var onImageSelected: (UIImage) -> Void
    
    func makeUIViewController(context: Context) -> PHPickerViewController {
        var configuration = PHPickerConfiguration()
        configuration.filter = .images
        configuration.selectionLimit = 1
        
        let picker = PHPickerViewController(configuration: configuration)
        picker.delegate = context.coordinator
        return picker
    }
    
    func updateUIViewController(_ uiViewController: PHPickerViewController, context: Context) {
        // No updates needed
    }
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    class Coordinator: NSObject, PHPickerViewControllerDelegate {
        let parent: ImagePicker
        
        init(_ parent: ImagePicker) {
            self.parent = parent
        }
        
        func picker(_ picker: PHPickerViewController, didFinishPicking results: [PHPickerResult]) {
            parent.isPresented = false
            
            guard let provider = results.first?.itemProvider,
                  provider.canLoadObject(ofClass: UIImage.self) else {
                return
            }
            
            provider.loadObject(ofClass: UIImage.self) { [weak self] image, error in
                guard let self = self,
                      let image = image as? UIImage else {
                    return
                }
                
                DispatchQueue.main.async {
                    self.parent.onImageSelected(image)
                }
            }
        }
    }
}
