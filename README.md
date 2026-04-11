# Snake Game for iOS

A classic Snake game built with SwiftUI as a first iOS app project.

## Features

- Swipe gesture controls (swipe anywhere on screen)
- On-screen D-pad (toggle with the gamepad icon)
- Dark neon theme optimized for OLED displays
- Haptic feedback on food pickup and game over
- Persistent high score across sessions
- Auto-pause when app goes to background

## Architecture

The app is 3 Swift files with no third-party dependencies:

```
SnakeGame/
├── SnakeGameApp.swift    # App entry point
├── GameModel.swift       # Game logic (snake, grid, collisions, score)
├── GameView.swift        # UI rendering, controls, haptics, game loop
└── Assets.xcassets/      # App icon and colors
```

### GameModel

The game model manages all state and logic:

- **Grid**: 20 columns x 30 rows
- **Snake**: Array of `Position` structs — head is index 0, grows when food is eaten
- **Direction**: Enum with 180-degree turn prevention (can't reverse into yourself)
- **Collision**: Wall boundaries and self-intersection both trigger game over
- **Food**: Randomly placed on an unoccupied cell after each pickup
- **Score**: +1 per food eaten; high score saved to `UserDefaults`

Uses Swift's `@Observable` macro so SwiftUI automatically re-renders when state changes.

### GameView

Renders the game board using SwiftUI `Canvas` for smooth performance. Runs a `Timer` at ~8 ticks/second (0.12s interval) to advance the game. Handles both swipe gestures and D-pad button input, feeding them into the same `changeDirection()` method on the model.

## Requirements

- **macOS** with Xcode 15.4+ installed
- **iOS 18.0+** deployment target
- No paid Apple Developer account needed for simulator testing

## Build and Run (Simulator)

### Option A: Xcode GUI

1. Open `SnakeGame.xcodeproj` in Xcode
2. Select **iPhone 17 Pro Max** (or any iPhone) as the run destination
3. Press **Cmd+R** to build and run

### Option B: Command Line

```bash
# Build
xcodebuild -scheme SnakeGame \
  -destination 'platform=iOS Simulator,name=iPhone 17 Pro Max' \
  build

# Boot simulator, install, and launch
xcrun simctl boot "iPhone 17 Pro Max"
xcrun simctl install "iPhone 17 Pro Max" \
  ~/Library/Developer/Xcode/DerivedData/SnakeGame-*/Build/Products/Debug-iphonesimulator/SnakeGame.app
xcrun simctl launch "iPhone 17 Pro Max" com.vaazee.SnakeGame
```

## Install on Your iPhone

You don't need a paid Apple Developer account — a free Apple ID works for personal device testing.

### Step 1: Set up signing in Xcode

1. Open `SnakeGame.xcodeproj` in Xcode
2. Click the **SnakeGame** project in the left sidebar
3. Select the **SnakeGame** target, go to the **Signing & Capabilities** tab
4. Check **Automatically manage signing**
5. Under **Team**, click the dropdown and select **Add an Account...**
6. Sign in with your Apple ID
7. Select your **Personal Team** from the dropdown

### Step 2: Trust your developer profile on iPhone

The first time you install an app from Xcode, your iPhone will block it. To fix this:

1. On your iPhone, go to **Settings > General > VPN & Device Management**
2. Tap your Apple ID under **Developer App**
3. Tap **Trust** and confirm

### Step 3: Build and run on device

1. Connect your iPhone to your Mac via **USB cable** (first time) or use **Wi-Fi** after pairing
2. In Xcode, select your iPhone from the run destination dropdown (top bar)
3. Press **Cmd+R** to build and install

> **Note**: With a free Apple ID, the app expires after 7 days. Just re-run from Xcode to reinstall. A paid Apple Developer account ($99/year) removes this limit and allows App Store publishing.

## Playing the Game

- **Start**: Tap "TAP TO START"
- **Control the snake**: Swipe in any direction, or tap the D-pad arrows
- **Toggle D-pad**: Tap the gamepad icon in the top-right corner
- **Eat food** (red squares) to grow and score points
- **Avoid** walls and your own tail
- **Game over**: Tap "PLAY AGAIN" to restart

## Customization

| What | Where | Default |
|---|---|---|
| Game speed | `GameView.swift` → `startTimer()` interval | `0.12` seconds |
| Grid size | `GameModel.swift` → `GameModel.init()` | 20 x 30 |
| Colors | `GameView.swift` → top of struct | Neon green / red |
