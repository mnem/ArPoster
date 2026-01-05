# AR Poster App - Data Flow Diagrams

## 1. Application Launch Flow

```
┌─────────────────────────────────────────────────────────────┐
│                      App Launches                            │
│                   (AppDelegate.swift)                        │
└──────────────────────────┬──────────────────────────────────┘
                           │
                           ▼
┌─────────────────────────────────────────────────────────────┐
│                   ContentView Created                        │
│              @StateObject viewModel = ARPosterViewModel()    │
└──────────────────────────┬──────────────────────────────────┘
                           │
                           ▼
┌─────────────────────────────────────────────────────────────┐
│              ARPosterViewModel Initializes                   │
│         • Creates ARSessionManager                           │
│         • Sets up observers                                  │
│         • Initial state: .placement mode                     │
└──────────────────────────┬──────────────────────────────────┘
                           │
                           ▼
┌─────────────────────────────────────────────────────────────┐
│                   View Appears                               │
│           viewModel.startARSession()                         │
└──────────────────────────┬──────────────────────────────────┘
                           │
                           ▼
┌─────────────────────────────────────────────────────────────┐
│               ARSessionManager Starts                        │
│         • Configures ARWorldTrackingConfiguration            │
│         • Enables vertical plane detection                   │
│         • Begins scanning environment                        │
└──────────────────────────┬──────────────────────────────────┘
                           │
                           ▼
┌─────────────────────────────────────────────────────────────┐
│                  ARView Displayed                            │
│         • Shows camera feed                                  │
│         • Renders detected planes                            │
│         • Ready for interaction                              │
└─────────────────────────────────────────────────────────────┘
```

## 2. Wall Detection Flow

```
┌─────────────────────────────────────────────────────────────┐
│              User Moves Device Around Room                   │
└──────────────────────────┬──────────────────────────────────┘
                           │
                           ▼
┌─────────────────────────────────────────────────────────────┐
│           ARKit Detects Vertical Plane (Wall)                │
│              session(_:didAdd:) called                       │
└──────────────────────────┬──────────────────────────────────┘
                           │
                           ▼
┌─────────────────────────────────────────────────────────────┐
│            ARSessionManager Processes Anchor                 │
│         • Checks if plane is vertical                        │
│         • Creates DetectedWall model                         │
│         • Updates @Published detectedWalls                   │
└──────────────────────────┬──────────────────────────────────┘
                           │
                           ▼
┌─────────────────────────────────────────────────────────────┐
│              ViewModel Observes Change                       │
│         • Combine subscription triggered                     │
│         • Updates statusMessage                              │
│         • "Walls detected! Select an image to place."        │
└──────────────────────────┬──────────────────────────────────┘
                           │
                           ▼
┌─────────────────────────────────────────────────────────────┐
│                  UI Updates Automatically                    │
│         • Status bar shows new message                       │
│         • Visual plane indicators appear                     │
└─────────────────────────────────────────────────────────────┘
```

## 3. Image Selection Flow

