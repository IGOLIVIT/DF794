//
//  HomeView.swift
//  DF794
//

import SwiftUI

struct HomeView: View {
    @ObservedObject var gameState: GameStateManager
    @State private var animateCards = false
    @State private var selectedGame: GameType?
    @State private var showTrophies = false
    @State private var showStatistics = false
    
    var body: some View {
        NavigationView {
            ZStack {
                // Background
                backgroundView
                
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 24) {
                        // Header
                        headerView
                            .padding(.top, 20)
                        
                        // Quick stats bar
                        quickStatsBar
                        
                        // Games section
                        gameCardsSection
                        
                        // Bottom navigation
                        bottomNavigationSection
                        
                        Spacer(minLength: 40)
                    }
                    .padding(.horizontal, 20)
                }
                
                // Hidden navigation links
                ForEach(GameType.allCases, id: \.self) { game in
                    NavigationLink(
                        destination: GameHubView(gameState: gameState, gameType: game),
                        tag: game,
                        selection: $selectedGame
                    ) {
                        EmptyView()
                    }
                    .hidden()
                }
            }
            .navigationBarHidden(true)
            .sheet(isPresented: $showTrophies) {
                TrophiesView(gameState: gameState)
            }
            .sheet(isPresented: $showStatistics) {
                StatisticsView(gameState: gameState)
            }
        }
        .navigationViewStyle(StackNavigationViewStyle())
        .onAppear {
            withAnimation(.easeOut(duration: 0.6).delay(0.2)) {
                animateCards = true
            }
            gameState.startPlayTimeTracking()
        }
        .onDisappear {
            gameState.stopPlayTimeTracking()
        }
    }
    
    // MARK: - Background
    
    private var backgroundView: some View {
        ZStack {
            Color("PrimaryBackground")
                .ignoresSafeArea()
            
            GeometryReader { geometry in
                ZStack {
                    // Top decorative gradient
                    Ellipse()
                        .fill(
                            RadialGradient(
                                colors: [
                                    Color("AccentHighlight").opacity(0.25),
                                    Color.clear
                                ],
                                center: .center,
                                startRadius: 0,
                                endRadius: geometry.size.width * 0.6
                            )
                        )
                        .frame(width: geometry.size.width * 1.2, height: geometry.size.height * 0.5)
                        .offset(x: -geometry.size.width * 0.1, y: -geometry.size.height * 0.3)
                    
                    // Bottom accent
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [
                                    Color("GoldDetail").opacity(0.15),
                                    Color.clear
                                ],
                                center: .center,
                                startRadius: 0,
                                endRadius: geometry.size.width * 0.5
                            )
                        )
                        .frame(width: geometry.size.width)
                        .offset(x: geometry.size.width * 0.4, y: geometry.size.height * 0.5)
                }
            }
        }
    }
    
    // MARK: - Header
    
    private var headerView: some View {
        VStack(spacing: 8) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Welcome Back")
                        .font(.system(size: 16, weight: .medium, design: .rounded))
                        .foregroundColor(.white.opacity(0.7))
                    
                    Text("Choose Your Challenge")
                        .font(.system(size: 28, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                }
                
                Spacer()
                
                // Trophy button
                Button(action: { showTrophies = true }) {
                    ZStack {
                        Circle()
                            .fill(Color.white.opacity(0.1))
                            .frame(width: 48, height: 48)
                        
                        Image(systemName: "trophy.fill")
                            .font(.system(size: 20))
                            .foregroundColor(Color("GoldDetail"))
                    }
                }
            }
        }
    }
    
    // MARK: - Quick Stats
    
    private var quickStatsBar: some View {
        HStack(spacing: 12) {
            statCard(
                icon: "checkmark.circle.fill",
                value: "\(gameState.totalLevelsCompleted())",
                label: "Completed"
            )
            
            statCard(
                icon: "flame.fill",
                value: "\(gameState.bestStreak)",
                label: "Best Streak"
            )
            
            statCard(
                icon: "star.fill",
                value: "\(gameState.unlockedTrophiesCount())",
                label: "Trophies"
            )
        }
    }
    
    private func statCard(icon: String, value: String, label: String) -> some View {
        VStack(spacing: 6) {
            HStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.system(size: 14))
                    .foregroundColor(Color("GoldDetail"))
                
                Text(value)
                    .font(.system(size: 18, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
            }
            
            Text(label)
                .font(.system(size: 11, weight: .medium, design: .rounded))
                .foregroundColor(.white.opacity(0.6))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 14)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.white.opacity(0.08))
        )
    }
    
    // MARK: - Game Cards
    
    private var gameCardsSection: some View {
        VStack(spacing: 16) {
            ForEach(Array(GameType.allCases.enumerated()), id: \.element) { index, game in
                GameCard(
                    game: game,
                    progress: gameState.overallProgress(for: game),
                    onPlay: { selectedGame = game }
                )
                .opacity(animateCards ? 1 : 0)
                .offset(y: animateCards ? 0 : 30)
                .animation(
                    .spring(response: 0.5, dampingFraction: 0.8).delay(Double(index) * 0.1),
                    value: animateCards
                )
            }
        }
    }
    
    // MARK: - Bottom Navigation
    
    private var bottomNavigationSection: some View {
        HStack(spacing: 16) {
            Button(action: { showTrophies = true }) {
                HStack(spacing: 10) {
                    Image(systemName: "trophy.fill")
                        .font(.system(size: 18))
                    Text("Trophies")
                        .font(.system(size: 16, weight: .semibold, design: .rounded))
                }
                .foregroundColor(Color("GoldDetail"))
                .frame(maxWidth: .infinity)
                .frame(height: 52)
                .background(
                    RoundedRectangle(cornerRadius: 14)
                        .stroke(Color("GoldDetail").opacity(0.5), lineWidth: 1.5)
                        .background(
                            RoundedRectangle(cornerRadius: 14)
                                .fill(Color("GoldDetail").opacity(0.1))
                        )
                )
            }
            
            Button(action: { showStatistics = true }) {
                HStack(spacing: 10) {
                    Image(systemName: "chart.bar.fill")
                        .font(.system(size: 18))
                    Text("Statistics")
                        .font(.system(size: 16, weight: .semibold, design: .rounded))
                }
                .foregroundColor(.white.opacity(0.9))
                .frame(maxWidth: .infinity)
                .frame(height: 52)
                .background(
                    RoundedRectangle(cornerRadius: 14)
                        .fill(Color.white.opacity(0.1))
                )
            }
        }
        .padding(.top, 8)
    }
}

