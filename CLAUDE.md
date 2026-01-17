# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

Thinkers Notebook is a native iOS app for capturing and organizing thoughts through multiple content types (photos, documents, audio, video, text, scanned notebook pages, whiteboards). The app uses Firebase as its backend and supports collaborative features like comments and sharing.

## Git Workflow

- **Main branch**: `develop` - all work branches off here, no direct commits allowed
- **Release branch**: `master` - only for tagged releases after successful deployment
- Create feature branches from `develop` and submit pull requests to merge back
- After merging to `develop`, releases are created, tagged, and published via Fastlane

## Common Commands

### Build and Dependencies

```bash
# Install CocoaPods dependencies
pod install

# Always open the workspace (not the xcodeproj)
open "Thinkers Notebook.xcworkspace"

# Run SwiftLint
Pods/SwiftLint/swiftlint

# Regenerate SwiftGen code (after modifying assets/strings/storyboards)
Pods/SwiftGen/bin/swiftgen
```

### Fastlane Commands

```bash
# Sync development certificates (required for building to devices)
fastlane match development

# Register a new device for testing
fastlane register_new_device

# Build and upload to TestFlight
fastlane beta

# Bump version (must be on clean develop branch)
fastlane bump type:major    # Major version bump
fastlane bump type:minor    # Minor version bump
fastlane bump type:fix      # Patch version bump
fastlane bump type:same     # Build number only

# Release to App Store (must be on master branch)
fastlane release

# Download and upload dSYMs to Crashlytics
fastlane refresh_dsyms
```

### Environment Requirements

App Store Connect API credentials are required in environment variables for Fastlane:
- `THINKERS_APP_STORE_CONNECT_KEY_ID`
- `THINKERS_APP_STORE_CONNECT_ISSUER_ID`
- `THINKERS_APP_STORE_CONNECT_API_KEY_B64`

## Architecture

### Hybrid MVC/MVVM Pattern

The codebase uses a pragmatic hybrid approach:

**MVVM for Modern Features:**
- ViewModels conform to `ObservableObject` with `@Published` properties
- Combine framework for reactive data binding
- Examples: `MainViewModel`, `FolderViewModel`, `ActivityViewModel`, `MapViewModel`

**MVC for UIKit Controllers:**
- ViewControllers inherit from base classes (`BaseViewController`, `BaseTableViewController`)
- Controllers manage UI directly without intermediate ViewModels
- Base classes provide common functionality (Combine cancellables, web handling, logging)

### Data Layer Architecture

**Three-tier persistence:**

1. **Firestore as source of truth** - Real-time sync via snapshot listeners
2. **In-memory ViewModels** - Centralized state via `Server.mainViewModel` singleton
3. **Firebase SDK integration** - Auth, Storage, Functions, Analytics, ML Vision

**Singleton Pattern:**
```swift
Server.mainViewModel  // ObservableObject with @Published properties
Server.update         // FirestoreUpdater - write operations
Server.fetch          // FirestoreFetcher - read operations
Server.storage        // StorageUtils - media uploads
```

**Data Flow:**
```
Firestore Listener → MainViewModel (@Published) → Specific ViewModels → Views
```

All ViewModels subscribe to `Server.mainViewModel` using Combine's `.sink()` and filter/transform data for specific screens.

### Schema Versioning

Models implement `FirebaseModel` protocol with version-safe serialization:
- Each model has `schemaVersion` constant
- Separate decode functions per version (e.g., `decodeSchemaVersion1()`)
- Enables non-breaking schema migrations

### Key Modules

- **Main App Shell** - `MainTabBarController` with custom tab bar and capture menu overlay
- **Content Capture** - Audio recording/editing, image editing, text editing, document scanning
- **Note Management** - Polymorphic content types (photo, document, audio, video, text, whiteboard, scanned pages)
- **Data Organization** - Hierarchical folders with grid/list views
- **Collaboration** - Comments with rich text and image support
- **Authentication** - Multi-provider (Email, Google, Apple, Facebook)
- **Subscription** - RevenueCat integration synced with Firestore user model

