//
//  PhantomTrailGameView.swift
//  DF794
//

import SwiftUI

struct GridPosition: Equatable, Hashable {
    let row: Int
    let col: Int
    
    var key: String { "\(row),\(col)" }
}

struct PhantomTrailGameView: View {
    @ObservedObject var gameState: GameStateManager
    let difficulty: Difficulty
    let level: Int
    
    @Environment(\.presentationMode) private var presentationMode
    
    // Grid configuration
    private var gridSize: Int {
        switch difficulty {
        case .easy: return 3 + min(level - 1, 2)
        case .normal: return 4 + min(level - 1, 2)
        case .hard: return 5 + min(level - 1, 2)
        }
    }
    
    private var pathLength: Int {
        switch difficulty {
        case .easy: return 3 + level
        case .normal: return 4 + level
        case .hard: return 5 + level
        }
    }
    
    private var revealDuration: Double {
        switch difficulty {
        case .easy: return 2.5 - Double(level - 1) * 0.1
        case .normal: return 2.0 - Double(level - 1) * 0.1
        case .hard: return 1.5 - Double(level - 1) * 0.08
        }
    }
    
    private var allowedMistakes: Int {
        switch difficulty {
        case .easy: return 3
        case .normal: return 2
        case .hard: return 1
        }
    }
    
    // Game state
    @State private var gamePhase: GamePhase = .ready
    @State private var correctPath: [GridPosition] = []
    @State private var playerPath: [GridPosition] = []
    @State private var revealedTiles: Set<String> = []
    @State private var selectedTiles: Set<String> = []
    @State private var wrongTiles: Set<String> = []
    @State private var mistakes = 0
    @State private var currentRound = 1
    @State private var totalRounds = 3
    @State private var showResult = false
    @State private var isFlawless = true
    @State private var distractorTiles: Set<String> = []
    @State private var animateDistractors = false
    
    enum GamePhase {
        case ready
        case revealing
        case playing
        case success
        case failed
        case completed
    }
    
    var body: some View {
        ZStack {
            // Background
            Color("PrimaryBackground")
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Header
                headerView
                
                Spacer()
                
                // Game info
                gameInfoView
                
                // Grid
                gridView
                    .padding(.vertical, 20)
                
                // Instructions
                Text(instructionText)
                    .font(.system(size: 16, weight: .medium, design: .rounded))
                    .foregroundColor(.white.opacity(0.7))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 20)
                
                Spacer()
                
                // Action button
                if gamePhase == .ready {
                    actionButton
                }
                
                Spacer(minLength: 40)
            }
            .padding(.horizontal, 20)
            
