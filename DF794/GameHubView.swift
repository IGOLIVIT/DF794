//
//  GameHubView.swift
//  DF794
//

import SwiftUI

struct GameHubView: View {
    @ObservedObject var gameState: GameStateManager
    let gameType: GameType
    
    @Environment(\.presentationMode) private var presentationMode
    @State private var selectedDifficulty: Difficulty = .easy
    @State private var selectedLevel: Int?
    @State private var showHint = false
    @State private var animateLevels = false
    @State private var navigateToGame = false
    
    var body: some View {
        ZStack {
            // Background
            Color("PrimaryBackground")
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Header
                headerView
                
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 24) {
                        // Difficulty selector
                        difficultySelector
                        
                        // Levels grid
                        levelsGrid
                        
                        Spacer(minLength: 40)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 20)
                }
            }
            
            // Hidden navigation link
            if let level = selectedLevel {
                NavigationLink(
                    destination: gameView(for: level),
                    isActive: $navigateToGame
                ) {
                    EmptyView()
                }
                .hidden()
            }
            
            // Hint overlay
            if showHint {
                hintOverlay
            }
        }
        .navigationBarHidden(true)
        .onAppear {
            if gameState.shouldShowHint(for: gameType) {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                    withAnimation(.easeInOut(duration: 0.3)) {
                        showHint = true
                    }
                }
            }
            
            withAnimation(.easeOut(duration: 0.5).delay(0.2)) {
                animateLevels = true
            }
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
                    
                    Image(systemName: "chevron.left")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.white)
                }
            }
            
            Spacer()
            
            VStack(spacing: 2) {
                Text(gameType.rawValue)
                    .font(.system(size: 20, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                
                Text(gameType.description)
                    .font(.system(size: 12, weight: .medium, design: .rounded))
                    .foregroundColor(.white.opacity(0.6))
            }
            
            Spacer()
            
            // Placeholder for symmetry
            Circle()
                .fill(Color.clear)
                .frame(width: 44, height: 44)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 16)
        .background(Color("PrimaryBackground"))
    }
    
    // MARK: - Difficulty Selector
    
    private var difficultySelector: some View {
        HStack(spacing: 12) {
            ForEach(Difficulty.allCases, id: \.self) { difficulty in
                difficultyButton(difficulty)
            }
        }
    }
    
    private func difficultyButton(_ difficulty: Difficulty) -> some View {
        let isSelected = selectedDifficulty == difficulty
        let progress = gameState.getProgress(for: gameType)
        let completed = progress.completedCount(for: difficulty)
        let total = difficulty.levelsCount
        
        return Button(action: {
            withAnimation(.spring(response: 0.3)) {
                selectedDifficulty = difficulty
                animateLevels = false
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                withAnimation(.easeOut(duration: 0.4)) {
                    animateLevels = true
                }
            }
        }) {
            VStack(spacing: 6) {
                Text(difficulty.rawValue)
                    .font(.system(size: 15, weight: .semibold, design: .rounded))
                
                Text("\(completed)/\(total)")
                    .font(.system(size: 12, weight: .medium, design: .rounded))
                    .opacity(0.7)
            }
            .foregroundColor(isSelected ? Color("PrimaryBackground") : .white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(
                RoundedRectangle(cornerRadius: 14)
                    .fill(isSelected ? difficulty.color : Color.white.opacity(0.1))
            )
        }
    }
    
    // MARK: - Levels Grid
    
    private var levelsGrid: some View {
        let columns = [
            GridItem(.flexible(), spacing: 12),
            GridItem(.flexible(), spacing: 12),
            GridItem(.flexible(), spacing: 12)
        ]
        
        let progress = gameState.getProgress(for: gameType)
        
        return LazyVGrid(columns: columns, spacing: 12) {
            ForEach(1...selectedDifficulty.levelsCount, id: \.self) { level in
                let isUnlocked = progress.isLevelUnlocked(difficulty: selectedDifficulty, level: level)
                let isCompleted = progress.isLevelCompleted(difficulty: selectedDifficulty, level: level)
                let isFlawless = progress.isLevelFlawless(difficulty: selectedDifficulty, level: level)
                
                LevelButton(
                    level: level,
                    isUnlocked: isUnlocked,
                    isCompleted: isCompleted,
                    isFlawless: isFlawless,
                    difficulty: selectedDifficulty
                ) {
                    if isUnlocked {
                        selectedLevel = level
                        navigateToGame = true
                    }
                }
                .opacity(animateLevels ? 1 : 0)
                .scaleEffect(animateLevels ? 1 : 0.8)
                .animation(
                    .spring(response: 0.4, dampingFraction: 0.7).delay(Double(level - 1) * 0.05),
                    value: animateLevels
                )
            }
        }
    }
    
    // MARK: - Game View
    
    @ViewBuilder
    private func gameView(for level: Int) -> some View {
        switch gameType {
        case .tempoStrike:
            TempoStrikeGameView(
                gameState: gameState,
                difficulty: selectedDifficulty,
                level: level
            )
        case .phantomTrail:
            PhantomTrailGameView(
                gameState: gameState,
                difficulty: selectedDifficulty,
                level: level
            )
        case .cipherFlow:
            CipherFlowGameView(
                gameState: gameState,
                difficulty: selectedDifficulty,
                level: level
            )
        }
    }
    
    // MARK: - Hint Overlay
    
    private var hintOverlay: some View {
        ZStack {
            Color.black.opacity(0.7)
                .ignoresSafeArea()
                .onTapGesture {
                    dismissHint()
                }
            
            VStack(spacing: 24) {
                ZStack {
                    Circle()
                        .fill(Color("AccentHighlight").opacity(0.2))
                        .frame(width: 100, height: 100)
                    
                    Image(systemName: gameType.icon)
                        .font(.system(size: 40, weight: .medium))
                        .foregroundColor(Color("AccentHighlight"))
                }
                
                VStack(spacing: 12) {
                    Text("How to Play")
                        .font(.system(size: 24, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                    
                    Text(hintText)
                        .font(.system(size: 16, weight: .regular, design: .rounded))
                        .foregroundColor(.white.opacity(0.8))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 20)
                }
                
                Button(action: dismissHint) {
                    Text("Got it!")
                        .font(.system(size: 17, weight: .semibold, design: .rounded))
                        .foregroundColor(.white)
                        .frame(width: 200, height: 50)
                        .background(
                            RoundedRectangle(cornerRadius: 14)
                                .fill(Color("AccentHighlight"))
                        )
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
    
    private var hintText: String {
        switch gameType {
        case .tempoStrike:
            return "Tap at the perfect moment when the moving indicator aligns with the target zone. Higher levels bring faster speeds and narrower targets. Stay focused!"
        case .phantomTrail:
            return "Watch carefully as the correct path is briefly revealed, then select the tiles in the right order. Paths get longer and distractions increase at higher levels."
        case .cipherFlow:
            return "Observe the sequence of glowing panels, then repeat the pattern by tapping them in order. Patterns grow longer and rhythms become more complex as you advance."
        }
    }
    
    private func dismissHint() {
        withAnimation(.easeInOut(duration: 0.3)) {
            showHint = false
        }
        gameState.markHintShown(for: gameType)
    }
}

// MARK: - Level Button

struct LevelButton: View {
    let level: Int
    let isUnlocked: Bool
    let isCompleted: Bool
    let isFlawless: Bool
    let difficulty: Difficulty
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            ZStack {
                RoundedRectangle(cornerRadius: 16)
                    .fill(backgroundColor)
                    .frame(height: 80)
                
                if !isUnlocked {
                    Image(systemName: "lock.fill")
                        .font(.system(size: 24))
                        .foregroundColor(.white.opacity(0.3))
                } else {
                    VStack(spacing: 6) {
                        Text("\(level)")
                            .font(.system(size: 24, weight: .bold, design: .rounded))
                            .foregroundColor(isCompleted ? Color("PrimaryBackground") : .white)
                        
                        if isFlawless {
                            Image(systemName: "star.fill")
                                .font(.system(size: 12))
                                .foregroundColor(Color("GoldDetail"))
                        } else if isCompleted {
                            Image(systemName: "checkmark")
                                .font(.system(size: 12, weight: .bold))
                                .foregroundColor(Color("PrimaryBackground").opacity(0.7))
                        }
                    }
                }
            }
        }
        .disabled(!isUnlocked)
    }
    
    private var backgroundColor: Color {
        if !isUnlocked {
            return Color.white.opacity(0.05)
        } else if isCompleted {
            return difficulty.color
        } else {
            return Color.white.opacity(0.15)
        }
    }
}

#Preview {
    NavigationView {
        GameHubView(gameState: GameStateManager.shared, gameType: .tempoStrike)
    }
}
