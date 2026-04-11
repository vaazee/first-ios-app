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

    init(columns: Int = 20, rows: Int = 30) {
        self.columns = columns
        self.rows = rows
        self.highScore = UserDefaults.standard.integer(forKey: "highScore")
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
        resetGame()
        state = .playing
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

        // Check wall collision
        if newHead.x < 0 || newHead.x >= columns || newHead.y < 0 || newHead.y >= rows {
            endGame()
            return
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
            UserDefaults.standard.set(highScore, forKey: "highScore")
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
