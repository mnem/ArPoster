//
//  ARPosterViewModel.swift
//  ArPoster
//
//  Created by David Wagner on 05/01/2026.
//

import Foundation
import SwiftUI
import ARKit
import RealityKit
import Combine

/// ViewModel managing the state and logic for AR poster placement
@MainActor
class ARPosterViewModel: ObservableObject {
    // MARK: - Published Properties
    
    /// Collection of all placed posters
    @Published private(set) var posters: [ARPoster] = []
    
    /// The currently selected image for placement
    @Published var selectedImage: UIImage?
    
    /// Whether the image picker is shown
    @Published var showingImagePicker = false
    
    /// Whether the poster size adjustment sheet is shown
    @Published var showingPosterSettings = false
    
    /// The size for the next poster to be placed
    @Published var nextPosterSize: SIMD2<Float> = SIMD2(0.3, 0.4)
    
    /// Current interaction mode
    @Published var interactionMode: InteractionMode = .placement
    
    /// Selected poster for editing or deletion
    @Published var selectedPoster: ARPoster?
    
    /// Status message to display to the user
    @Published var statusMessage: String = "Tap to scan for walls"
    
    // MARK: - Private Properties
    
    /// AR session manager
    let arSessionManager: ARSessionManager
    
    /// Cancellables for Combine subscriptions
    private var cancellables = Set<AnyCancellable>()
    
    // MARK: - Types
    
    /// Interaction modes for the AR experience
    enum InteractionMode {
        case placement
        case selection
    }
    
    // MARK: - Initialization
    
    /// Initializes the view model with an AR session manager
    /// - Parameter arSessionManager: The AR session manager to use
    init(arSessionManager: ARSessionManager? = nil) {
        self.arSessionManager = arSessionManager ?? ARSessionManager()
        setupObservers()
    }
    
    // MARK: - Public Methods
    
    /// Starts the AR session
    func startARSession() {
        arSessionManager.startSession()
    }
    
    /// Pauses the AR session
    func pauseARSession() {
        arSessionManager.pauseSession()
    }
    
    /// Places a poster on a wall at the given screen point
    /// - Parameters:
    ///   - point: The screen point where the user tapped
    ///   - frame: The current AR frame
    func placePoster(at point: CGPoint, frame: ARFrame) {
        guard let image = selectedImage else {
            statusMessage = "Please select an image first"
            return
        }
        
        guard let transform = arSessionManager.hitTestWall(at: point, frame: frame) else {
            statusMessage = "No wall detected. Move closer to a wall."
            return
        }
        
        let poster = ARPoster(
            image: image,
            transform: transform,
            size: nextPosterSize
        )
        
        posters.append(poster)
        statusMessage = "Poster placed! Tap to place another or select a different image."
    }
    
    /// Selects a poster for editing or deletion
    /// - Parameter poster: The poster to select
    func selectPoster(_ poster: ARPoster) {
        selectedPoster = poster
        interactionMode = .selection
    }
    
    /// Deletes the currently selected poster
    func deleteSelectedPoster() {
        guard let selected = selectedPoster else { return }
        posters.removeAll { $0.id == selected.id }
        selectedPoster = nil
        interactionMode = .placement
        statusMessage = "Poster deleted"
    }
    
    /// Deletes a specific poster by ID
    /// - Parameter id: The ID of the poster to delete
    func deletePoster(withId id: UUID) {
        posters.removeAll { $0.id == id }
        if selectedPoster?.id == id {
            selectedPoster = nil
            interactionMode = .placement
        }
    }
    
    /// Clears all posters from the scene
    func clearAllPosters() {
        posters.removeAll()
        selectedPoster = nil
        interactionMode = .placement
        statusMessage = "All posters cleared"
    }
    
    /// Opens the image picker
    func openImagePicker() {
        showingImagePicker = true
    }
    
    /// Handles the selection of an image from the picker
    /// - Parameter image: The selected image
    func didSelectImage(_ image: UIImage) {
        selectedImage = image
        showingImagePicker = false
        statusMessage = "Tap on a wall to place your poster"
    }
    
    /// Opens the poster settings sheet
    func openPosterSettings() {
        showingPosterSettings = true
    }
    
    /// Updates the size for the next poster
    /// - Parameter size: The new size in meters
    func updatePosterSize(width: Float, height: Float) {
        nextPosterSize = SIMD2(width, height)
    }
    
    /// Resets the AR session and removes all posters
    func resetScene() {
        arSessionManager.resetSession()
        posters.removeAll()
        selectedPoster = nil
        interactionMode = .placement
        statusMessage = "Scene reset. Tap to scan for walls."
    }
    
    // MARK: - Private Methods
    
    /// Sets up observers for AR session state changes
    private func setupObservers() {
        arSessionManager.$detectedWalls
            .sink { [weak self] walls in
                guard let self = self else { return }
                if walls.isEmpty {
                    self.statusMessage = "Looking for walls..."
                } else if self.selectedImage == nil {
                    self.statusMessage = "Walls detected! Select an image to place."
                } else if self.interactionMode == .placement {
                    self.statusMessage = "Tap on a wall to place your poster"
                }
            }
            .store(in: &cancellables)
        
        arSessionManager.$errorMessage
            .compactMap { $0 }
            .sink { [weak self] error in
                self?.statusMessage = "Error: \(error)"
            }
            .store(in: &cancellables)
    }
}