```
User Taps "Select Image" Button
         │
         ▼
┌─────────────────────────────────────────────────────────────┐
│           ControlPanelView Button Action                     │
│            viewModel.openImagePicker()                       │
└──────────────────────────┬──────────────────────────────────┘
                           │
                           ▼
┌─────────────────────────────────────────────────────────────┐
│           ViewModel Updates State                            │
│         showingImagePicker = true                            │
└──────────────────────────┬──────────────────────────────────┘
                           │
                           ▼
┌─────────────────────────────────────────────────────────────┐
│              SwiftUI Presents Sheet                          │
│         .sheet(isPresented: $viewModel.showingImagePicker)   │
└──────────────────────────┬──────────────────────────────────┘
                           │
                           ▼
┌─────────────────────────────────────────────────────────────┐
│         ImagePicker Shows PHPickerViewController             │
│         User selects photo from library                      │
└──────────────────────────┬──────────────────────────────────┘
                           │
                           ▼
┌─────────────────────────────────────────────────────────────┐
│           PHPicker Delegate Called                           │
│         picker(_:didFinishPicking:)                          │
│         • Loads UIImage from provider                        │
│         • Calls onImageSelected callback                     │
└──────────────────────────┬──────────────────────────────────┘
                           │
                           ▼
┌─────────────────────────────────────────────────────────────┐
│           ViewModel Processes Selection                      │
│         viewModel.didSelectImage(image)                      │
│         • selectedImage = image                              │
│         • showingImagePicker = false                         │
│         • Updates status message                             │
└──────────────────────────┬──────────────────────────────────┘
                           │
                           ▼
┌─────────────────────────────────────────────────────────────┐
│                  UI Updates                                  │
│         • Sheet dismisses                                    │
│         • Image preview appears                              │
│         • Status: "Tap on a wall to place your poster"       │
└─────────────────────────────────────────────────────────────┘
```

## 4. Poster Placement Flow

```
User Taps on Wall in AR View
         │
         ▼
┌─────────────────────────────────────────────────────────────┐
│         Tap Gesture Recognizer Triggered                     │
│         Coordinator.handleTap(_:)                            │
└──────────────────────────┬──────────────────────────────────┘
                           │
                           ▼
┌─────────────────────────────────────────────────────────────┐
│            Check Interaction Mode                            │
│         if mode == .placement                                │
└──────────────────────────┬──────────────────────────────────┘
                           │
                           ▼
┌─────────────────────────────────────────────────────────────┐
│         Call ViewModel Placement Method                      │
│         viewModel.placePoster(at: point, frame: frame)       │
└──────────────────────────┬──────────────────────────────────┘
                           │
                           ▼
┌─────────────────────────────────────────────────────────────┐
│              ViewModel Validates                             │
│         • Check if image is selected                         │
│         • If not, update status and return                   │
└──────────────────────────┬──────────────────────────────────┘
                           │ (Valid)
                           ▼
┌─────────────────────────────────────────────────────────────┐
│          Request Hit Test from Service                       │
│         arSessionManager.hitTestWall(at: point, frame: frame)│
└──────────────────────────┬──────────────────────────────────┘
                           │
                           ▼
┌─────────────────────────────────────────────────────────────┐
│          ARSessionManager Performs Hit Test                  │
│         • frame.hitTest(point, types: .existingPlane)        │
│         • Filter for vertical planes                         │
│         • Return world transform or nil                      │
└──────────────────────────┬──────────────────────────────────┘
                           │
                           ▼
┌─────────────────────────────────────────────────────────────┐
│              ViewModel Creates Poster                        │
│         let poster = ARPoster(                               │
│             image: selectedImage,                            │
│             transform: transform,                            │
│             size: nextPosterSize                             │
│         )                                                    │
│         posters.append(poster)                               │
└──────────────────────────┬──────────────────────────────────┘
                           │
                           ▼
┌─────────────────────────────────────────────────────────────┐
│          ARViewContainer Observes Change                     │
│         updateUIView(_:context:) called                      │
│         coordinator.updatePosters()                          │
└──────────────────────────┬──────────────────────────────────┘
                           │
                           ▼
┌─────────────────────────────────────────────────────────────┐
│          Coordinator Creates Entity                          │
│         • Generate plane mesh                                │
│         • Create texture from image                          │
│         • Apply material                                     │
│         • Set transform                                      │
│         • Add to AR scene                                    │
└──────────────────────────┬──────────────────────────────────┘
                           │
                           ▼
┌─────────────────────────────────────────────────────────────┐
│              Poster Appears on Wall                          │
│         User sees image attached to physical wall            │
└─────────────────────────────────────────────────────────────┘
```

## 5. Poster Deletion Flow

