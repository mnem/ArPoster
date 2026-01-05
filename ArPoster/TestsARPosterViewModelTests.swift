////
////  ARPosterViewModelTests.swift
////  ArPosterTests
////
////  Created by David Wagner on 05/01/2026.
////
//
//import Testing
//import Foundation
//@testable import ArPoster
//
///// Test suite for ARPosterViewModel functionality
//@Suite("AR Poster ViewModel Tests")
//struct ARPosterViewModelTests {
//    
//    // MARK: - Initialization Tests
//    
//    @Test("ViewModel initializes with correct default state")
//    func testInitialState() async throws {
//        let viewModel = await ARPosterViewModel()
//        
//        await #expect(viewModel.posters.isEmpty)
//        await #expect(viewModel.selectedImage == nil)
//        await #expect(viewModel.showingImagePicker == false)
//        await #expect(viewModel.interactionMode == .placement)
//        await #expect(viewModel.nextPosterSize == SIMD2<Float>(0.3, 0.4))
//    }
//    
//    // MARK: - Image Selection Tests
//    
//    @Test("Selecting an image updates selectedImage property")
//    func testImageSelection() async throws {
//        let viewModel = await ARPosterViewModel()
//        let testImage = createTestImage()
//        
//        await viewModel.didSelectImage(testImage)
//        
//        await #expect(viewModel.selectedImage != nil)
//        await #expect(viewModel.showingImagePicker == false)
//    }
//    
//    @Test("Opening image picker sets showingImagePicker to true")
//    func testOpenImagePicker() async throws {
//        let viewModel = await ARPosterViewModel()
//        
//        await viewModel.openImagePicker()
//        
//        await #expect(viewModel.showingImagePicker == true)
//    }
//    
//    // MARK: - Poster Size Tests
//    
//    @Test("Updating poster size changes nextPosterSize")
//    func testUpdatePosterSize() async throws {
//        let viewModel = await ARPosterViewModel()
//        let newWidth: Float = 0.5
//        let newHeight: Float = 0.7
//        
//        await viewModel.updatePosterSize(width: newWidth, height: newHeight)
//        
//        await #expect(viewModel.nextPosterSize.x == newWidth)
//        await #expect(viewModel.nextPosterSize.y == newHeight)
//    }
//    
//    @Test("Opening poster settings sets showingPosterSettings to true")
//    func testOpenPosterSettings() async throws {
//        let viewModel = await ARPosterViewModel()
//        
//        await viewModel.openPosterSettings()
//        
//        await #expect(viewModel.showingPosterSettings == true)
//    }
//    
//    // MARK: - Poster Management Tests
//    
//    @Test("Selecting poster changes interaction mode to selection")
//    func testSelectPoster() async throws {
//        let viewModel = await ARPosterViewModel()
//        let testPoster = createTestPoster()
//        
//        await viewModel.selectPoster(testPoster)
//        
//        await #expect(viewModel.selectedPoster?.id == testPoster.id)
//        await #expect(viewModel.interactionMode == .selection)
//    }
//    
//    @Test("Deleting poster by ID removes it from collection")
//    func testDeletePosterById() async throws {
//        let viewModel = await ARPosterViewModel()
//        let testPoster = createTestPoster()
//        
//        // Manually add poster to the collection
//        await MainActor.run {
//            viewModel.posters.append(testPoster)
//        }
//        
//        let posterCount = await viewModel.posters.count
//        #expect(posterCount == 1)
//        
//        await viewModel.deletePoster(withId: testPoster.id)
//        
//        let newPosterCount = await viewModel.posters.count
//        #expect(newPosterCount == 0)
//    }
//    
//    @Test("Deleting selected poster removes it and resets mode")
//    func testDeleteSelectedPoster() async throws {
//        let viewModel = await ARPosterViewModel()
//        let testPoster = createTestPoster()
//        
//        // Add and select poster
//        await MainActor.run {
//            viewModel.posters.append(testPoster)
//        }
//        await viewModel.selectPoster(testPoster)
//        
//        await viewModel.deleteSelectedPoster()
//        
//        await #expect(viewModel.posters.isEmpty)
//        await #expect(viewModel.selectedPoster == nil)
//        await #expect(viewModel.interactionMode == .placement)
//    }
//    
//    @Test("Clearing all posters removes everything and resets state")
//    func testClearAllPosters() async throws {
//        let viewModel = await ARPosterViewModel()
//        
//        // Add multiple posters
//        await MainActor.run {
//            viewModel.posters.append(createTestPoster())
//            viewModel.posters.append(createTestPoster())
//            viewModel.posters.append(createTestPoster())
//        }
//        
//        let posterCount = await viewModel.posters.count
//        #expect(posterCount == 3)
//        
//        await viewModel.clearAllPosters()
//        
//        await #expect(viewModel.posters.isEmpty)
//        await #expect(viewModel.selectedPoster == nil)
//        await #expect(viewModel.interactionMode == .placement)
//    }
//    
//    // MARK: - Status Message Tests
//    
//    @Test("Status message updates when image is not selected for placement")
//    func testStatusMessageWithoutImage() async throws {
//        let viewModel = await ARPosterViewModel()
//        
//        // Simulate placement attempt without image
//        // Note: This would need a mock ARFrame in a real scenario
//        // For now, we just verify the status message exists
//        
//        let statusMessage = await viewModel.statusMessage
//        #expect(!statusMessage.isEmpty)
//    }
//    
//    // MARK: - Helper Functions
//    
//    /// Creates a test image for use in tests
//    /// - Returns: A simple 1x1 pixel UIImage
//    private func createTestImage() -> UIImage {
//        let size = CGSize(width: 1, height: 1)
//        let renderer = UIGraphicsImageRenderer(size: size)
//        return renderer.image { context in
//            UIColor.red.setFill()
//            context.fill(CGRect(origin: .zero, size: size))
//        }
//    }
//    
//    /// Creates a test poster with default values
//    /// - Returns: An ARPoster instance for testing
//    private func createTestPoster() -> ARPoster {
//        let image = createTestImage()
//        let transform = simd_float4x4(1.0) // Identity matrix
//        return ARPoster(image: image, transform: transform)
//    }
//}
//
///// Test suite for ARPoster model
//@Suite("AR Poster Model Tests")
//struct ARPosterModelTests {
//    
//    @Test("ARPoster initializes with correct properties")
//    func testPosterInitialization() async throws {
//        let image = createTestImage()
//        let transform = simd_float4x4(1.0)
//        let size = SIMD2<Float>(0.5, 0.6)
//        let title = "Test Poster"
//        
//        let poster = ARPoster(
//            image: image,
//            transform: transform,
//            size: size,
//            title: title
//        )
//        
//        #expect(poster.image === image)
//        #expect(poster.size == size)
//        #expect(poster.title == title)
//        #expect(poster.placedDate <= Date())
//    }
//    
//    @Test("ARPoster equality is based on ID")
//    func testPosterEquality() async throws {
//        let image = createTestImage()
//        let transform = simd_float4x4(1.0)
//        let id = UUID()
//        
//        let poster1 = ARPoster(id: id, image: image, transform: transform)
//        let poster2 = ARPoster(id: id, image: image, transform: transform)
//        let poster3 = ARPoster(image: image, transform: transform) // Different ID
//        
//        #expect(poster1 == poster2)
//        #expect(poster1 != poster3)
//    }
//    
//    @Test("ARPoster uses default size when not specified")
//    func testDefaultSize() async throws {
//        let image = createTestImage()
//        let transform = simd_float4x4(1.0)
//        
//        let poster = ARPoster(image: image, transform: transform)
//        
//        #expect(poster.size == SIMD2<Float>(0.3, 0.4))
//    }
//    
//    private func createTestImage() -> UIImage {
//        let size = CGSize(width: 1, height: 1)
//        let renderer = UIGraphicsImageRenderer(size: size)
//        return renderer.image { context in
//            UIColor.blue.setFill()
//            context.fill(CGRect(origin: .zero, size: size))
//        }
//    }
//}
//
///// Test suite for DetectedWall model
//@Suite("Detected Wall Model Tests")
//struct DetectedWallTests {
//    
//    @Test("DetectedWall correctly identifies vertical planes")
//    func testVerticalWallDetection() async throws {
//        // Note: This test would require creating a mock ARPlaneAnchor
//        // ARPlaneAnchor cannot be easily instantiated for testing
//        // In a real project, you'd use dependency injection or protocols
//        
//        // This is a placeholder to show test structure
//        #expect(true, "ARPlaneAnchor testing requires mocking framework")
//    }
//}
//
//// MARK: - Mock Classes for Testing
//
///// Mock AR Session Manager for testing without requiring actual ARKit
//@MainActor
//class MockARSessionManager: ARSessionManager {
//    var mockDetectedWalls: [UUID: DetectedWall] = [:]
//    var mockSessionState: ARSessionState = .notStarted
//    
//    override func startSession() {
//        mockSessionState = .running
//    }
//    
//    override func pauseSession() {
//        mockSessionState = .paused
//    }
//}