            // Result overlay
            if showResult {
                resultOverlay
            }
        }
        .navigationBarHidden(true)
        .onAppear {
            setupRound()
        }
    }
    
    // MARK: - Header
    
    private var headerView: some View {
        HStack {
            Button(action: { presentationMode.wrappedValue.dismiss() }) {
                ZStack {
                    Circle()
                        .fill(Color.white.opacity(0.1))
                        .frame(width: 44, height: 44)
                    
                    Image(systemName: "xmark")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.white)
                }
            }
            
            Spacer()
            
            VStack(spacing: 2) {
                Text("Level \(level)")
                    .font(.system(size: 18, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                
                Text("Round \(currentRound)/\(totalRounds)")
                    .font(.system(size: 13, weight: .medium, design: .rounded))
                    .foregroundColor(.white.opacity(0.6))
            }
            
            Spacer()
            
            // Lives indicator
            HStack(spacing: 4) {
                ForEach(0..<allowedMistakes, id: \.self) { i in
                    Circle()
                        .fill(i < (allowedMistakes - mistakes) ? Color("AccentHighlight") : Color.white.opacity(0.2))
                        .frame(width: 12, height: 12)
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(
                Capsule()
                    .fill(Color.white.opacity(0.1))
            )
        }
        .padding(.top, 16)
    }
    
    // MARK: - Game Info
    
    private var gameInfoView: some View {
        HStack(spacing: 20) {
            VStack(spacing: 4) {
                Text("Path Length")
                    .font(.system(size: 12, weight: .medium, design: .rounded))
                    .foregroundColor(.white.opacity(0.6))
                
                Text("\(pathLength)")
                    .font(.system(size: 24, weight: .bold, design: .rounded))
                    .foregroundColor(Color("GoldDetail"))
            }
            
            Rectangle()
                .fill(Color.white.opacity(0.2))
                .frame(width: 1, height: 40)
            
            VStack(spacing: 4) {
                Text("Selected")
                    .font(.system(size: 12, weight: .medium, design: .rounded))
                    .foregroundColor(.white.opacity(0.6))
                
                Text("\(playerPath.count)/\(pathLength)")
                    .font(.system(size: 24, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
            }
        }
        .padding(.vertical, 16)
        .padding(.horizontal, 32)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.white.opacity(0.08))
        )
    }
    
    // MARK: - Grid View
    
    private var gridView: some View {
        GeometryReader { geometry in
            let availableWidth = min(geometry.size.width, 400)
            let spacing: CGFloat = 8
            let tileSize = (availableWidth - CGFloat(gridSize - 1) * spacing) / CGFloat(gridSize)
            
            LazyVGrid(
                columns: Array(repeating: GridItem(.fixed(tileSize), spacing: spacing), count: gridSize),
                spacing: spacing
            ) {
                ForEach(0..<(gridSize * gridSize), id: \.self) { index in
                    let row = index / gridSize
                    let col = index % gridSize
                    let key = "\(row),\(col)"
                    
                    tileView(row: row, col: col, key: key, size: tileSize)
                }
            }
            .frame(maxWidth: .infinity)
        }
        .frame(height: min(UIScreen.main.bounds.width - 40, 400))
    }
    
    private func tileView(row: Int, col: Int, key: String, size: CGFloat) -> some View {
        let isRevealed = revealedTiles.contains(key)
        let isSelected = selectedTiles.contains(key)
        let isWrong = wrongTiles.contains(key)
        let isDistractor = distractorTiles.contains(key) && animateDistractors
        
        return Button(action: {
            handleTileTap(row: row, col: col)
        }) {
            ZStack {
                RoundedRectangle(cornerRadius: 8)
                    .fill(tileColor(isRevealed: isRevealed, isSelected: isSelected, isWrong: isWrong, isDistractor: isDistractor))
                    .frame(width: size, height: size)
                
                if isSelected && !isWrong {
                    let position = GridPosition(row: row, col: col)
                    if let index = playerPath.firstIndex(of: position) {
                        Text("\(index + 1)")
                            .font(.system(size: size * 0.4, weight: .bold, design: .rounded))
                            .foregroundColor(Color("PrimaryBackground"))
                    }
                }
                
                if isWrong {
                    Image(systemName: "xmark")
                        .font(.system(size: size * 0.4, weight: .bold))
                        .foregroundColor(.white)
                }
            }
        }
        .disabled(gamePhase != .playing || isSelected || isWrong)
        .animation(.easeInOut(duration: 0.2), value: isRevealed)
        .animation(.easeInOut(duration: 0.2), value: isSelected)
        .animation(.easeInOut(duration: 0.2), value: isWrong)
    }
    
    private func tileColor(isRevealed: Bool, isSelected: Bool, isWrong: Bool, isDistractor: Bool) -> Color {
        if isWrong {
            return Color("AccentHighlight")
        } else if isSelected {
            return Color("GoldDetail")
        } else if isRevealed {
            return Color("GoldDetail").opacity(0.6)
        } else if isDistractor {
            return Color("AccentHighlight").opacity(0.3)
        } else {
            return Color.white.opacity(0.12)
        }
    }
    
    private var instructionText: String {
        switch gamePhase {
        case .ready:
            return "Tap START to reveal the hidden path"
        case .revealing:
            return "Watch carefully..."
        case .playing:
            return "Select the tiles in order!"
        case .success:
            return "Perfect! Path found!"
        case .failed:
            return "Wrong tile!"
        case .completed:
            return ""
        }
    }
    
    // MARK: - Action Button
    
    private var actionButton: some View {
        Button(action: startReveal) {
            Text("START")
                .font(.system(size: 20, weight: .bold, design: .rounded))
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 60)
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(Color("AccentHighlight"))
                        .shadow(color: Color("AccentHighlight").opacity(0.4), radius: 15, x: 0, y: 8)
                )
        }
    }
    
    // MARK: - Result Overlay
    
    private var resultOverlay: some View {
        ZStack {
            Color.black.opacity(0.8)
                .ignoresSafeArea()
            
            VStack(spacing: 24) {
                // Icon
                ZStack {
                    Circle()
                        .fill(mistakes < allowedMistakes ? Color.green.opacity(0.2) : Color.red.opacity(0.2))
                        .frame(width: 100, height: 100)
                    
                    Image(systemName: mistakes < allowedMistakes ? "checkmark.circle.fill" : "xmark.circle.fill")
                        .font(.system(size: 50))
                        .foregroundColor(mistakes < allowedMistakes ? .green : Color("AccentHighlight"))
                }
                
                // Title
                Text(mistakes < allowedMistakes ? "Level Complete!" : "Try Again")
                    .font(.system(size: 28, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                
                // Flawless indicator
                if mistakes < allowedMistakes && isFlawless {
                    HStack(spacing: 6) {
                        Image(systemName: "star.fill")
                            .foregroundColor(Color("GoldDetail"))
                        Text("Flawless!")
                            .foregroundColor(Color("GoldDetail"))
                    }
                    .font(.system(size: 16, weight: .semibold, design: .rounded))
                }
                
                // Buttons
                VStack(spacing: 12) {
                    Button(action: {
                        presentationMode.wrappedValue.dismiss()
                    }) {
                        Text("Continue")
                            .font(.system(size: 17, weight: .semibold, design: .rounded))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 52)
                            .background(
                                RoundedRectangle(cornerRadius: 14)
                                    .fill(Color("AccentHighlight"))
                            )
                    }
                    
                    if mistakes >= allowedMistakes {
                        Button(action: restartGame) {
                            Text("Try Again")
                                .font(.system(size: 17, weight: .semibold, design: .rounded))
                                .foregroundColor(.white.opacity(0.9))
                                .frame(maxWidth: .infinity)
                                .frame(height: 52)
                                .background(
                                    RoundedRectangle(cornerRadius: 14)
                                        .fill(Color.white.opacity(0.1))
                                )
                        }
                    }
                }
            }
            .padding(32)
            .background(
                RoundedRectangle(cornerRadius: 24)
                    .fill(Color("PrimaryBackground"))
            )
            .padding(.horizontal, 32)
        }
    }
    
    // MARK: - Game Logic
    
    private func setupRound() {
        totalRounds = 2 + level
        generatePath()
    }
    
    private func generatePath() {
        correctPath = []
        playerPath = []
        revealedTiles = []
        selectedTiles = []
        wrongTiles = []
        distractorTiles = []
        
        // Generate a valid connected path
        var path: [GridPosition] = []
        var visited: Set<String> = []
        
        // Start from a random position
        let startRow = Int.random(in: 0..<gridSize)
        let startCol = Int.random(in: 0..<gridSize)
        let startPos = GridPosition(row: startRow, col: startCol)
        path.append(startPos)
        visited.insert(startPos.key)
        
        // Generate path using random walk
        while path.count < pathLength {
            let current = path.last!
            var neighbors: [GridPosition] = []
            
            // Get valid neighbors
            let directions = [(-1, 0), (1, 0), (0, -1), (0, 1), (-1, -1), (-1, 1), (1, -1), (1, 1)]
            for dir in directions {
                let newRow = current.row + dir.0
                let newCol = current.col + dir.1
                let newPos = GridPosition(row: newRow, col: newCol)
                
                if newRow >= 0 && newRow < gridSize && newCol >= 0 && newCol < gridSize && !visited.contains(newPos.key) {
                    neighbors.append(newPos)
                }
            }
            
            if neighbors.isEmpty {
                // Dead end, regenerate
                path = []
                visited = []
                let newStartRow = Int.random(in: 0..<gridSize)
                let newStartCol = Int.random(in: 0..<gridSize)
                let newStartPos = GridPosition(row: newStartRow, col: newStartCol)
                path.append(newStartPos)
                visited.insert(newStartPos.key)
                continue
            }
            
            let next = neighbors.randomElement()!
            path.append(next)
            visited.insert(next.key)
        }
        
        correctPath = path
        
        // Generate distractor tiles for harder difficulties
        if difficulty != .easy {
            let distractorCount = difficulty == .normal ? 2 : 4
            var distractors: Set<String> = []
            
            while distractors.count < distractorCount {
                let row = Int.random(in: 0..<gridSize)
                let col = Int.random(in: 0..<gridSize)
                let key = "\(row),\(col)"
                
                if !visited.contains(key) {
                    distractors.insert(key)
                }
            }
            
            distractorTiles = distractors
        }
    }
    
    private func startReveal() {
        gamePhase = .revealing
        
        // Reveal path tiles sequentially
        for (index, tile) in correctPath.enumerated() {
            DispatchQueue.main.asyncAfter(deadline: .now() + Double(index) * 0.2) {
                withAnimation(.easeInOut(duration: 0.3)) {
                    _ = revealedTiles.insert(tile.key)
                }
            }
        }
        
        // Show distractors briefly
        if !distractorTiles.isEmpty {
            DispatchQueue.main.asyncAfter(deadline: .now() + Double(correctPath.count) * 0.2) {
                withAnimation(.easeInOut(duration: 0.3)) {
                    animateDistractors = true
                }
            }
        }
        
        // Hide after reveal duration
        DispatchQueue.main.asyncAfter(deadline: .now() + revealDuration + Double(correctPath.count) * 0.2) {
            withAnimation(.easeInOut(duration: 0.3)) {
                revealedTiles = []
                animateDistractors = false
            }
            gamePhase = .playing
        }
    }
    
    private func handleTileTap(row: Int, col: Int) {
        guard gamePhase == .playing else { return }
        
        let expectedIndex = playerPath.count
        let expectedTile = correctPath[expectedIndex]
        let tappedPosition = GridPosition(row: row, col: col)
        
        if tappedPosition == expectedTile {
            // Correct tile
            playerPath.append(tappedPosition)
            _ = selectedTiles.insert(tappedPosition.key)
            
            if playerPath.count == correctPath.count {
                // Round complete
                gamePhase = .success
                
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
                    if currentRound < totalRounds {
                        currentRound += 1
                        generatePath()
                        gamePhase = .ready
                    } else {
                        completeLevel()
                    }
                }
            }
        } else {
            // Wrong tile
            mistakes += 1
            isFlawless = false
            _ = wrongTiles.insert(tappedPosition.key)
            
            if mistakes >= allowedMistakes {
                gamePhase = .failed
                gameState.resetStreak()
                
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                    showResult = true
                }
            } else {
                // Show correct path briefly and restart round
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                    withAnimation(.easeInOut(duration: 0.3)) {
                        for tile in correctPath {
                            _ = revealedTiles.insert(tile.key)
                        }
                    }
                }
                
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                    generatePath()
                    gamePhase = .ready
                }
            }
        }
    }
    
    private func completeLevel() {
        gamePhase = .completed
        gameState.completeLevel(game: .phantomTrail, difficulty: difficulty, level: level, flawless: isFlawless)
        showResult = true
    }
    
    private func restartGame() {
        showResult = false
        mistakes = 0
        currentRound = 1
        isFlawless = true
        gamePhase = .ready
        setupRound()
    }
}

#Preview {
    PhantomTrailGameView(
        gameState: GameStateManager.shared,
        difficulty: .easy,
        level: 1
    )
}
