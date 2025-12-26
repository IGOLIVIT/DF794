//
//  CipherFlowGameView.swift
//  DF794
//

import SwiftUI

struct CipherFlowGameView: View {
    @ObservedObject var gameState: GameStateManager
    let difficulty: Difficulty
    let level: Int
    
    @Environment(\.presentationMode) private var presentationMode
    
    // Game configuration
    private var panelCount: Int {
        switch difficulty {
        case .easy: return 4
        case .normal: return 6
        case .hard: return 9
        }
    }
    
    private var sequenceLength: Int {
        switch difficulty {
        case .easy: return 3 + level
        case .normal: return 4 + level
        case .hard: return 5 + level
        }
    }
    
    private var flashDuration: Double {
        switch difficulty {
        case .easy: return 0.6 - Double(level - 1) * 0.03
        case .normal: return 0.5 - Double(level - 1) * 0.03
        case .hard: return 0.4 - Double(level - 1) * 0.02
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
    @State private var sequence: [Int] = []
    @State private var playerSequence: [Int] = []
    @State private var highlightedPanel: Int? = nil
    @State private var mistakes = 0
    @State private var currentRound = 1
    @State private var totalRounds = 3
    @State private var showResult = false
    @State private var isFlawless = true
    @State private var wrongPanel: Int? = nil
    
    // Panel colors
    private let panelColors: [Color] = [
        Color(red: 0.9, green: 0.3, blue: 0.4),
        Color(red: 0.3, green: 0.7, blue: 0.9),
        Color(red: 0.9, green: 0.7, blue: 0.2),
        Color(red: 0.4, green: 0.8, blue: 0.5),
        Color(red: 0.7, green: 0.4, blue: 0.9),
        Color(red: 0.9, green: 0.5, blue: 0.3),
        Color(red: 0.3, green: 0.6, blue: 0.8),
        Color(red: 0.8, green: 0.3, blue: 0.6),
        Color(red: 0.5, green: 0.8, blue: 0.7)
    ]
    
    enum GamePhase {
        case ready
        case showing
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
                
                // Panels grid
                panelsGrid
                    .padding(.vertical, 24)
                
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
                Text("Sequence")
                    .font(.system(size: 12, weight: .medium, design: .rounded))
                    .foregroundColor(.white.opacity(0.6))
                
                Text("\(sequenceLength)")
                    .font(.system(size: 24, weight: .bold, design: .rounded))
                    .foregroundColor(Color("GoldDetail"))
            }
            
            Rectangle()
                .fill(Color.white.opacity(0.2))
                .frame(width: 1, height: 40)
            
            VStack(spacing: 4) {
                Text("Progress")
                    .font(.system(size: 12, weight: .medium, design: .rounded))
                    .foregroundColor(.white.opacity(0.6))
                
                Text("\(playerSequence.count)/\(sequenceLength)")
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
    
    // MARK: - Panels Grid
    
    private var panelsGrid: some View {
        let columns = panelCount <= 4 ? 2 : (panelCount <= 6 ? 3 : 3)
        let gridColumns = Array(repeating: GridItem(.flexible(), spacing: 12), count: columns)
        
        return GeometryReader { geometry in
            let availableWidth = min(geometry.size.width, 350)
            let spacing: CGFloat = 12
            let panelSize = (availableWidth - CGFloat(columns - 1) * spacing) / CGFloat(columns)
            
            LazyVGrid(columns: gridColumns, spacing: spacing) {
                ForEach(0..<panelCount, id: \.self) { index in
                    panelView(index: index, size: panelSize)
                }
            }
            .frame(maxWidth: .infinity)
        }
        .frame(height: calculateGridHeight())
    }
    
    private func calculateGridHeight() -> CGFloat {
        let columns = panelCount <= 4 ? 2 : (panelCount <= 6 ? 3 : 3)
        let rows = Int(ceil(Double(panelCount) / Double(columns)))
        let panelSize: CGFloat = 100
        let spacing: CGFloat = 12
        return CGFloat(rows) * panelSize + CGFloat(rows - 1) * spacing
    }
    
    private func panelView(index: Int, size: CGFloat) -> some View {
        let isHighlighted = highlightedPanel == index
        let isWrong = wrongPanel == index
        let color = panelColors[index % panelColors.count]
        
        return Button(action: {
            handlePanelTap(index: index)
        }) {
            ZStack {
                RoundedRectangle(cornerRadius: 16)
                    .fill(
                        LinearGradient(
                            colors: [
                                isWrong ? Color.red : color,
                                isWrong ? Color.red.opacity(0.6) : color.opacity(0.6)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .opacity(isHighlighted ? 1 : 0.3)
                    .frame(width: size, height: size)
                    .shadow(
                        color: isHighlighted ? color.opacity(0.8) : Color.clear,
                        radius: isHighlighted ? 20 : 0,
                        x: 0,
                        y: 0
                    )
                
                // Inner glow
                if isHighlighted {
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(Color.white.opacity(0.5), lineWidth: 3)
                        .frame(width: size - 8, height: size - 8)
                }
                
                // Panel number for identification
                Image(systemName: panelIcon(for: index))
                    .font(.system(size: size * 0.35, weight: .medium))
                    .foregroundColor(.white.opacity(isHighlighted ? 1 : 0.4))
            }
        }
        .disabled(gamePhase != .playing)
        .scaleEffect(isHighlighted ? 1.05 : 1.0)
        .animation(.easeInOut(duration: 0.15), value: isHighlighted)
    }
    
    private func panelIcon(for index: Int) -> String {
        let icons = ["sparkle", "star.fill", "moon.fill", "sun.max.fill", "bolt.fill", "flame.fill", "drop.fill", "leaf.fill", "heart.fill"]
        return icons[index % icons.count]
    }
    
    private var instructionText: String {
        switch gamePhase {
        case .ready:
            return "Tap START to see the sequence"
        case .showing:
            return "Watch the pattern..."
        case .playing:
            return "Repeat the sequence!"
        case .success:
            return "Perfect rhythm!"
        case .failed:
            return "Wrong panel!"
        case .completed:
            return ""
        }
    }
    
    // MARK: - Action Button
    
    private var actionButton: some View {
        Button(action: startSequence) {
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
        generateSequence()
    }
    
    private func generateSequence() {
        sequence = []
        playerSequence = []
        highlightedPanel = nil
        wrongPanel = nil
        
        // Generate random sequence
        for _ in 0..<sequenceLength {
            sequence.append(Int.random(in: 0..<panelCount))
        }
    }
    
    private func startSequence() {
        gamePhase = .showing
        showSequence()
    }
    
    private func showSequence() {
        var delay: Double = 0.3
        
        for (index, panel) in sequence.enumerated() {
            // Highlight on
            DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
                withAnimation(.easeInOut(duration: 0.1)) {
                    highlightedPanel = panel
                }
            }
            
            // Highlight off
            DispatchQueue.main.asyncAfter(deadline: .now() + delay + flashDuration) {
                withAnimation(.easeInOut(duration: 0.1)) {
                    highlightedPanel = nil
                }
            }
            
            delay += flashDuration + 0.2
            
            // After last panel, switch to playing mode
            if index == sequence.count - 1 {
                DispatchQueue.main.asyncAfter(deadline: .now() + delay + 0.3) {
                    gamePhase = .playing
                }
            }
        }
    }
    
    private func handlePanelTap(index: Int) {
        guard gamePhase == .playing else { return }
        
        let expectedPanel = sequence[playerSequence.count]
        
        // Flash the tapped panel
        withAnimation(.easeInOut(duration: 0.1)) {
            highlightedPanel = index
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
            withAnimation(.easeInOut(duration: 0.1)) {
                highlightedPanel = nil
            }
        }
        
        if index == expectedPanel {
            // Correct
            playerSequence.append(index)
            
            if playerSequence.count == sequence.count {
                // Round complete
                gamePhase = .success
                
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
                    if currentRound < totalRounds {
                        currentRound += 1
                        generateSequence()
                        gamePhase = .ready
                    } else {
                        completeLevel()
                    }
                }
            }
        } else {
            // Wrong
            mistakes += 1
            isFlawless = false
            
            withAnimation(.easeInOut(duration: 0.1)) {
                wrongPanel = index
            }
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                withAnimation(.easeInOut(duration: 0.1)) {
                    wrongPanel = nil
                }
            }
            
            if mistakes >= allowedMistakes {
                gamePhase = .failed
                gameState.resetStreak()
                
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                    showResult = true
                }
            } else {
                // Restart this round
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                    playerSequence = []
                    gamePhase = .ready
                }
            }
        }
    }
    
    private func completeLevel() {
        gamePhase = .completed
        gameState.completeLevel(game: .cipherFlow, difficulty: difficulty, level: level, flawless: isFlawless)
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
    CipherFlowGameView(
        gameState: GameStateManager.shared,
        difficulty: .easy,
        level: 1
    )
}

