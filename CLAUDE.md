# Snake Game — iOS App

## Project Overview
A classic Snake game built as a first iOS app. SwiftUI + pure Swift, no third-party dependencies. Targets iPhone (portrait only).

## Architecture
- **SnakeGame/SnakeGameApp.swift** — App entry point (`@main`), launches `GameView`
- **SnakeGame/GameModel.swift** — All game logic: grid, snake movement, collision detection, food spawning, scoring. Uses `@Observable` macro for SwiftUI reactivity.
- **SnakeGame/GameView.swift** — All UI: Canvas-based game board rendering, swipe gesture + D-pad controls, score bar, start/game-over overlays, haptic feedback, timer-based game loop (0.12s tick).

## Key Design Decisions
- **Canvas rendering** over grid of Views — better performance for frequent redraws
- **`@Observable` (Observation framework)** instead of `ObservableObject` — modern Swift approach, no `@Published` needed
- **Single GameView file** for all UI — keeps it simple for a small app
- **`Timer.scheduledTimer`** for game loop — sufficient for Snake's low tick rate
- **High score** persisted via `UserDefaults` (key: `"highScore"`)
- **Portrait-only** orientation lock set in build settings

## Build & Run
```bash
# Build
xcodebuild -scheme SnakeGame -destination 'platform=iOS Simulator,name=iPhone 17 Pro Max' build

# Launch on simulator
xcrun simctl boot "iPhone 17 Pro Max"
xcrun simctl install "iPhone 17 Pro Max" ~/Library/Developer/Xcode/DerivedData/SnakeGame-*/Build/Products/Debug-iphonesimulator/SnakeGame.app
xcrun simctl launch "iPhone 17 Pro Max" com.vaazee.SnakeGame
```

## Common Modifications
- **Game speed**: Change `0.12` in `startTimer()` in GameView.swift (lower = faster)
- **Grid size**: Change `columns`/`rows` defaults in `GameModel.init()` (currently 20x30)
- **Colors**: All color constants are at the top of `GameView`
- **Controls**: D-pad visibility toggled via gamepad icon; swipe always active

## Bundle ID
`com.vaazee.SnakeGame`
