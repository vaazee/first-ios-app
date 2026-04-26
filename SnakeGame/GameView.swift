import SwiftUI

struct GameView: View {
    @State private var game = GameModel()
    @State private var timer: Timer?
    @State private var showDPad = true
    @State private var showQuitConfirmation = false
    @Environment(\.scenePhase) private var scenePhase

    // Neon color theme
    private let snakeHeadColor = Color(red: 0.0, green: 1.0, blue: 0.4)
    private let snakeBodyColor = Color(red: 0.0, green: 0.8, blue: 0.3)
    private let foodColor = Color(red: 1.0, green: 0.2, blue: 0.3)
    private let gridLineColor = Color.white.opacity(0.05)
    private let backgroundColor = Color(red: 0.05, green: 0.05, blue: 0.1)

    var body: some View {
        ZStack {
            backgroundColor.ignoresSafeArea()

            VStack(spacing: 0) {
                scoreBar
                    .padding(.horizontal)
                    .padding(.top, 8)

                Spacer(minLength: 8)

                gameBoard
                    .padding(.horizontal, 8)

                Spacer(minLength: 8)

                if showDPad && game.state == .playing {
                    dPad
                        .padding(.bottom, 16)
                }

                if game.state != .playing {
                    Spacer(minLength: 40)
                }
            }

            // Overlays
            if game.state == .waiting {
                startOverlay
            } else if game.state == .gameOver {
                gameOverOverlay
            }
        }
        .preferredColorScheme(.dark)
        .statusBarHidden(game.state == .playing)
        .gesture(swipeGesture)
        .onChange(of: scenePhase) { _, newPhase in
            if newPhase != .active && game.state == .playing {
                stopTimer()
            } else if newPhase == .active && game.state == .playing {
                startTimer()
            }
        }
        .confirmationDialog(
            "Quit to menu?",
            isPresented: $showQuitConfirmation,
            titleVisibility: .visible
        ) {
            Button("Quit", role: .destructive) {
                game.quitToMenu()
            }
            Button("Keep Playing", role: .cancel) {
                if game.state == .playing {
                    startTimer()
                }
            }
        } message: {
            Text("Your current game will end.")
        }
    }

    // MARK: - Score Bar

    private var scoreBar: some View {
        HStack {
            Label("\(game.score)", systemImage: "apple.logo")
                .font(.title2.bold())
                .foregroundStyle(foodColor)

            Spacer()

            if game.state == .playing {
                HStack(spacing: 20) {
                    Button {
                        stopTimer()
                        showQuitConfirmation = true
                    } label: {
                        Image(systemName: "house.fill")
                            .font(.title3)
                            .foregroundStyle(.white.opacity(0.6))
                    }
                    Button {
                        showDPad.toggle()
                    } label: {
                        Image(systemName: showDPad ? "gamecontroller.fill" : "gamecontroller")
                            .font(.title3)
                            .foregroundStyle(.white.opacity(0.6))
                    }
                }
            }

            Spacer()

            Label("\(game.highScore)", systemImage: "trophy.fill")
                .font(.title2.bold())
                .foregroundStyle(.yellow)
        }
    }

    // MARK: - Game Board