```
User Switches to Selection Mode
         │
         ▼
User Taps on Existing Poster
         │
         ▼
┌─────────────────────────────────────────────────────────────┐
│         Tap Gesture Recognizer                               │
│         if mode == .selection                                │
│         • Hit test to find entity                            │
│         • Find matching poster by ID                         │
└──────────────────────────┬──────────────────────────────────┘
                           │
                           ▼
┌─────────────────────────────────────────────────────────────┐
│           ViewModel Selects Poster                           │
│         viewModel.selectPoster(poster)                       │
│         • selectedPoster = poster                            │
│         • interactionMode = .selection                       │
└──────────────────────────┬──────────────────────────────────┘
                           │
                           ▼
┌─────────────────────────────────────────────────────────────┐
│            UI Shows Delete Button                            │
│         "Delete Selected Poster" button appears              │
└──────────────────────────┬──────────────────────────────────┘
                           │
         User Taps Delete  │
                           ▼
┌─────────────────────────────────────────────────────────────┐
│         ViewModel Deletes Poster                             │
│         viewModel.deleteSelectedPoster()                     │
│         • posters.removeAll { $0.id == selected.id }         │
│         • selectedPoster = nil                               │
│         • interactionMode = .placement                       │
└──────────────────────────┬──────────────────────────────────┘
                           │
                           ▼
┌─────────────────────────────────────────────────────────────┐
│         ARViewContainer Updates                              │
│         • Removes entity from scene                          │
│         • Cleans up resources                                │
└──────────────────────────┬──────────────────────────────────┘
                           │
                           ▼
┌─────────────────────────────────────────────────────────────┐
│            Poster Disappears                                 │
│         Visual entity removed from AR scene                  │
└─────────────────────────────────────────────────────────────┘
```

## 6. Data Binding Flow

```
                    ┌───────────────────────┐
                    │   ARPosterViewModel   │
                    │   (ObservableObject)  │
                    └───────────┬───────────┘
                                │
                    @Published Properties:
                    │
        ┌───────────┼───────────┬───────────┬───────────┐
        │           │           │           │           │
        ▼           ▼           ▼           ▼           ▼
    ┌───────┐  ┌────────┐  ┌────────┐ ┌────────┐  ┌────────┐
    │posters│  │selected│  │showing │ │status  │  │inter-  │
    │       │  │Image   │  │Image   │ │Message │  │action  │
    │       │  │        │  │Picker  │ │        │  │Mode    │
    └───┬───┘  └───┬────┘  └───┬────┘ └───┬────┘  └───┬────┘
        │          │           │          │           │
        │          │           │          │           │
        ▼          ▼           ▼          ▼           ▼
    ┌─────────────────────────────────────────────────────┐
    │                    Views Observe                     │
    │                                                      │
    │  • ARViewContainer - reads posters                   │
    │  • ControlPanelView - reads all properties           │
    │  • ContentView - binds sheets                        │
    │                                                      │
    │         SwiftUI automatically re-renders             │
    │           when @Published changes                    │
    └─────────────────────────────────────────────────────┘
```

## 7. Service Communication Flow

