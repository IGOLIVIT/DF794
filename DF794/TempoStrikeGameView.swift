//
//  TempoStrikeGameView.swift
//  DF794
//

import SwiftUI

struct TempoStrikeGameView: View {
    @ObservedObject var gameState: GameStateManager
    let difficulty: Difficulty
    let level: Int
    
    @Environment(\.presentationMode) private var presentationMode
    
    // Game state
    @State private var gamePhase: GamePhase = .ready
    @State private var indicatorPosition: CGFloat = 0
    @State private var targetZoneStart: CGFloat = 0.4
    @State private var targetZoneWidth: CGFloat = 0.2
    @State private var movingForward = true
    @State private var score = 0
    @State private var mistakes = 0
    @State private var currentRound = 1
    @State private var totalRounds = 5
    @State private var showResult = false
    @State private var isFlawless = true
    
    // Animation
    @State private var pulseAnimation = false
    @State private var successFlash = false
    @State private var failFlash = false
    
    // Timer for indicator movement
    @State private var moveTimer: Timer?
    
    private var speed: Double {
        let baseSpeed: Double
        switch difficulty {
        case .easy: baseSpeed = 0.008
        case .normal: baseSpeed = 0.012
        case .hard: baseSpeed = 0.016
        }
        return baseSpeed + Double(level - 1) * 0.001
    }
    
    private var allowedMistakes: Int {
        switch difficulty {
        case .easy: return 3
        case .normal: return 2
        case .hard: return 1
        }
    }
    
    enum GamePhase {
        case ready
        case playing
        case success
        case failed
        case completed
    }
    
