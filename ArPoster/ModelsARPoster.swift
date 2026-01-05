//
//  ARPoster.swift
//  ArPoster
//
//  Created by David Wagner on 05/01/2026.
//

import Foundation
import RealityKit
import ARKit

/// Represents a virtual poster placed in AR space
struct ARPoster: Identifiable, Equatable {
    /// Unique identifier for the poster
    let id: UUID
    
    /// The image to display on the poster
    let image: UIImage
    
    /// The world transform position and orientation
    var transform: simd_float4x4
    
    /// The physical size of the poster in meters
    var size: SIMD2<Float>
    
    /// The date when the poster was placed
    let placedDate: Date
    
    /// Optional title for the poster
    var title: String?
    
    /// Initializes a new AR poster
    /// - Parameters:
    ///   - id: Unique identifier (defaults to new UUID)
    ///   - image: The image to display
    ///   - transform: World transform matrix
    ///   - size: Physical dimensions in meters
    ///   - title: Optional title for the poster
    init(
        id: UUID = UUID(),
        image: UIImage,
        transform: simd_float4x4,
        size: SIMD2<Float> = SIMD2(0.3, 0.4),
        title: String? = nil
    ) {
        self.id = id
        self.image = image
        self.transform = transform
        self.size = size
        self.placedDate = Date()
        self.title = title
    }
    
    static func == (lhs: ARPoster, rhs: ARPoster) -> Bool {
        lhs.id == rhs.id
    }
}

/// Represents a detected wall plane in AR
struct DetectedWall: Identifiable {
    /// Unique identifier for the wall
    let id: UUID
    
    /// The AR anchor associated with this wall
    let anchor: ARPlaneAnchor
    
    /// The transform of the wall in world space
    var transform: simd_float4x4 {
        anchor.transform
    }
    
    /// The extent (size) of the detected wall
    var extent: SIMD3<Float> {
        anchor.extent
    }
    
    /// Whether this wall is vertical
    var isVertical: Bool {
        anchor.alignment == .vertical
    }
    
    /// Initializes a detected wall from an AR plane anchor
    /// - Parameter anchor: The ARPlaneAnchor representing the wall
    init(anchor: ARPlaneAnchor) {
        self.id = UUID()
        self.anchor = anchor
    }
}