    private var gameBoard: some View {
        GeometryReader { geo in
            let cellSize = min(
                geo.size.width / CGFloat(game.columns),
                geo.size.height / CGFloat(game.rows)
            )
            let boardWidth = cellSize * CGFloat(game.columns)
            let boardHeight = cellSize * CGFloat(game.rows)

            Canvas { context, _ in
                // Grid lines
                for col in 0...game.columns {
                    let x = CGFloat(col) * cellSize
                    context.stroke(
                        Path { p in
                            p.move(to: CGPoint(x: x, y: 0))
                            p.addLine(to: CGPoint(x: x, y: boardHeight))
                        },
                        with: .color(gridLineColor),
                        lineWidth: 0.5
                    )
                }
                for row in 0...game.rows {
                    let y = CGFloat(row) * cellSize
                    context.stroke(
                        Path { p in
                            p.move(to: CGPoint(x: 0, y: y))
                            p.addLine(to: CGPoint(x: boardWidth, y: y))
                        },
                        with: .color(gridLineColor),
                        lineWidth: 0.5
                    )
                }

                // Food with glow
                let foodRect = CGRect(
                    x: CGFloat(game.food.x) * cellSize + 1,
                    y: CGFloat(game.food.y) * cellSize + 1,
                    width: cellSize - 2,
                    height: cellSize - 2
                )
                context.fill(
                    RoundedRectangle(cornerRadius: cellSize * 0.3).path(in: foodRect),
                    with: .color(foodColor)
                )

                // Snake
                for (index, segment) in game.snake.enumerated() {
                    let rect = CGRect(
                        x: CGFloat(segment.x) * cellSize + 1,
                        y: CGFloat(segment.y) * cellSize + 1,
                        width: cellSize - 2,
                        height: cellSize - 2
                    )
                    let color = index == 0 ? snakeHeadColor : snakeBodyColor.opacity(1.0 - Double(index) * 0.015)
                    let cornerRadius = index == 0 ? cellSize * 0.35 : cellSize * 0.25
                    context.fill(
                        RoundedRectangle(cornerRadius: cornerRadius).path(in: rect),
                        with: .color(color)
                    )
                }
            }
            .frame(width: boardWidth, height: boardHeight)
            .background(Color.black.opacity(0.3))
            .clipShape(RoundedRectangle(cornerRadius: 8))
            .overlay(RoundedRectangle(cornerRadius: 8).stroke(snakeBodyColor.opacity(0.3), lineWidth: 1))
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }

    // MARK: - D-Pad

    private var dPad: some View {
        VStack(spacing: 4) {
            dPadButton(direction: .up, icon: "chevron.up")
            HStack(spacing: 40) {
                dPadButton(direction: .left, icon: "chevron.left")
                dPadButton(direction: .right, icon: "chevron.right")
            }
            dPadButton(direction: .down, icon: "chevron.down")
        }
        .opacity(0.6)
    }

    private func dPadButton(direction: Direction, icon: String) -> some View {
        Button {
            game.changeDirection(direction)
            hapticLight()
        } label: {
            Image(systemName: icon)
                .font(.title.bold())
                .foregroundStyle(.white)
                .frame(width: 56, height: 56)
                .background(Circle().fill(.white.opacity(0.1)))
        }
    }

    // MARK: - Swipe Gesture

    private var swipeGesture: some Gesture {
        DragGesture(minimumDistance: 20)
            .onEnded { value in
                let dx = value.translation.width
                let dy = value.translation.height

                if abs(dx) > abs(dy) {
                    game.changeDirection(dx > 0 ? .right : .left)
                } else {
                    game.changeDirection(dy > 0 ? .down : .up)
                }
            }
    }

    // MARK: - Overlays

    private var startOverlay: some View {
        VStack(spacing: 20) {
            Text("SNAKE")
                .font(.system(size: 52, weight: .black, design: .rounded))
                .foregroundStyle(snakeHeadColor)

            Text("Swipe or use D-pad to control")
                .font(.callout)
                .foregroundStyle(.white.opacity(0.6))

            difficultyPicker
            speedPicker

            Button {
                game.startGame()
                startTimer()
            } label: {
                Text("TAP TO START")
                    .font(.title3.bold())
                    .foregroundStyle(.black)
                    .padding(.horizontal, 40)
                    .padding(.vertical, 14)
                    .background(snakeHeadColor)
                    .clipShape(Capsule())
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(.ultraThinMaterial.opacity(0.8))
    }

    private var gameOverOverlay: some View {
        VStack(spacing: 16) {
            Text("GAME OVER")
                .font(.system(size: 40, weight: .black, design: .rounded))
                .foregroundStyle(foodColor)

            Text("Score: \(game.score)")
                .font(.title2.bold())
                .foregroundStyle(.white)

            if game.score >= game.highScore && game.score > 0 {
                Text("NEW HIGH SCORE!")
                    .font(.headline)
                    .foregroundStyle(.yellow)
            }

            difficultyPicker
            speedPicker

            Button {
                game.startGame()
                startTimer()
            } label: {
                Text("PLAY AGAIN")
                    .font(.title3.bold())
                    .foregroundStyle(.black)
                    .padding(.horizontal, 40)
                    .padding(.vertical, 14)
                    .background(snakeHeadColor)
                    .clipShape(Capsule())
            }
            .padding(.top, 8)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(.ultraThinMaterial.opacity(0.8))
    }

    // MARK: - Settings Pickers

    private var difficultyPicker: some View {
        Picker("Difficulty", selection: $game.difficulty) {
            ForEach(Difficulty.allCases, id: \.self) { difficulty in
                Text(difficulty.label).tag(difficulty)
            }
        }
        .pickerStyle(.segmented)
        .frame(width: 200)
        .padding(.top, 4)
    }

    private var speedPicker: some View {
        VStack(spacing: 4) {
            Text("Speed: \(game.speed)")
                .font(.subheadline.bold())
                .foregroundStyle(.white.opacity(0.8))
            HStack(spacing: 12) {
                Text("1").font(.caption).foregroundStyle(.white.opacity(0.4))
                Slider(value: Binding(
                    get: { Double(game.speed) },
                    set: { game.speed = Int($0) }
                ), in: 1...10, step: 1)
                .tint(snakeHeadColor)
                .frame(width: 180)
                Text("10").font(.caption).foregroundStyle(.white.opacity(0.4))
            }
        }
    }

    // MARK: - Timer

    private func startTimer() {
        stopTimer()
        timer = Timer.scheduledTimer(withTimeInterval: game.tickInterval, repeats: true) { _ in
            let ateFoodBefore = game.food
            game.tick()

            if game.food != ateFoodBefore {
                hapticLight()
            }
            if game.state == .gameOver {
                hapticHeavy()
                stopTimer()
            }
        }
    }

    private func stopTimer() {
        timer?.invalidate()
        timer = nil
    }

    // MARK: - Haptics

    private func hapticLight() {
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
    }

    private func hapticHeavy() {
        UINotificationFeedbackGenerator().notificationOccurred(.error)
    }
}

#Preview {
    GameView()
}
