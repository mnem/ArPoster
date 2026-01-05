# MVVM Architecture Guide - AR Poster App

## Overview

This document explains the Model-View-ViewModel (MVVM) architectural pattern implementation in the AR Poster application.

## What is MVVM?

MVVM separates an application into three main components:

1. **Model**: The data and business logic
2. **View**: The user interface
3. **ViewModel**: The intermediary that transforms Model data for View consumption

### Benefits of MVVM

- ✅ **Testability**: ViewModels can be unit tested without UI
- ✅ **Maintainability**: Clear separation of concerns
- ✅ **Reusability**: ViewModels can be reused across different Views
- ✅ **Scalability**: Easy to add features without breaking existing code
- ✅ **Collaboration**: Teams can work on different layers independently

## Architecture Diagram

```
┌─────────────────────────────────────────────────────────────┐
│                            View                              │
│  (ContentView, ARViewContainer, ControlPanelView, etc.)     │
│                                                              │
│  • Displays UI                                               │
│  • Captures user interactions                                │
│  • Observes ViewModel changes                                │
└────────────────────┬────────────────────────────────────────┘
                     │
                     │ @ObservedObject / @StateObject
                     │ Bindings & Actions
                     │
┌────────────────────▼────────────────────────────────────────┐
│                        ViewModel                             │
│                  (ARPosterViewModel)                         │
│                                                              │
│  • Manages UI state (@Published properties)                  │
│  • Handles user actions (methods)                            │
│  • Coordinates with Services                                 │
│  • Transforms Model data for View                            │
└────────────────────┬────────────────────────────────────────┘
                     │
                     │ Direct references
                     │ Observes Services
                     │
┌────────────────────▼────────────────────────────────────────┐
│                      Services                                │
│                 (ARSessionManager)                           │
│                                                              │
│  • Manages external dependencies (ARKit)                     │
│  • Provides data streams (@Published)                        │
│  • No direct View knowledge                                  │
└────────────────────┬────────────────────────────────────────┘
                     │
                     │ Creates and manages
                     │
┌────────────────────▼────────────────────────────────────────┐
│                         Model                                │
│               (ARPoster, DetectedWall)                       │
│                                                              │
│  • Pure data structures                                      │
│  • No business logic                                         │
│  • Conforms to protocols (Identifiable, Equatable, etc.)     │
└─────────────────────────────────────────────────────────────┘
```

## Component Breakdown

### 1. Model Layer

**Files**: `Models/ARPoster.swift`

**Purpose**: Define the data structures used throughout the app.

**Characteristics**:
- Plain Swift structs/classes
- No dependencies on View or ViewModel
- Conform to standard protocols (Identifiable, Equatable, Codable)
- Immutable where possible

**Example**:
```swift
struct ARPoster: Identifiable, Equatable {
    let id: UUID
    let image: UIImage
    var transform: simd_float4x4
    var size: SIMD2<Float>
    let placedDate: Date
    var title: String?
}
```

**Responsibilities**:
- ✅ Store data
- ✅ Provide computed properties for convenience
- ❌ No UI logic
- ❌ No network or persistence logic

---

### 2. ViewModel Layer

**Files**: `ViewModels/ARPosterViewModel.swift`

**Purpose**: Act as the bridge between View and Model, managing state and business logic.

**Characteristics**:
- Conforms to `ObservableObject`
- Uses `@Published` for properties that update the UI
- Contains user action methods
- Coordinates with Services
- Platform-agnostic (no UIKit/SwiftUI view references)

**Example**:
```swift
@MainActor
class ARPosterViewModel: ObservableObject {
    @Published private(set) var posters: [ARPoster] = []
    @Published var selectedImage: UIImage?
    @Published var interactionMode: InteractionMode = .placement
    
    func placePoster(at point: CGPoint, frame: ARFrame) {
        // Business logic for placing posters
    }
    
    func deleteSelectedPoster() {
        // Business logic for deletion
    }
}
```

