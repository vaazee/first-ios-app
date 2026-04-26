import Foundation

struct Position: Equatable, Hashable {
    var x: Int
    var y: Int
}

enum Direction {
    case up, down, left, right

    var opposite: Direction {
        switch self {
        case .up: return .down
        case .down: return .up
        case .left: return .right
        case .right: return .left
        }
    }
}

enum Difficulty: String, CaseIterable {
    case easy
    case normal

    var label: String {
        switch self {
        case .easy: return "Easy"
        case .normal: return "Normal"
        }
    }

    var highScoreKey: String {
        return "highScore_\(rawValue)"
    }
}

enum GameState {
    case waiting    // Before first game
    case playing
    case gameOver
}

@Observable
class GameModel {
    let columns: Int
    let rows: Int

    var snake: [Position] = []
    var food: Position = Position(x: 0, y: 0)
    var direction: Direction = .right
    var nextDirection: Direction = .right
    var score: Int = 0
    var highScore: Int = 0
    var state: GameState = .waiting
    var difficulty: Difficulty = .normal
    var speed: Int = 5

    var tickInterval: TimeInterval {
        // Speed 1 = 0.40s/block (toddler slowest), 5 = 0.12s, 10 = 0.05s.
        // Two linear segments so the slow end has more granularity.
        if speed <= 5 {
            return 0.40 - Double(speed - 1) * 0.07
        } else {
            return 0.12 - Double(speed - 5) * 0.014
        }
    }

    init(columns: Int = 20, rows: Int = 30) {
        self.columns = columns
        self.rows = rows
        self.highScore = UserDefaults.standard.integer(forKey: Difficulty.normal.highScoreKey)
        resetGame()
    }

    func resetGame() {
        let midX = columns / 2
        let midY = rows / 2
        snake = [
            Position(x: midX, y: midY),
            Position(x: midX - 1, y: midY),
            Position(x: midX - 2, y: midY),
        ]
        direction = .right
        nextDirection = .right
        score = 0
        spawnFood()
    }

    func startGame() {
        highScore = UserDefaults.standard.integer(forKey: difficulty.highScoreKey)
        resetGame()
        state = .playing
    }

    func quitToMenu() {
        state = .waiting
        resetGame()
    }

    func changeDirection(_ newDirection: Direction) {
        // Prevent 180-degree turns
        if newDirection.opposite != direction {
            nextDirection = newDirection
        }
    }

    func tick() {
        guard state == .playing else { return }

        direction = nextDirection

        let head = snake[0]
        var newHead: Position

        switch direction {
        case .up:    newHead = Position(x: head.x, y: head.y - 1)
        case .down:  newHead = Position(x: head.x, y: head.y + 1)
        case .left:  newHead = Position(x: head.x - 1, y: head.y)
        case .right: newHead = Position(x: head.x + 1, y: head.y)
        }

        // Wall collision: wrap in easy mode, end game in normal mode
        if newHead.x < 0 || newHead.x >= columns || newHead.y < 0 || newHead.y >= rows {
            if difficulty == .easy {
                newHead.x = (newHead.x + columns) % columns
                newHead.y = (newHead.y + rows) % rows
            } else {
                endGame()
                return
            }
        }

        // Check self collision
        if snake.contains(newHead) {
            endGame()
            return
        }

        snake.insert(newHead, at: 0)

        // Check food
        if newHead == food {
            score += 1
            spawnFood()
        } else {
            snake.removeLast()
        }
    }

    private func endGame() {
        state = .gameOver
        if score > highScore {
            highScore = score
            UserDefaults.standard.set(highScore, forKey: difficulty.highScoreKey)
        }
    }

    private func spawnFood() {
        let snakeSet = Set(snake)
        var newFood: Position
        repeat {
            newFood = Position(
                x: Int.random(in: 0..<columns),
                y: Int.random(in: 0..<rows)
            )
        } while snakeSet.contains(newFood)
        food = newFood
    }
}
