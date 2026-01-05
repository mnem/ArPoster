//
//  QuickStartGuide.swift
//  ArPoster
//
//  Created by David Wagner on 05/01/2026.
//

/*
 
 QUICK START GUIDE - AR POSTER APP
 ===================================
 
 This file contains code examples and explanations for common development tasks.
 
 
 TABLE OF CONTENTS
 -----------------
 1. Adding a New Property to ViewModel
 2. Creating a New View Component
 3. Adding a New Model
 4. Extending ARSessionManager
 5. Creating Custom Poster Materials
 6. Handling Errors
 7. Adding Persistence
 8. Performance Optimization
 
 
 ═══════════════════════════════════════════════════════════════════════════════
 1. ADDING A NEW PROPERTY TO VIEWMODEL
 ═══════════════════════════════════════════════════════════════════════════════
 
 When you need to add new state that affects the UI:
 
 Step 1: Add @Published property to ViewModel
 */

// In ARPosterViewModel.swift
extension ARPosterViewModel {
    // Example: Add favorite posters feature
    // @Published var favoritePosterIDs: Set<UUID> = []
}

/*
 Step 2: Add methods to manipulate the property
 */

extension ARPosterViewModel {
    /// Marks a poster as favorite
    /// - Parameter posterID: The ID of the poster to favorite
    // func toggleFavorite(posterID: UUID) {
    //     if favoritePosterIDs.contains(posterID) {
    //         favoritePosterIDs.remove(posterID)
    //     } else {
    //         favoritePosterIDs.insert(posterID)
    //     }
    // }
}

/*
 Step 3: Use in View
 
 struct PosterListView: View {
     @ObservedObject var viewModel: ARPosterViewModel
     
     var body: some View {
         List(viewModel.posters) { poster in
             HStack {
                 Text(poster.title ?? "Untitled")
                 Spacer()
                 Button {
                     viewModel.toggleFavorite(posterID: poster.id)
                 } label: {
                     Image(systemName: viewModel.favoritePosterIDs.contains(poster.id) 
                         ? "star.fill" 
                         : "star")
                 }
             }
         }
     }
 }
 
 
 ═══════════════════════════════════════════════════════════════════════════════
 2. CREATING A NEW VIEW COMPONENT
 ═══════════════════════════════════════════════════════════════════════════════
 
 When creating a new view, follow this pattern:
 */

// Example: Create a poster detail view
/*
import SwiftUI

/// Displays detailed information about a poster
struct PosterDetailView: View {
    /// The poster to display
    let poster: ARPoster
    
    /// Optional callback for user actions
    var onDelete: (() -> Void)?
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            // Image preview
            Image(uiImage: poster.image)
                .resizable()
                .scaledToFit()
                .frame(maxHeight: 300)
                .clipShape(RoundedRectangle(cornerRadius: 12))
            
            // Metadata
            Group {
                if let title = poster.title {
                    Text(title)
                        .font(.title2)
                        .fontWeight(.bold)
                }
                
                Text("Size: \(formattedSize)")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                
                Text("Placed: \(formattedDate)")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            // Actions
            if let onDelete = onDelete {
                Button(role: .destructive, action: onDelete) {
                    Label("Delete Poster", systemImage: "trash")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
            }
        }
        .padding()
        .navigationTitle("Poster Details")
    }
    
    // MARK: - Computed Properties
    
    /// Formatted size string
    private var formattedSize: String {
        let widthCm = Int(poster.size.x * 100)
        let heightCm = Int(poster.size.y * 100)
        return "\(widthCm) × \(heightCm) cm"
    }
    
    /// Formatted date string
    private var formattedDate: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter.string(from: poster.placedDate)
    }
}

#Preview {
    NavigationStack {
        PosterDetailView(
            poster: ARPoster(
                image: UIImage(systemName: "photo")!,
                transform: simd_float4x4(1.0),
                title: "Sample Poster"
            )
        )
    }
}
*/

/*
 ═══════════════════════════════════════════════════════════════════════════════
 3. ADDING A NEW MODEL
 ═══════════════════════════════════════════════════════════════════════════════
 
 When you need to represent new data:
 */

// Example: Add poster groups/collections
/*
import Foundation

/// Represents a collection of related posters
struct PosterCollection: Identifiable, Codable {
    /// Unique identifier
    let id: UUID
    
    /// Collection name
    var name: String
    
    /// Collection description
    var description: String?
    
    /// IDs of posters in this collection
    var posterIDs: [UUID]
    
    /// Creation date
    let createdDate: Date
    
    /// Initializes a new poster collection
    /// - Parameters:
    ///   - name: The name of the collection
    ///   - description: Optional description
    init(name: String, description: String? = nil) {
        self.id = UUID()
        self.name = name
        self.description = description
        self.posterIDs = []
        self.createdDate = Date()
    }
    
    /// Checks if a poster is in this collection
    /// - Parameter posterID: The poster ID to check
    /// - Returns: True if the poster is in the collection
    func contains(posterID: UUID) -> Bool {
        posterIDs.contains(posterID)
    }
}
*/