    var body: some View {
        ZStack {
            // Background
            backgroundView
            
            VStack(spacing: 0) {
                // Header
                headerView
                
                Spacer()
                
                // Game area
                gameArea
                
                Spacer()
                
                // Action button
                actionButton
                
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
        .onDisappear {
            stopTimer()
        }
    }
    
    // MARK: - Background
    
    private var backgroundView: some View {
        ZStack {
            Color("PrimaryBackground")
                .ignoresSafeArea()
            
            // Success flash
            if successFlash {
                Color.green.opacity(0.3)
                    .ignoresSafeArea()
            }
            
            // Fail flash
            if failFlash {
                Color.red.opacity(0.3)
                    .ignoresSafeArea()
            }
        }
    }
    
    // MARK: - Header
    
    private var headerView: some View {
        HStack {
            Button(action: { 
                stopTimer()
                presentationMode.wrappedValue.dismiss() 
            }) {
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
    
    // MARK: - Game Area
    
    private var gameArea: some View {
        GeometryReader { geometry in
            let trackWidth = geometry.size.width - 40
            let trackHeight: CGFloat = 80
            
            VStack(spacing: 40) {
                Spacer()
                
                // Score display
                VStack(spacing: 8) {
                    Text("Score")
                        .font(.system(size: 14, weight: .medium, design: .rounded))
                        .foregroundColor(.white.opacity(0.6))
                    
                    Text("\(score)")
                        .font(.system(size: 48, weight: .bold, design: .rounded))
                        .foregroundColor(Color("GoldDetail"))
                }
                
                // Track
                ZStack(alignment: .leading) {
                    // Track background
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color.white.opacity(0.1))
                        .frame(width: trackWidth, height: trackHeight)
                    
                    // Target zone
                    RoundedRectangle(cornerRadius: 8)
                        .fill(Color("GoldDetail").opacity(0.3))
                        .frame(width: trackWidth * targetZoneWidth, height: trackHeight - 16)
                        .offset(x: 8 + trackWidth * targetZoneStart)
                        .overlay(
                            RoundedRectangle(cornerRadius: 8)
                                .stroke(Color("GoldDetail"), lineWidth: 2)
                                .frame(width: trackWidth * targetZoneWidth, height: trackHeight - 16)
                                .offset(x: 8 + trackWidth * targetZoneStart)
                                .opacity(pulseAnimation ? 0.5 : 1)
                        )
                    
                    // Moving indicator
                    RoundedRectangle(cornerRadius: 4)
                        .fill(
                            LinearGradient(
                                colors: [Color("AccentHighlight"), Color("AccentHighlight").opacity(0.7)],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                        .frame(width: 8, height: trackHeight - 24)
                        .offset(x: 16 + (trackWidth - 32) * indicatorPosition)
                        .shadow(color: Color("AccentHighlight").opacity(0.5), radius: 8, x: 0, y: 0)
                }
                .frame(width: trackWidth, height: trackHeight)
                .padding(.horizontal, 20)
                
                // Instructions
                Text(instructionText)
                    .font(.system(size: 16, weight: .medium, design: .rounded))
                    .foregroundColor(.white.opacity(0.7))
                    .multilineTextAlignment(.center)
                
                Spacer()
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }
    
    private var instructionText: String {
        switch gamePhase {
        case .ready:
            return "Tap START when ready"
        case .playing:
            return "Tap when the bar is in the golden zone!"
        case .success:
            return "Perfect timing!"
        case .failed:
            return "Missed! Try again..."
        case .completed:
            return ""
        }
    }
    
    // MARK: - Action Button
    
    private var actionButton: some View {
        Button(action: handleAction) {
            Text(buttonText)
                .font(.system(size: 20, weight: .bold, design: .rounded))
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 60)
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(buttonColor)
                        .shadow(color: buttonColor.opacity(0.4), radius: 15, x: 0, y: 8)
                )
        }
        .disabled(gamePhase == .success || gamePhase == .failed)
    }
    
    private var buttonText: String {
        switch gamePhase {
        case .ready: return "START"
        case .playing: return "TAP!"
        case .success, .failed: return "..."
        case .completed: return "COMPLETE"
        }
    }
    
    private var buttonColor: Color {
        switch gamePhase {
        case .ready: return Color("AccentHighlight")
        case .playing: return Color("GoldDetail")
        case .success: return .green
        case .failed: return .red
        case .completed: return Color("AccentHighlight")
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
                
                // Score
                if mistakes < allowedMistakes {
                    VStack(spacing: 8) {
                        Text("Score: \(score)")
                            .font(.system(size: 20, weight: .semibold, design: .rounded))
                            .foregroundColor(Color("GoldDetail"))
                        
                        if isFlawless {
                            HStack(spacing: 6) {
                                Image(systemName: "star.fill")
                                    .foregroundColor(Color("GoldDetail"))
                                Text("Flawless!")
                                    .foregroundColor(Color("GoldDetail"))
                            }
                            .font(.system(size: 16, weight: .semibold, design: .rounded))
                        }
                    }
                }
                
                // Buttons
                VStack(spacing: 12) {
                    Button(action: {
                        stopTimer()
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
        // Randomize target zone position
        let minStart: CGFloat = 0.15
        let maxStart: CGFloat = 0.65 - targetZoneWidth
        targetZoneStart = CGFloat.random(in: minStart...maxStart)
        
        // Adjust target zone width based on difficulty and level
        let baseWidth: CGFloat
        switch difficulty {
        case .easy: baseWidth = 0.25
        case .normal: baseWidth = 0.20
        case .hard: baseWidth = 0.15
        }
        targetZoneWidth = max(0.10, baseWidth - CGFloat(level - 1) * 0.01)
        
        // Set total rounds based on level
        totalRounds = 3 + level
        
        // Start pulse animation
        withAnimation(.easeInOut(duration: 0.8).repeatForever(autoreverses: true)) {
            pulseAnimation = true
        }
    }
    
    private func handleAction() {
        switch gamePhase {
        case .ready:
            startRound()
        case .playing:
            checkTap()
        default:
            break
        }
    }
    
    private func startRound() {
        gamePhase = .playing
        indicatorPosition = 0
        movingForward = true
        startTimer()
    }
    
    private func startTimer() {
        stopTimer()
        moveTimer = Timer.scheduledTimer(withTimeInterval: 0.016, repeats: true) { _ in
            updateIndicatorPosition()
        }
    }
    
    private func stopTimer() {
        moveTimer?.invalidate()
        moveTimer = nil
    }
    
    private func updateIndicatorPosition() {
        guard gamePhase == .playing else {
            stopTimer()
            return
        }
        
        if movingForward {
            indicatorPosition += speed
            if indicatorPosition >= 1.0 {
                indicatorPosition = 1.0
                movingForward = false
            }
        } else {
            indicatorPosition -= speed
            if indicatorPosition <= 0 {
                indicatorPosition = 0
                movingForward = true
            }
        }
    }
    
    private func checkTap() {
        // Check if indicator is in target zone
        let zoneEnd = targetZoneStart + targetZoneWidth
        let inZone = indicatorPosition >= targetZoneStart && indicatorPosition <= zoneEnd
        
        if inZone {
            // Success
            stopTimer()
            score += 10
            
            withAnimation(.easeOut(duration: 0.1)) {
                successFlash = true
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                successFlash = false
            }
            
            gamePhase = .success
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                if currentRound < totalRounds {
                    currentRound += 1
                    setupNewRound()
                } else {
                    completeLevel()
                }
            }
        } else {
            // Failure
            stopTimer()
            mistakes += 1
            isFlawless = false
            
            withAnimation(.easeOut(duration: 0.1)) {
                failFlash = true
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                failFlash = false
            }
            
            if mistakes >= allowedMistakes {
                gamePhase = .failed
                gameState.resetStreak()
                showResult = true
            } else {
                gamePhase = .failed
                
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                    setupNewRound()
                }
            }
        }
    }
    
    private func setupNewRound() {
        // Randomize new target position
        let minStart: CGFloat = 0.15
        let maxStart: CGFloat = 0.65 - targetZoneWidth
        targetZoneStart = CGFloat.random(in: minStart...maxStart)
        
        gamePhase = .ready
        indicatorPosition = 0
    }
    
    private func completeLevel() {
        gamePhase = .completed
        gameState.completeLevel(game: .tempoStrike, difficulty: difficulty, level: level, flawless: isFlawless)
        showResult = true
    }
    
    private func restartGame() {
        showResult = false
        score = 0
        mistakes = 0
        currentRound = 1
        isFlawless = true
        gamePhase = .ready
        indicatorPosition = 0
        setupRound()
    }
}

#Preview {
    TempoStrikeGameView(
        gameState: GameStateManager.shared,
        difficulty: .easy,
        level: 1
    )
}
