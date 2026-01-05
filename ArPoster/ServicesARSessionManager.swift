//
//  ARSessionManager.swift
//  ArPoster
//
//  Created by David Wagner on 05/01/2026.
//

import Foundation
import ARKit
import Combine

/// Manages the ARKit session and provides updates about detected planes
@MainActor
class ARSessionManager: NSObject, ObservableObject {
    /// The AR session instance
    private(set) var session: ARSession
    
    /// Publisher for detected vertical wall planes
    @Published private(set) var detectedWalls: [UUID: DetectedWall] = [:]
    
    /// Publisher for session state
    @Published private(set) var sessionState: ARSessionState = .notStarted
    
    /// Publisher for error messages
    @Published private(set) var errorMessage: String?
    
    /// Session state enum
    enum ARSessionState {
        case notStarted
        case running
        case paused
        case failed(Error)
    }
    
    override init() {
        self.session = ARSession()
        super.init()
        self.session.delegate = self
    }
    
    /// Starts the AR session with world tracking configuration
    /// Configures the session to detect vertical planes (walls)
    func startSession() {
        guard ARWorldTrackingConfiguration.isSupported else {
            errorMessage = "AR World Tracking is not supported on this device"
            sessionState = .failed(NSError(domain: "ARSession", code: -1))
            return
        }
        
        let configuration = ARWorldTrackingConfiguration()
        configuration.planeDetection = [.vertical]
        configuration.environmentTexturing = .automatic
        
        // Enable scene reconstruction if available (iOS 13.4+)
        if ARWorldTrackingConfiguration.supportsSceneReconstruction(.mesh) {
            configuration.sceneReconstruction = .mesh
        }
        
        session.run(configuration, options: [.resetTracking, .removeExistingAnchors])
        sessionState = .running
    }
    
    /// Pauses the AR session
    func pauseSession() {
        session.pause()
        sessionState = .paused
    }
    
    /// Resumes the AR session
    func resumeSession() {
        startSession()
    }
    
    /// Resets the AR session and clears all detected walls
    func resetSession() {
        detectedWalls.removeAll()
        startSession()
    }
    
    /// Performs a hit test to find a wall at the given screen point
    /// - Parameters:
    ///   - point: The point in screen coordinates
    ///   - frame: The current AR frame
    /// - Returns: A transform matrix if a wall was hit, nil otherwise
    func hitTestWall(at point: CGPoint, frame: ARFrame) -> simd_float4x4? {
        let results = frame.hitTest(
            point,
            types: [.existingPlaneUsingExtent, .existingPlane]
        )
        
        // Find the first vertical plane hit
        guard let result = results.first(where: { result in
            guard let anchor = result.anchor as? ARPlaneAnchor else { return false }
            return anchor.alignment == .vertical
        }) else {
            return nil
        }
        
        return result.worldTransform
    }
}

// MARK: - ARSessionDelegate
extension ARSessionManager: ARSessionDelegate {
    nonisolated func session(_ session: ARSession, didAdd anchors: [ARAnchor]) {
        Task { @MainActor in
            for anchor in anchors {
                guard let planeAnchor = anchor as? ARPlaneAnchor,
                      planeAnchor.alignment == .vertical else {
                    continue
                }
                
                let wall = DetectedWall(anchor: planeAnchor)
                detectedWalls[anchor.identifier] = wall
            }
        }
    }
    
    nonisolated func session(_ session: ARSession, didUpdate anchors: [ARAnchor]) {
        Task { @MainActor in
            for anchor in anchors {
                guard let planeAnchor = anchor as? ARPlaneAnchor,
                      planeAnchor.alignment == .vertical else {
                    continue
                }
                
                let wall = DetectedWall(anchor: planeAnchor)
                detectedWalls[anchor.identifier] = wall
            }
        }
    }
    
    nonisolated func session(_ session: ARSession, didRemove anchors: [ARAnchor]) {
        Task { @MainActor in
            for anchor in anchors {
                detectedWalls.removeValue(forKey: anchor.identifier)
            }
        }
    }
    
    nonisolated func session(_ session: ARSession, didFailWithError error: Error) {
        Task { @MainActor in
            errorMessage = error.localizedDescription
            sessionState = .failed(error)
        }
    }
    
    nonisolated func sessionWasInterrupted(_ session: ARSession) {
        Task { @MainActor in
            sessionState = .paused
        }
    }
    
    nonisolated func sessionInterruptionEnded(_ session: ARSession) {
        Task { @MainActor in
            sessionState = .running
        }
    }
}