/*
 ═══════════════════════════════════════════════════════════════════════════════
 4. EXTENDING ARSESSIONMANAGER
 ═══════════════════════════════════════════════════════════════════════════════
 
 When you need to add AR capabilities:
 */

// Example: Add horizontal plane detection
/*
extension ARSessionManager {
    /// Enables detection of horizontal surfaces (floors, tables)
    func enableHorizontalPlaneDetection() {
        guard let configuration = session.configuration as? ARWorldTrackingConfiguration else {
            return
        }
        
        configuration.planeDetection = [.horizontal, .vertical]
        session.run(configuration, options: [])
    }
    
    /// Publisher for detected horizontal planes
    @Published private(set) var detectedFloors: [UUID: DetectedFloor] = [:]
}

/// Represents a detected horizontal plane
struct DetectedFloor: Identifiable {
    let id: UUID
    let anchor: ARPlaneAnchor
    
    var isHorizontal: Bool {
        anchor.alignment == .horizontal
    }
}
*/

/*
 ═══════════════════════════════════════════════════════════════════════════════
 5. CREATING CUSTOM POSTER MATERIALS
 ═══════════════════════════════════════════════════════════════════════════════
 
 When you want to customize poster appearance:
 */

// Example: Create a framed poster material
/*
import RealityKit

extension ARViewContainer.Coordinator {
    /// Creates a poster entity with a decorative frame
    /// - Parameters:
    ///   - poster: The poster data
    ///   - frameColor: Color of the frame
    ///   - frameWidth: Width of the frame border in meters
    /// - Returns: A model entity with frame
    func createFramedPoster(
        from poster: ARPoster,
        frameColor: UIColor = .brown,
        frameWidth: Float = 0.02
    ) -> ModelEntity {
        // Create main poster
        let posterEntity = createPosterEntity(from: poster)
        
        // Create frame
        let frameSize: SIMD2<Float> = [
            poster.size.x + frameWidth * 2,
            poster.size.y + frameWidth * 2
        ]
        
        let frameMesh = MeshResource.generatePlane(
            width: frameSize.x,
            height: frameSize.y,
            cornerRadius: 0.005
        )
        
        var frameMaterial = SimpleMaterial()
        frameMaterial.color = .init(tint: frameColor)
        frameMaterial.roughness = .float(0.6)
        frameMaterial.metallic = .float(0.1)
        
        let frameEntity = ModelEntity(mesh: frameMesh, materials: [frameMaterial])
        frameEntity.position.z = -0.002 // Behind the poster
        
        // Combine
        let container = ModelEntity()
        container.addChild(frameEntity)
        container.addChild(posterEntity)
        container.transform = Transform(matrix: poster.transform)
        
        return container
    }
}
*/

/*
 ═══════════════════════════════════════════════════════════════════════════════
 6. HANDLING ERRORS
 ═══════════════════════════════════════════════════════════════════════════════
 
 Best practices for error handling:
 */

// Example: Add error handling to ViewModel
/*
extension ARPosterViewModel {
    /// Error types that can occur in the app
    enum AppError: LocalizedError {
        case noImageSelected
        case noWallDetected
        case invalidPosterSize
        case arSessionFailed(Error)
        
        var errorDescription: String? {
            switch self {
            case .noImageSelected:
                return "Please select an image before placing a poster"
            case .noWallDetected:
                return "No wall detected at this location. Move closer to a wall."
            case .invalidPosterSize:
                return "Poster size must be between 0.1 and 2.0 meters"
            case .arSessionFailed(let error):
                return "AR Session failed: \(error.localizedDescription)"
            }
        }
    }
    
    /// Current error to display
    @Published var currentError: AppError?
    
    /// Shows an error to the user
    /// - Parameter error: The error to display
    func showError(_ error: AppError) {
        currentError = error
        statusMessage = error.errorDescription ?? "An error occurred"
    }
}

// In View:
// .alert(item: $viewModel.currentError) { error in
//     Alert(
//         title: Text("Error"),
//         message: Text(error.errorDescription ?? "Unknown error"),
//         dismissButton: .default(Text("OK"))
//     )
// }
*/

/*
 ═══════════════════════════════════════════════════════════════════════════════
 7. ADDING PERSISTENCE
 ═══════════════════════════════════════════════════════════════════════════════
 
 When you need to save and load data:
 */