**Responsibilities**:
- ✅ Manage UI state
- ✅ Handle user actions
- ✅ Validate input
- ✅ Transform data for display
- ✅ Coordinate with Services
- ❌ No direct UI rendering
- ❌ No platform-specific UI code

**Data Flow**:
1. User interacts with View
2. View calls ViewModel method
3. ViewModel updates its @Published properties
4. View automatically re-renders with new data

---

### 3. View Layer

**Files**: 
- `Views/ContentView.swift`
- `Views/ARViewContainer.swift`
- `Views/ControlPanelView.swift`
- `Views/ImagePicker.swift`
- `Views/PosterSettingsView.swift`

**Purpose**: Display UI and capture user interactions.

**Characteristics**:
- SwiftUI Views or UIViewRepresentable wrappers
- Observe ViewModel via `@ObservedObject` or `@StateObject`
- Declarative UI descriptions
- Minimal logic (only presentation logic)

**Example**:
```swift
struct ContentView: View {
    @StateObject private var viewModel = ARPosterViewModel()
    
    var body: some View {
        ZStack {
            ARViewContainer(viewModel: viewModel)
            ControlPanelView(viewModel: viewModel)
        }
        .onAppear {
            viewModel.startARSession()
        }
    }
}
```

**Responsibilities**:
- ✅ Render UI based on ViewModel state
- ✅ Capture user interactions (taps, gestures)
- ✅ Call ViewModel methods
- ✅ Present sheets/alerts
- ❌ No business logic
- ❌ No data persistence
- ❌ No complex calculations

---

### 4. Service Layer

**Files**: `Services/ARSessionManager.swift`

**Purpose**: Encapsulate external dependencies and provide reusable functionality.

**Characteristics**:
- Manage ARKit session
- Provide data streams via `@Published` properties
- Handle delegate callbacks
- No direct View knowledge

**Example**:
```swift
@MainActor
class ARSessionManager: NSObject, ObservableObject {
    @Published private(set) var detectedWalls: [UUID: DetectedWall] = [:]
    @Published private(set) var sessionState: ARSessionState = .notStarted
    
    private(set) var session: ARSession
    
    func startSession() {
        // Configure and run AR session
    }
    
    func hitTestWall(at point: CGPoint, frame: ARFrame) -> simd_float4x4? {
        // Perform hit testing
    }
}
```

**Responsibilities**:
- ✅ Manage external frameworks (ARKit)
- ✅ Provide clean APIs for ViewModels
- ✅ Handle complex operations
- ✅ Publish state changes
- ❌ No UI code
- ❌ No direct View references

---

## Data Flow Examples

### Example 1: Placing a Poster

1. **User Action**: User taps on screen in AR view
   ```swift
   // In ARViewContainer.Coordinator
   @objc func handleTap(_ gesture: UITapGestureRecognizer) {
       let location = gesture.location(in: arView)
       parent.viewModel.placePoster(at: location, frame: frame)
   }
   ```

2. **ViewModel Processing**: Validates and creates poster
   ```swift
   // In ARPosterViewModel
   func placePoster(at point: CGPoint, frame: ARFrame) {
       guard let image = selectedImage else { return }
       guard let transform = arSessionManager.hitTestWall(at: point, frame: frame) else { return }
       
       let poster = ARPoster(image: image, transform: transform, size: nextPosterSize)
       posters.append(poster) // @Published property
   }
   ```

3. **Service Call**: ARSessionManager performs hit test
   ```swift
   // In ARSessionManager
   func hitTestWall(at point: CGPoint, frame: ARFrame) -> simd_float4x4? {
       let results = frame.hitTest(point, types: [.existingPlaneUsingExtent])
       return results.first(where: { /* vertical plane check */ })?.worldTransform
   }
   ```

4. **View Update**: SwiftUI automatically re-renders
   ```swift
   // In ARViewContainer
   func updateUIView(_ uiView: ARView, context: Context) {
       context.coordinator.updatePosters() // Reads viewModel.posters
   }
   ```

