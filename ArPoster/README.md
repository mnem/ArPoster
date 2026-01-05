# AR Poster - iOS Augmented Reality Image Placement App

An iOS application that allows users to place and attach images to walls in their physical environment using Augmented Reality (ARKit and RealityKit).

## Architecture

This project follows the **MVVM (Model-View-ViewModel)** architectural pattern for clear separation of concerns and testability.

### Project Structure

```
ArPoster/
├── Models/
│   └── ARPoster.swift          # Data models for posters and detected walls
├── ViewModels/
│   └── ARPosterViewModel.swift # Business logic and state management
├── Views/
│   ├── ContentView.swift       # Main app view
│   ├── ARViewContainer.swift   # AR view wrapper and rendering
│   ├── ControlPanelView.swift  # UI controls overlay
│   ├── ImagePicker.swift       # Photo library picker
│   └── PosterSettingsView.swift # Poster size configuration
├── Services/
│   └── ARSessionManager.swift  # AR session management
└── AppDelegate.swift           # App lifecycle
```

### Architecture Layers

#### Models (`Models/`)
- **ARPoster**: Represents a virtual poster with image, transform, size, and metadata
- **DetectedWall**: Represents a detected vertical plane (wall) in AR space

#### ViewModels (`ViewModels/`)
- **ARPosterViewModel**: 
  - Manages the collection of placed posters
  - Handles user interactions and mode switching
  - Coordinates with ARSessionManager
  - Provides status updates to the UI

#### Views (`Views/`)
- **ContentView**: Root view composing AR view and controls
- **ARViewContainer**: UIViewRepresentable wrapper for ARView, handles rendering and gestures
- **ControlPanelView**: Overlay UI for image selection, placement, and management
- **ImagePicker**: Photo library integration using PHPickerViewController
- **PosterSettingsView**: Sheet for adjusting poster dimensions

#### Services (`Services/`)
- **ARSessionManager**: 
  - Manages ARKit session lifecycle
  - Detects and tracks vertical planes (walls)
  - Provides hit testing for wall placement
  - Publishes session state and detected walls

## Features

### Core Functionality
- ✅ **Wall Detection**: Automatically detects vertical walls in the environment
- ✅ **Image Selection**: Choose images from photo library
- ✅ **Poster Placement**: Tap on walls to place images
- ✅ **Size Customization**: Adjust poster dimensions before placement
- ✅ **Selection Mode**: Select and delete individual posters
- ✅ **Clear All**: Remove all placed posters at once

### User Interface
- Real-time status messages
- Image preview with dimensions
- Quick size presets (Portrait, Square, Landscape, Large)
- Material Design UI with glassmorphism effects
- Intuitive tap-to-place interaction

## Requirements

- iOS 15.0 or later
- iPhone or iPad with ARKit support (A9 processor or later)
- Camera permission
- Photo library access

## Usage

### Placing a Poster

1. **Launch the app** - The AR session starts automatically
2. **Scan the room** - Move your device to detect walls (status shows "Looking for walls...")
3. **Select an image** - Tap "Select Image" and choose from your photo library
4. **Adjust size (optional)** - Tap the slider icon to customize poster dimensions
5. **Place poster** - Tap on any detected wall to place your poster
6. **Repeat** - Place multiple posters with the same or different images

### Managing Posters

- **Delete individual poster**: 
  1. Switch to "Select Mode" by tapping the hand icon
  2. Tap on a poster to select it
  3. Tap "Delete Selected Poster"

- **Clear all posters**: Tap the trash icon in the control panel

- **Change image**: Tap the X on the image preview and select a new one

### Adjusting Poster Size

1. Tap the slider icon to open poster settings
2. Use sliders to adjust width and height (0.1 - 2.0 meters)
3. Or tap quick size presets:
   - Portrait (30×40 cm)
   - Square (40×40 cm)
   - Landscape (50×35 cm)
   - Large Portrait (60×90 cm)
4. Tap "Done" to apply

## Technical Details

### AR Configuration
- **Plane Detection**: Vertical planes only (walls)
- **Environment Texturing**: Automatic
- **Scene Reconstruction**: Mesh-based (when available)

### Poster Rendering
- Posters are rendered as flat planes with texture mapping
- Positioned slightly offset from walls to prevent z-fighting
- Materials use low metallic values for realistic paper/photo appearance

### State Management
- Uses Combine framework for reactive updates
- `@Published` properties for UI binding
- `@MainActor` isolation for thread safety

## Code Documentation

All functions and classes include comprehensive documentation comments:
- Purpose and behavior description
- Parameter explanations
- Return value documentation
- Usage examples where appropriate

## Permissions Required

Add these keys to your `Info.plist`:

```xml
<key>NSCameraUsageDescription</key>
<string>Camera access is required for AR wall detection and poster placement</string>

<key>NSPhotoLibraryUsageDescription</key>
<string>Photo library access is required to select images for posters</string>
```

## Future Enhancements

Potential features to add:
- Persistent poster storage (save/load sessions)
- Share poster configurations
- Custom image editing/filtering
- Frame styles and borders
- Multi-poster selection
- Undo/redo functionality
- Export AR scenes as photos/videos

## Testing

The project is structured for testability:
- ViewModels can be unit tested independently
- ARSessionManager can be mocked for testing
- Models are simple structs/classes with no dependencies

## License

Copyright © 2026 David Wagner. All rights reserved.
