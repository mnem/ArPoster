//
//  ContentView.swift
//  ArPoster
//
//  Created by David Wagner on 05/01/2026.
//

import SwiftUI
import RealityKit

/// Main view for the AR Poster application
/// Displays an AR view with controls for placing images on walls
struct ContentView: View {
    /// View model managing the AR poster state and logic
    @StateObject private var viewModel = ARPosterViewModel()
    
    var body: some View {
        ZStack {
            // AR View displaying the camera feed and posters
            ARViewContainer(viewModel: viewModel)
                .edgesIgnoringSafeArea(.all)
            
            // Control panel overlay
            ControlPanelView(viewModel: viewModel)
        }
        .sheet(isPresented: $viewModel.showingImagePicker) {
            ImagePicker(isPresented: $viewModel.showingImagePicker) { image in
                viewModel.didSelectImage(image)
            }
        }
        .sheet(isPresented: $viewModel.showingPosterSettings) {
            PosterSettingsView(viewModel: viewModel)
        }
        .onAppear {
            viewModel.startARSession()
        }
        .onDisappear {
            viewModel.pauseARSession()
        }
    }
}

#Preview {
    ContentView()
}