### Example 2: Selecting an Image

1. **User Action**: Taps "Select Image" button
   ```swift
   Button(action: { viewModel.openImagePicker() }) {
       Label("Select Image", systemImage: "photo.on.rectangle")
   }
   ```

2. **ViewModel Updates State**:
   ```swift
   func openImagePicker() {
       showingImagePicker = true // @Published
   }
   ```

3. **View Reacts**:
   ```swift
   .sheet(isPresented: $viewModel.showingImagePicker) {
       ImagePicker(isPresented: $viewModel.showingImagePicker) { image in
           viewModel.didSelectImage(image)
       }
   }
   ```

4. **ViewModel Processes Selection**:
   ```swift
   func didSelectImage(_ image: UIImage) {
       selectedImage = image // @Published
       showingImagePicker = false // @Published
       statusMessage = "Tap on a wall to place your poster" // @Published
   }
   ```

5. **UI Updates Automatically**: All views observing these properties refresh

---

## Testing Strategy

### Unit Testing ViewModels

```swift
@Test("Selecting poster changes interaction mode")
func testSelectPoster() async throws {
    let viewModel = await ARPosterViewModel()
    let testPoster = createTestPoster()
    
    await viewModel.selectPoster(testPoster)
    
    await #expect(viewModel.selectedPoster?.id == testPoster.id)
    await #expect(viewModel.interactionMode == .selection)
}
```

**Benefits**:
- No UI dependencies required
- Fast execution
- Easy to mock Services
- Test business logic in isolation

### Integration Testing Services

```swift
@Test("AR Session starts successfully")
func testSessionStart() async throws {
    let sessionManager = await ARSessionManager()
    
    await sessionManager.startSession()
    
    await #expect(sessionManager.sessionState == .running)
}
```

### UI Testing Views

```swift
// Using XCTest UI Testing
func testPlacePosterFlow() {
    let app = XCUIApplication()
    app.launch()
    
    app.buttons["Select Image"].tap()
    // ... continue interaction
}
```

---

## Best Practices

### ✅ Do's

1. **Keep Views dumb**: Minimal logic, mostly declarative
2. **Keep ViewModels testable**: No UIKit dependencies
3. **Use @Published for reactive updates**: Let SwiftUI handle rendering
4. **Single responsibility**: Each class should have one clear purpose
5. **Dependency injection**: Pass Services to ViewModels via initializer
6. **Document everything**: Comprehensive comments on all public APIs

### ❌ Don'ts

1. **Don't put business logic in Views**: Move it to ViewModel
2. **Don't access Views from ViewModel**: Use @Published properties
3. **Don't make Models complex**: Keep them as simple data containers
4. **Don't skip unit tests**: They catch issues early
5. **Don't tightly couple layers**: Use protocols for abstraction

---

## Extending the Architecture

### Adding a New Feature: Save/Load Posters

1. **Create Model** (if needed):
   ```swift
   struct PosterSession: Codable {
       let posters: [ARPoster]
       let savedDate: Date
   }
   ```

2. **Create Service**:
   ```swift
   class PosterPersistenceService {
       func save(_ session: PosterSession) async throws { }
       func load() async throws -> PosterSession? { }
   }
   ```

3. **Update ViewModel**:
   ```swift
   class ARPosterViewModel: ObservableObject {
       private let persistenceService: PosterPersistenceService
       
       func saveSession() async {
           let session = PosterSession(posters: posters, savedDate: Date())
           try? await persistenceService.save(session)
       }
   }
   ```

4. **Update View**:
   ```swift
   Button("Save Session") {
       Task {
           await viewModel.saveSession()
       }
   }
   ```

---

## Conclusion

The MVVM architecture provides a solid foundation for the AR Poster app:

- **Models** define pure data structures
- **Views** present data and capture interactions
- **ViewModels** manage state and coordinate operations
- **Services** encapsulate complex external dependencies

This separation makes the codebase maintainable, testable, and scalable for future enhancements.
