//
//  StatisticsView.swift
//  DF794
//

import SwiftUI

struct StatisticsView: View {
    @ObservedObject var gameState: GameStateManager
    @Environment(\.presentationMode) private var presentationMode
    
    @State private var showResetAlert = false
    @State private var animateStats = false
    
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
                        // Main stats
                        mainStatsSection
                        
                        // Game progress
                        gameProgressSection
                        
                        // Best records
                        recordsSection
                        
                        // Reset button
                        resetSection
                        
                        Spacer(minLength: 60)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 20)
                }
            }
        }
        .alert("Reset All Progress", isPresented: $showResetAlert) {
            Button("Cancel", role: .cancel) { }
            Button("Reset", role: .destructive) {
                gameState.resetAllProgress()
                presentationMode.wrappedValue.dismiss()
            }
        } message: {
            Text("This will erase all your progress, trophies, and statistics. This action cannot be undone.")
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.5).delay(0.2)) {
                animateStats = true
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
                    
                    Image(systemName: "xmark")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.white)
                }
            }
            
            Spacer()
            
            Text("Statistics")
                .font(.system(size: 20, weight: .bold, design: .rounded))
                .foregroundColor(.white)
            
            Spacer()
            
            // Placeholder for symmetry
            Circle()
                .fill(Color.clear)
                .frame(width: 44, height: 44)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 16)
    }
    
    // MARK: - Main Stats
    
    private var mainStatsSection: some View {
        VStack(spacing: 16) {
            Text("Overview")
                .font(.system(size: 18, weight: .bold, design: .rounded))
                .foregroundColor(.white)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                statCard(
                    icon: "clock.fill",
                    iconColor: Color("AccentHighlight"),
                    value: gameState.formattedPlayTime(),
                    label: "Total Play Time"
                )
                
                statCard(
                    icon: "checkmark.circle.fill",
                    iconColor: .green,
                    value: "\(gameState.totalLevelsCompleted())",
                    label: "Levels Completed"
                )
                
                statCard(
                    icon: "flame.fill",
                    iconColor: .orange,
                    value: "\(gameState.bestStreak)",
                    label: "Best Streak"
                )
                
                statCard(
                    icon: "trophy.fill",
                    iconColor: Color("GoldDetail"),
                    value: "\(gameState.unlockedTrophiesCount())/\(gameState.trophies.count)",
                    label: "Trophies"
                )
            }
        }
        .opacity(animateStats ? 1 : 0)
        .offset(y: animateStats ? 0 : 20)
    }
    
    private func statCard(icon: String, iconColor: Color, value: String, label: String) -> some View {
        VStack(spacing: 12) {
            HStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.system(size: 18))
                    .foregroundColor(iconColor)
                
                Text(value)
                    .font(.system(size: 20, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
            
            Text(label)
                .font(.system(size: 12, weight: .medium, design: .rounded))
                .foregroundColor(.white.opacity(0.6))
                .lineLimit(1)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 18)
        .padding(.horizontal, 12)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.white.opacity(0.08))
        )
    }
    
    // MARK: - Game Progress
    
    private var gameProgressSection: some View {
        VStack(spacing: 16) {
            Text("Game Progress")
                .font(.system(size: 18, weight: .bold, design: .rounded))
                .foregroundColor(.white)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            VStack(spacing: 12) {
                ForEach(GameType.allCases, id: \.self) { game in
                    gameProgressRow(game: game)
                }
            }
        }
        .opacity(animateStats ? 1 : 0)
        .offset(y: animateStats ? 0 : 20)
        .animation(.easeOut(duration: 0.5).delay(0.1), value: animateStats)
    }
    
    private func gameProgressRow(game: GameType) -> some View {
        let progress = gameState.getProgress(for: game)
        let totalLevels = Difficulty.allCases.reduce(0) { $0 + $1.levelsCount }
        let completed = progress.totalCompletedCount()
        let percentage = totalLevels > 0 ? Double(completed) / Double(totalLevels) : 0
        
        return HStack(spacing: 14) {
            // Icon
            ZStack {
                Circle()
                    .fill(gameColor(for: game).opacity(0.2))
                    .frame(width: 44, height: 44)
                
                Image(systemName: game.icon)
                    .font(.system(size: 18))
                    .foregroundColor(gameColor(for: game))
            }
            
            // Info
            VStack(alignment: .leading, spacing: 6) {
                Text(game.rawValue)
                    .font(.system(size: 15, weight: .semibold, design: .rounded))
                    .foregroundColor(.white)
                
                // Progress bar
                GeometryReader { geometry in
                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 3)
                            .fill(Color.white.opacity(0.1))
                            .frame(height: 6)
                        
                        RoundedRectangle(cornerRadius: 3)
                            .fill(gameColor(for: game))
                            .frame(width: max(0, geometry.size.width * percentage), height: 6)
                    }
                }
                .frame(height: 6)
            }
            
            // Percentage
            Text("\(Int(percentage * 100))%")
                .font(.system(size: 14, weight: .bold, design: .rounded))
                .foregroundColor(gameColor(for: game))
                .frame(width: 45, alignment: .trailing)
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(Color.white.opacity(0.05))
        )
    }
    
    private func gameColor(for game: GameType) -> Color {
        switch game {
        case .tempoStrike: return Color("AccentHighlight")
        case .phantomTrail: return Color("GoldDetail")
        case .cipherFlow: return .purple
        }
    }
    
    // MARK: - Records
    
    private var recordsSection: some View {
        VStack(spacing: 16) {
            Text("Best Records")
                .font(.system(size: 18, weight: .bold, design: .rounded))
                .foregroundColor(.white)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            VStack(spacing: 12) {
                recordRow(
                    icon: "flame.fill",
                    label: "Current Streak",
                    value: "\(gameState.currentStreak) wins"
                )
                
                recordRow(
                    icon: "bolt.fill",
                    label: "Best Streak",
                    value: "\(gameState.bestStreak) wins"
                )
                
                recordRow(
                    icon: "star.fill",
                    label: "Flawless Runs",
                    value: "\(countFlawlessRuns()) levels"
                )
            }
        }
        .opacity(animateStats ? 1 : 0)
        .offset(y: animateStats ? 0 : 20)
        .animation(.easeOut(duration: 0.5).delay(0.2), value: animateStats)
    }
    
    private func recordRow(icon: String, label: String, value: String) -> some View {
        HStack {
            Image(systemName: icon)
                .font(.system(size: 18))
                .foregroundColor(Color("GoldDetail"))
                .frame(width: 30)
            
            Text(label)
                .font(.system(size: 15, weight: .medium, design: .rounded))
                .foregroundColor(.white.opacity(0.8))
            
            Spacer()
            
            Text(value)
                .font(.system(size: 15, weight: .bold, design: .rounded))
                .foregroundColor(.white)
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(Color.white.opacity(0.05))
        )
    }
    
    private func countFlawlessRuns() -> Int {
        var count = 0
        for game in GameType.allCases {
            let progress = gameState.getProgress(for: game)
            for difficulty in Difficulty.allCases {
                count += progress.flawlessLevels[difficulty]?.count ?? 0
            }
        }
        return count
    }
    
    // MARK: - Reset Section
    
    private var resetSection: some View {
        VStack(spacing: 16) {
            Text("Settings")
                .font(.system(size: 18, weight: .bold, design: .rounded))
                .foregroundColor(.white)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            Button(action: {
                showResetAlert = true
            }) {
                HStack {
                    Image(systemName: "arrow.counterclockwise")
                        .font(.system(size: 18, weight: .medium))
                    
                    Text("Reset Progress")
                        .font(.system(size: 16, weight: .semibold, design: .rounded))
                    
                    Spacer()
                    
                    Image(systemName: "chevron.right")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.white.opacity(0.4))
                }
                .foregroundColor(Color("AccentHighlight"))
                .padding(18)
                .background(
                    RoundedRectangle(cornerRadius: 14)
                        .fill(Color("AccentHighlight").opacity(0.1))
                        .overlay(
                            RoundedRectangle(cornerRadius: 14)
                                .stroke(Color("AccentHighlight").opacity(0.3), lineWidth: 1)
                        )
                )
            }
        }
        .opacity(animateStats ? 1 : 0)
        .offset(y: animateStats ? 0 : 20)
        .animation(.easeOut(duration: 0.5).delay(0.3), value: animateStats)
    }
}

#Preview {
    StatisticsView(gameState: GameStateManager.shared)
}

