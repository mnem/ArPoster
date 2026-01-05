//
//  ControlPanelView.swift
//  ArPoster
//
//  Created by David Wagner on 05/01/2026.
//

import SwiftUI

/// The control panel overlay for managing AR poster operations
struct ControlPanelView: View {
    @ObservedObject var viewModel: ARPosterViewModel
    
    var body: some View {
        VStack {
            // Status message at top
            statusBar
            
            Spacer()
            
            // Main controls at bottom
            VStack(spacing: 16) {
                // Image preview if selected
                if let image = viewModel.selectedImage {
                    imagePreview(image)
                }
                
                // Control buttons
                controlButtons
            }
            .padding()
            .background(.ultraThinMaterial)
            .clipShape(RoundedRectangle(cornerRadius: 20))
            .padding()
        }
    }
    
    // MARK: - Subviews
    
    /// Status bar showing current state
    private var statusBar: some View {
        Text(viewModel.statusMessage)
            .font(.subheadline)
            .foregroundColor(.white)
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .background(.ultraThinMaterial)
            .clipShape(Capsule())
            .padding(.top, 50)
    }
    
    /// Preview of the selected image
    /// - Parameter image: The image to preview
    private func imagePreview(_ image: UIImage) -> some View {
        HStack {
            Image(uiImage: image)
                .resizable()
                .scaledToFill()
                .frame(width: 60, height: 60)
                .clipShape(RoundedRectangle(cornerRadius: 8))
            
            VStack(alignment: .leading) {
                Text("Selected Image")
                    .font(.caption)
                    .foregroundColor(.secondary)
                Text("\(Int(viewModel.nextPosterSize.x * 100)) × \(Int(viewModel.nextPosterSize.y * 100)) cm")
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            Button(action: { viewModel.selectedImage = nil }) {
                Image(systemName: "xmark.circle.fill")
                    .foregroundColor(.secondary)
            }
        }
        .padding()
        .background(Color(.systemBackground).opacity(0.5))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
    
    /// Main control buttons
    private var controlButtons: some View {
        VStack(spacing: 12) {
            HStack(spacing: 12) {
                // Select Image button
                Button(action: { viewModel.openImagePicker() }) {
                    Label("Select Image", systemImage: "photo.on.rectangle")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                
                // Settings button
                Button(action: { viewModel.openPosterSettings() }) {
                    Image(systemName: "slider.horizontal.3")
                }
                .buttonStyle(.bordered)
            }
            
            HStack(spacing: 12) {
                // Mode toggle
                Button(action: toggleMode) {
                    Label(
                        viewModel.interactionMode == .placement ? "Place Mode" : "Select Mode",
                        systemImage: viewModel.interactionMode == .placement ? "plus.viewfinder" : "hand.tap"
                    )
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
                
                // Clear all button
                Button(action: { viewModel.clearAllPosters() }) {
                    Image(systemName: "trash")
                }
                .buttonStyle(.bordered)
                .tint(.red)
                .disabled(viewModel.posters.isEmpty)
            }
            
            // Delete selected poster (only shown in selection mode)
            if viewModel.interactionMode == .selection, viewModel.selectedPoster != nil {
                Button(action: { viewModel.deleteSelectedPoster() }) {
                    Label("Delete Selected Poster", systemImage: "trash.fill")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .tint(.red)
            }
        }
    }
    
    // MARK: - Actions
    
    /// Toggles between placement and selection modes
    private func toggleMode() {
        viewModel.interactionMode = viewModel.interactionMode == .placement ? .selection : .placement
    }
}

#Preview {
    ZStack {
        Color.black.ignoresSafeArea()
        ControlPanelView(viewModel: ARPosterViewModel())
    }
}
