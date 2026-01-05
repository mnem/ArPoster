//
//  ARViewContainer.swift
//  ArPoster
//
//  Created by David Wagner on 05/01/2026.
//

import SwiftUI
import ARKit
import RealityKit

/// UIViewRepresentable wrapper for ARView with poster rendering
struct ARViewContainer: UIViewRepresentable {
    /// The view model managing poster state
    @ObservedObject var viewModel: ARPosterViewModel
    
    /// Coordinator class to handle AR events
    class Coordinator: NSObject {
        var parent: ARViewContainer
        var arView: ARView?
        var posterEntities: [UUID: ModelEntity] = [:]
        
        init(_ parent: ARViewContainer) {
            self.parent = parent
        }
        
        /// Handles tap gestures on the AR view
        /// - Parameter gesture: The tap gesture recognizer
        @objc func handleTap(_ gesture: UITapGestureRecognizer) {
            guard let arView = arView,
                  gesture.state == .ended else { return }
            
            let location = gesture.location(in: arView)
            
            if parent.viewModel.interactionMode == .placement {
                // Place a new poster
                guard let frame = arView.session.currentFrame else { return }
                parent.viewModel.placePoster(at: location, frame: frame)
            } else {
                // Check if tapping on an existing poster
                if let entity = arView.entity(at: location),
                   let posterID = posterEntities.first(where: { $0.value == entity })?.key,
                   let poster = parent.viewModel.posters.first(where: { $0.id == posterID }) {
                    parent.viewModel.selectPoster(poster)
                }
            }
        }
        
        /// Creates a poster entity from an ARPoster model
        /// - Parameter poster: The poster data
        /// - Returns: A configured ModelEntity
        func createPosterEntity(from poster: ARPoster) -> ModelEntity {
            // Create mesh for the poster plane
            let mesh = MeshResource.generatePlane(
                width: poster.size.x,
                height: poster.size.y,
                cornerRadius: 0.01
            )
            
            // Create texture from the image
            guard let cgImage = poster.image.cgImage else {
                // Fallback to simple material if image conversion fails
                let material = SimpleMaterial(color: .gray, isMetallic: false)
                return ModelEntity(mesh: mesh, materials: [material])
            }
            
            let texture = try? TextureResource.generate(
                from: cgImage,
                options: .init(semantic: .color)
            )
            
            var material = SimpleMaterial()
            if let texture = texture {
                material.color = .init(tint: .white, texture: .init(texture))
            } else {
                material.color = .init(tint: .gray)
            }
            material.roughness = .float(0.8)
            material.metallic = .float(0.0)
            
            let entity = ModelEntity(mesh: mesh, materials: [material])
            
            // Apply transform
            entity.transform = Transform(matrix: poster.transform)
            
            // Offset slightly from the wall to prevent z-fighting
            entity.position += [0, 0, 0.001]
            
            // Enable user interaction
            entity.generateCollisionShapes(recursive: false)
            
            return entity
        }
        
        /// Updates all poster entities to match the view model state
        func updatePosters() {
            guard let arView = arView else { return }
            
            // Get current poster IDs
            let currentPosterIDs = Set(parent.viewModel.posters.map { $0.id })
            
            // Remove entities that are no longer in the view model
            let entitiesToRemove = posterEntities.keys.filter { !currentPosterIDs.contains($0) }
            for id in entitiesToRemove {
                if let entity = posterEntities[id] {
                    entity.removeFromParent()
                }
                posterEntities.removeValue(forKey: id)
            }
            
            // Add or update entities
            for poster in parent.viewModel.posters {
                if posterEntities[poster.id] == nil {
                    let entity = createPosterEntity(from: poster)
                    posterEntities[poster.id] = entity
                    
                    // Create anchor, add entity to it, then add anchor to scene
                    let anchor = AnchorEntity(world: poster.transform)
                    anchor.addChild(entity)
                    arView.scene.addAnchor(anchor)
                }
            }
        }
    }
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    func makeUIView(context: Context) -> ARView {
        let arView = ARView(frame: .zero)
        
        // Configure AR view
        arView.session = viewModel.arSessionManager.session
        
        // Add tap gesture recognizer
        let tapGesture = UITapGestureRecognizer(
            target: context.coordinator,
            action: #selector(Coordinator.handleTap(_:))
        )
        arView.addGestureRecognizer(tapGesture)
        
        context.coordinator.arView = arView
        
        return arView
    }
    
    func updateUIView(_ uiView: ARView, context: Context) {
        context.coordinator.updatePosters()
    }
}