### Note Content Types

The app supports polymorphic content through the `NoteContent` protocol:
- `ThinkersNoteContent` - Scanned notebook pages with transcription
- `PhotoNoteContent` - Photo collections
- `DocumentNoteContent` - PDFs with transcription
- `TextNoteContent` - Rich text (using WordPress-Aztec-iOS)
- `AudioNoteContent` - Audio files with transcription
- `VideoNoteContent` - Video files with transcription
- `WhiteboardNoteContent` - Whiteboard sketches

## Code Generation

SwiftGen generates type-safe accessors (run `Pods/SwiftGen/bin/swiftgen` after changes):

- **Strings**: `Strings.Main.notes` from `Localizable.strings`
- **Assets**: `Asset.notes.image` from `Assets.xcassets`
- **Storyboards**: Type-safe instantiation and segues

Generated files are in `Thinkers Notebook/Supporting Files/SwiftGen/Generated/`

## Key Patterns

### Property Wrappers
```swift
@UserDefault(GlobalConstants.UserDefaultKeys.interfaceListMode, defaultValue: false)
static var interfaceListMode: Bool
```

### Combine Subscriptions
```swift
private var cancellables: [AnyCancellable] = []

cancellables.append(
    Server.mainViewModel.$notes.sink { [weak self] notes in
        self?.notes = notes.filter({ $0.location != nil })
    }
)
```

### Firestore Constants
Use `FirebaseKeys` for all field names:
```swift
FirebaseKeys.Folder.userID
FirebaseKeys.Note.folderID
```

### Snapshot Listeners
Real-time sync pattern used throughout:
```swift
Firestore.firestore()
    .collection(FirebaseKeys.Collections.folders)
    .whereField(FirebaseKeys.Folder.userID, isEqualTo: UserManager.userID)
    .addSnapshotListener { [weak self] querySnapshot, error in
        guard let folders = FirestoreDecoder.foldersFrom(query: querySnapshot) else { return }
        self?.folders = folders  // Triggers UI updates via @Published
    }
```

## Project Structure

```
Thinkers Notebook/
├── Controllers/          # Feature-based ViewControllers
├── Models/              # Firestore data models with schema versioning
├── Views/               # Reusable UI components
├── SwiftUI/             # Modern SwiftUI views
├── Utils/               # Managers, helpers, extensions
├── Extensions/          # Framework extensions
├── PropertyWrappers/    # Custom property wrappers (@UserDefault)
├── Protocols/           # Protocol definitions
├── Supporting Files/    # Assets, strings, SwiftGen output
└── Scanner/             # Document scanning utilities

Widgets/                 # WidgetKit extension (shares Firebase dependencies)
```

## Dependencies

Major CocoaPods dependencies:
- **Firebase Suite** - Auth, Firestore, Storage, Functions, Analytics, Messaging, Remote Config, ML Vision
- **RevenueCat** (`Purchases 3.4.0`) - Subscription management
- **WordPress-Aztec-iOS** - Rich text editing
- **Kingfisher** - Image loading/caching
- **OpenCV2** - Document page detection
- **IQKeyboardManager** - Keyboard handling
- **SwipeCellKit** - Swipe actions
- **MessageInputBar** - Rich message input UI
- **InstantSearchClient** - Algolia search integration
- **Development**: SwiftGen, SwiftLint

## SwiftLint Configuration

Most length and complexity rules are disabled (`.swiftlint.yml`). Excluded paths: `Pods/`, `Carthage/`, `vendor/`, `fastlane/`, `.bundle/`

## Building

The project uses:
- **iOS 13.0** minimum deployment target
- **Workspace**: Always open `Thinkers Notebook.xcworkspace` (not the `.xcodeproj`)
- **Signing**: Managed via Fastlane Match (certificates stored in separate `ios-certificates` repository)
- **Two targets**: Main app + WidgetsExtension (shares Firebase dependencies for data sync)