```
┌─────────────────────────────────────────────────────────────┐
│                   ARPosterViewModel                          │
│         (Holds reference to ARSessionManager)                │
└──────────────────────────┬──────────────────────────────────┘
                           │
                           │ Calls methods:
                           │ • startSession()
                           │ • hitTestWall()
                           │
                           ▼
┌─────────────────────────────────────────────────────────────┐
│                  ARSessionManager                            │
│                (ObservableObject)                            │
│                                                              │
│  Publishes:                                                  │
│  • detectedWalls                                             │
│  • sessionState                                              │
│  • errorMessage                                              │
└──────────────────────────┬──────────────────────────────────┘
                           │
                           │ Manages:
                           │ • ARSession
                           │ • ARConfiguration
                           │
                           ▼
┌─────────────────────────────────────────────────────────────┐
│                      ARKit Framework                         │
│                                                              │
│  • World tracking                                            │
│  • Plane detection                                           │
│  • Hit testing                                               │
│  • Camera feed                                               │
│                                                              │
│        ┌─────────────────────────────┐                      │
│        │   ARSessionDelegate         │                      │
│        │   Callbacks:                │                      │
│        │   • didAdd anchors          │                      │
│        │   • didUpdate anchors       │                      │
│        │   • didRemove anchors       │                      │
│        │   • didFailWithError        │                      │
│        └─────────────────────────────┘                      │
└──────────────────────────┬──────────────────────────────────┘
                           │
                           │ Callbacks trigger
                           │
                           ▼
┌─────────────────────────────────────────────────────────────┐
│          ARSessionManager Delegate Methods                   │
│         • Process anchors                                    │
│         • Update @Published properties                       │
│         • Use Task { @MainActor } for thread safety          │
└──────────────────────────┬──────────────────────────────────┘
                           │
                           │ ViewModel observes via Combine
                           │
                           ▼
┌─────────────────────────────────────────────────────────────┐
│           ViewModel Reacts to Changes                        │
│         • Updates status messages                            │
│         • Enables/disables features                          │
└─────────────────────────────────────────────────────────────┘
```

## 8. State Transition Diagram

```
┌─────────────────────────────────────────────────────────────┐
│                    Initial State                             │
│  • posters: []                                               │
│  • selectedImage: nil                                        │
│  • interactionMode: .placement                               │
│  • status: "Tap to scan for walls"                           │
└──────────────────────────┬──────────────────────────────────┘
                           │
                           │ AR Session Starts
                           ▼
┌─────────────────────────────────────────────────────────────┐
│                 Scanning for Walls                           │
│  • status: "Looking for walls..."                            │
└──────────────────────────┬──────────────────────────────────┘
                           │
                           │ Walls Detected
                           ▼
┌─────────────────────────────────────────────────────────────┐
│               Walls Detected State                           │
│  • detectedWalls: [...]                                      │
│  • status: "Walls detected! Select an image."                │
└──────────────────────────┬──────────────────────────────────┘
                           │
                           │ Image Selected
                           ▼
┌─────────────────────────────────────────────────────────────┐
│               Ready to Place State                           │
│  • selectedImage: UIImage(...)                               │
│  • status: "Tap on a wall to place your poster"              │
└──────────────────────────┬──────────────────────────────────┘
                           │
                           │ User Taps Wall
                           ▼
┌─────────────────────────────────────────────────────────────┐
│              Poster Placed State                             │
│  • posters: [ARPoster(...)]                                  │
│  • status: "Poster placed! Tap to place another..."          │
└──────────────────────────┬──────────────────────────────────┘
                           │
         ┌─────────────────┼─────────────────┐
         │                 │                 │
         │ Select Mode     │ Place More      │ Delete All
         ▼                 ▼                 ▼
┌──────────────┐  ┌──────────────┐  ┌──────────────┐
│  Selection   │  │   Continue   │  │   Cleared    │
│    Mode      │  │   Placing    │  │    State     │
│              │  │              │  │              │
│ Can delete   │  │ Add more     │  │ Back to      │
│ individual   │  │ posters      │  │ initial      │
└──────────────┘  └──────────────┘  └──────────────┘
```

---

## Legend

- **Rectangle** ═══ Component or State
- **Arrow** ─── Data Flow or Transition
- **Diamond** ◇◇◇ Decision Point
- **@Published** Properties that trigger UI updates
- **Task { @MainActor }** Thread-safe async operation

---

## Key Observations

1. **Unidirectional Data Flow**: Data flows from Service → ViewModel → View
2. **Reactive Updates**: All UI changes triggered by @Published property changes
3. **Clear Boundaries**: Each layer has distinct responsibilities
4. **Thread Safety**: MainActor isolation prevents race conditions
5. **Testability**: ViewModels can be tested without UI or AR hardware
