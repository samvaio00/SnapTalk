# TaskSnap - AI Agent Project Documentation

## Project Overview

**TaskSnap** is an iOS visual task management app designed specifically for users with ADHD (Attention Deficit Hyperactivity Disorder). The app has progressed from specification to a fully functional MVP.

- **Project Type**: iOS Application (Swift/SwiftUI)
- **Platform**: iOS 17.6+ (iPhone/iPad)
- **Target Audience**: Adults with ADHD, visual learners, individuals with executive function challenges
- **Tagline**: "Capture Your Chaos. See Your Success."

## Project Structure

```
/Users/warnergears/Documents/Projects/SnapTask/
├── AGENTS.md                          # This file - AI agent project documentation
├── README.md                          # Project readme
├── TaskSnap/                          # Main Xcode project
│   ├── TaskSnap.xcodeproj/           # Xcode project files
│   ├── TaskSnap/
│   │   ├── Views/                    # SwiftUI view files
│   │   ├── ViewModels/               # Observable objects
│   │   ├── Models/                   # CoreData entities & structs
│   │   ├── Services/                 # Business logic services
│   │   ├── Utils/                    # Utilities & helpers
│   │   ├── Assets.xcassets/          # Images & colors
│   │   ├── Resources/Animations/     # MP4 video animations
│   │   └── TaskSnap.xcdatamodeld/    # CoreData model
│   └── TaskSnapWidgets/              # Widget extension
├── docs/
│   └── animations/                   # Source animation videos
└── docs/                             # Documentation
```

## Technology Stack (Implemented)

| Component | Technology |
|-----------|------------|
| **Language** | Swift 6.0 |
| **UI Framework** | SwiftUI |
| **Local Storage** | Core Data |
| **Sync** | CloudKit (optional, enabled in Settings) |
| **AI/ML** | Vision Framework + MobileNetV3 |
| **Widgets** | WidgetKit |
| **Build** | Xcode 16+ |

## Core Features (Implemented)

### Phase 1 (MVP) - COMPLETE
- ✅ **Lock Screen Widgets**: One-tap photo capture
- ✅ **Dopamine Dashboard**: Kanban-style visual task board (To Do / Doing / Done)
- ✅ **Photo Tasks**: Before/after photo capture
- ✅ **Victory View**: Before-and-after photo comparison
- ✅ **Achievement System**: Pattern-based rewards
- ✅ **Streak Tracking**: Visual plant growth
- ✅ **8 Celebration Animations**: MP4 video animations with fallback
- ✅ **Focus Mode**: Virtual body doubling room
- ✅ **Analytics**: Task completion insights
- ✅ **More Menu**: Consolidated Awards, Stats, Settings
- ✅ **Consolidated Tab Bar**: Tasks, Streak, Focus, Shared, More

### UI Improvements
- ✅ Neon color scheme (Cyan, Pink, Green)
- ✅ Decluttered tab bar with More menu
- ✅ Launch screen with branding
- ✅ Loading states
- ✅ Error handling

### Performance
- ✅ Fast startup (CloudKit loads async)
- ✅ Video animations (no lag)
- ✅ Background CoreData operations

## Known Issues

| Issue | Status | Notes |
|-------|--------|-------|
| Empty color names in logs | ⚠️ Minor | Some UI elements have empty color strings - doesn't affect functionality |
| CloudKit push notifications | ⚠️ Optional | Background mode not configured - sync still works |
| Portrait video animations | ✅ Fixed | Now respects device orientation |
| Daily goal animation | ✅ Fixed | Only plays once per day |

## Recent Changes

### Latest Build
- Fixed video animations to show full content (resizeAspect)
- Daily goal animation now only plays once per day
- Test animation button plays random animation
- Improved app startup time (async CloudKit)
- Added LaunchScreen.storyboard
- Consolidated tab bar (4 main + More menu)
- Neon color updates (todo/doing/done)

## Build Instructions

```bash
cd /Users/warnergears/Documents/Projects/SnapTask/TaskSnap
xcodebuild -project TaskSnap.xcodeproj -scheme TaskSnap -configuration Debug -sdk iphoneos -destination 'generic/platform=iOS' build
```

Deploy to device:
```bash
xcrun devicectl device install app --device <device-id> <path-to-.app>
```

## Key Files

| Purpose | File |
|---------|------|
| Main app entry | `TaskSnap/TaskSnap/TaskSnapApp.swift` |
| Animation system | `TaskSnap/TaskSnap/Views/AnimationView.swift` |
| Dashboard UI | `TaskSnap/TaskSnap/Views/DashboardView.swift` |
| Tab bar | `TaskSnap/TaskSnap/Views/ContentView.swift` |
| CoreData | `TaskSnap/TaskSnap/PersistenceController.swift` |
| Notifications | `TaskSnap/TaskSnap/Services/NotificationManager.swift` |

## Notes for AI Agents

- **Build System**: Xcode project with Swift 6, strict concurrency enabled
- **CoreData**: Uses NSPersistentCloudKitContainer with optional CloudKit sync
- **Animations**: 8 MP4 videos + programmatic fallback via AnimationView
- **Accessibility**: Supports Reduce Motion, High Contrast, Dynamic Type
- **Testing**: Test on physical device for camera/CloudKit features

## When Making Changes

1. Build and test on device after significant changes
2. Update this AGENTS.md with new features/fixes
3. Keep animations in `Resources/Animations/` folder
4. Follow existing SwiftUI patterns for new views
5. Use `@MainActor` for UI-related classes

## Current Status

✅ **MVP Complete and Functional** - App is buildable, installable, and usable.

Next potential enhancements:
- Apple Watch companion app
- Siri Shortcuts integration
- Additional celebration themes
- Social sharing features