// Example: Create a persistence service
/*
import Foundation

/// Manages saving and loading poster data
actor PosterPersistenceService {
    /// File name for saved sessions
    private let fileName = "posterSessions.json"
    
    /// Gets the file URL for storage
    private var fileURL: URL {
        let documentsDirectory = FileManager.default.urls(
            for: .documentDirectory,
            in: .userDomainMask
        )[0]
        return documentsDirectory.appendingPathComponent(fileName)
    }
    
    /// Saves a poster session
    /// - Parameter session: The session to save
    func save(session: PosterSession) throws {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        let data = try encoder.encode(session)
        try data.write(to: fileURL)
    }
    
    /// Loads the most recent poster session
    /// - Returns: The loaded session, or nil if no session exists
    func load() throws -> PosterSession? {
        guard FileManager.default.fileExists(atPath: fileURL.path) else {
            return nil
        }
        
        let data = try Data(contentsOf: fileURL)
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return try decoder.decode(PosterSession.self, from: data)
    }
}

/// Represents a saved AR poster session
struct PosterSession: Codable {
    let posters: [SerializablePoster]
    let savedDate: Date
}

/// Codable version of ARPoster
struct SerializablePoster: Codable {
    let id: UUID
    let imageData: Data
    let transform: [Float] // Matrix as array
    let size: SIMD2<Float>
    let placedDate: Date
    let title: String?
}
*/

/*
 ═══════════════════════════════════════════════════════════════════════════════
 8. PERFORMANCE OPTIMIZATION
 ═══════════════════════════════════════════════════════════════════════════════
 
 Tips for keeping the app performant:
 */

// Example: Optimize poster rendering
/*
extension ARViewContainer.Coordinator {
    /// Configuration for poster rendering quality
    enum RenderQuality {
        case low    // Fast, lower resolution
        case medium // Balanced
        case high   // Best quality, slower
        
        var maxTextureSize: Int {
            switch self {
            case .low: return 512
            case .medium: return 1024
            case .high: return 2048
            }
        }
    }
    
    /// Creates an optimized texture from an image
    /// - Parameters:
    ///   - image: The source image
    ///   - quality: Rendering quality level
    /// - Returns: Optimized texture resource
    func createOptimizedTexture(
        from image: UIImage,
        quality: RenderQuality = .medium
    ) -> TextureResource? {
        // Resize image if needed
        let maxSize = quality.maxTextureSize
        let resizedImage: UIImage
        
        if max(image.size.width, image.size.height) > CGFloat(maxSize) {
            resizedImage = image.resized(to: CGSize(
                width: min(image.size.width, CGFloat(maxSize)),
                height: min(image.size.height, CGFloat(maxSize))
            ))
        } else {
            resizedImage = image
        }
        
        // Create texture
        guard let cgImage = resizedImage.cgImage else { return nil }
        return try? TextureResource.generate(
            from: cgImage,
            options: .init(semantic: .color)
        )
    }
}

extension UIImage {
    /// Resizes the image to the specified size
    func resized(to size: CGSize) -> UIImage {
        let renderer = UIGraphicsImageRenderer(size: size)
        return renderer.image { _ in
            self.draw(in: CGRect(origin: .zero, size: size))
        }
    }
}
*/

/*
 
 ═══════════════════════════════════════════════════════════════════════════════
 ADDITIONAL RESOURCES
 ═══════════════════════════════════════════════════════════════════════════════
 
 • README.md - Project overview and features
 • ARCHITECTURE.md - Detailed MVVM architecture explanation
 • INFO_PLIST_CONFIGURATION.md - Required permissions setup
 • Tests/ARPosterViewModelTests.swift - Example unit tests
 
 
 COMMON TASKS CHECKLIST
 ═══════════════════════════════════════════════════════════════════════════════
 
 Adding a Feature:
 ☐ 1. Define Model (if needed)
 ☐ 2. Update ViewModel with @Published properties and methods
 ☐ 3. Create or update Views to use the new functionality
 ☐ 4. Add unit tests
 ☐ 5. Update documentation
 
 Fixing a Bug:
 ☐ 1. Write a failing test that reproduces the bug
 ☐ 2. Fix the issue in the appropriate layer (Model/ViewModel/View/Service)
 ☐ 3. Verify test passes
 ☐ 4. Test in the app manually
 ☐ 5. Document the fix
 
 Performance Optimization:
 ☐ 1. Profile using Instruments
 ☐ 2. Identify bottlenecks
 ☐ 3. Optimize (textures, rendering, algorithms)
 ☐ 4. Measure improvement
 ☐ 5. Document optimization
 
 
 CONTACT & SUPPORT
 ═══════════════════════════════════════════════════════════════════════════════
 
 For questions or issues, refer to the documentation files or review the code
 comments throughout the project. All public APIs are thoroughly documented.
 
 Happy coding! 🚀
 
 */