// MARK: - Game Card

struct GameCard: View {
    let game: GameType
    let progress: Double
    let onPlay: () -> Void
    
    @State private var isPressed = false
    
    private var cardGradient: [Color] {
        switch game {
        case .tempoStrike:
            return [Color("AccentHighlight").opacity(0.8), Color("AccentHighlight").opacity(0.4)]
        case .phantomTrail:
            return [Color("GoldDetail").opacity(0.7), Color("GoldDetail").opacity(0.3)]
        case .cipherFlow:
            return [Color.purple.opacity(0.8), Color.purple.opacity(0.4)]
        }
    }
    
    var body: some View {
        Button(action: onPlay) {
            VStack(alignment: .leading, spacing: 16) {
                HStack(alignment: .top) {
                    // Icon
                    ZStack {
                        Circle()
                            .fill(Color.white.opacity(0.2))
                            .frame(width: 56, height: 56)
                        
                        Image(systemName: game.icon)
                            .font(.system(size: 24, weight: .medium))
                            .foregroundColor(.white)
                    }
                    
                    Spacer()
                    
                    // Progress indicator
                    VStack(alignment: .trailing, spacing: 4) {
                        Text("\(Int(progress * 100))%")
                            .font(.system(size: 20, weight: .bold, design: .rounded))
                            .foregroundColor(.white)
                        
                        Text("Complete")
                            .font(.system(size: 12, weight: .medium, design: .rounded))
                            .foregroundColor(.white.opacity(0.7))
                    }
                }
                
                VStack(alignment: .leading, spacing: 6) {
                    Text(game.rawValue)
                        .font(.system(size: 22, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                    
                    Text(game.description)
                        .font(.system(size: 14, weight: .regular, design: .rounded))
                        .foregroundColor(.white.opacity(0.8))
                        .lineLimit(2)
                }
                
                // Progress bar
                GeometryReader { geometry in
                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 4)
                            .fill(Color.white.opacity(0.2))
                            .frame(height: 6)
                        
                        RoundedRectangle(cornerRadius: 4)
                            .fill(Color.white)
                            .frame(width: max(0, geometry.size.width * progress), height: 6)
                    }
                }
                .frame(height: 6)
                
                // Play button
                HStack {
                    Spacer()
                    
                    HStack(spacing: 8) {
                        Text("Play")
                            .font(.system(size: 15, weight: .semibold, design: .rounded))
                        
                        Image(systemName: "play.fill")
                            .font(.system(size: 12))
                    }
                    .foregroundColor(Color("PrimaryBackground"))
                    .padding(.horizontal, 20)
                    .padding(.vertical, 10)
                    .background(
                        Capsule()
                            .fill(Color.white)
                    )
                }
            }
            .padding(20)
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(
                        LinearGradient(
                            colors: cardGradient,
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .shadow(color: cardGradient[0].opacity(0.3), radius: 15, x: 0, y: 10)
            )
        }
        .buttonStyle(ScaleButtonStyle())
    }
}

struct ScaleButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.97 : 1.0)
            .animation(.easeInOut(duration: 0.15), value: configuration.isPressed)
    }
}

#Preview {
    HomeView(gameState: GameStateManager.shared)
}
