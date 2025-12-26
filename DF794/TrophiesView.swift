//
//  TrophiesView.swift
//  DF794
//

import SwiftUI

struct TrophiesView: View {
    @ObservedObject var gameState: GameStateManager
    @Environment(\.presentationMode) private var presentationMode
    
    @State private var animateTrophies = false
    @State private var selectedTrophy: Trophy?
    
    private var unlockedCount: Int {
        gameState.trophies.filter { $0.isUnlocked }.count
    }
    
    private var totalCount: Int {
        gameState.trophies.count
    }
    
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
                        // Progress summary
                        progressSummary
                        
                        // Trophies grid
                        trophiesGrid
                        
                        Spacer(minLength: 40)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 20)
                }
            }
            
            // Trophy detail overlay
            if let trophy = selectedTrophy {
                trophyDetailOverlay(trophy: trophy)
            }
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.5).delay(0.2)) {
                animateTrophies = true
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
            
            Text("Trophies & Emblems")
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
    
    // MARK: - Progress Summary
    
    private var progressSummary: some View {
        VStack(spacing: 16) {
            // Trophy icon
            ZStack {
                Circle()
                    .fill(Color("GoldDetail").opacity(0.2))
                    .frame(width: 80, height: 80)
                
                Image(systemName: "trophy.fill")
                    .font(.system(size: 36))
                    .foregroundColor(Color("GoldDetail"))
            }
            
            // Count
            VStack(spacing: 4) {
                Text("\(unlockedCount)/\(totalCount)")
                    .font(.system(size: 32, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                
                Text("Trophies Collected")
                    .font(.system(size: 14, weight: .medium, design: .rounded))
                    .foregroundColor(.white.opacity(0.6))
            }
            
            // Progress bar
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 6)
                        .fill(Color.white.opacity(0.1))
                        .frame(height: 10)
                    
                    RoundedRectangle(cornerRadius: 6)
                        .fill(
                            LinearGradient(
                                colors: [Color("GoldDetail"), Color("AccentHighlight")],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .frame(
                            width: totalCount > 0 ? geometry.size.width * CGFloat(unlockedCount) / CGFloat(totalCount) : 0,
                            height: 10
                        )
                }
            }
            .frame(height: 10)
            .padding(.horizontal, 40)
        }
        .padding(.vertical, 24)
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color.white.opacity(0.05))
        )
    }
    
    // MARK: - Trophies Grid
    
    private var trophiesGrid: some View {
        let columns = [
            GridItem(.flexible(), spacing: 12),
            GridItem(.flexible(), spacing: 12),
            GridItem(.flexible(), spacing: 12)
        ]
        
        return LazyVGrid(columns: columns, spacing: 12) {
            ForEach(Array(gameState.trophies.enumerated()), id: \.element.id) { index, trophy in
                TrophyCard(trophy: trophy) {
                    withAnimation(.spring(response: 0.3)) {
                        selectedTrophy = trophy
                    }
                }
                .opacity(animateTrophies ? 1 : 0)
                .scaleEffect(animateTrophies ? 1 : 0.8)
                .animation(
                    .spring(response: 0.4, dampingFraction: 0.7).delay(Double(index) * 0.03),
                    value: animateTrophies
                )
            }
        }
    }
    
    // MARK: - Trophy Detail Overlay
    
    private func trophyDetailOverlay(trophy: Trophy) -> some View {
        ZStack {
            Color.black.opacity(0.8)
                .ignoresSafeArea()
                .onTapGesture {
                    withAnimation(.spring(response: 0.3)) {
                        selectedTrophy = nil
                    }
                }
            
            VStack(spacing: 24) {
                // Trophy icon
                ZStack {
                    Circle()
                        .fill(trophy.isUnlocked ? Color("GoldDetail").opacity(0.3) : Color.white.opacity(0.1))
                        .frame(width: 120, height: 120)
                    
                    if trophy.isUnlocked {
                        // Glow effect
                        Circle()
                            .fill(
                                RadialGradient(
                                    colors: [Color("GoldDetail").opacity(0.5), Color.clear],
                                    center: .center,
                                    startRadius: 30,
                                    endRadius: 80
                                )
                            )
                            .frame(width: 160, height: 160)
                    }
                    
                    Image(systemName: trophy.icon)
                        .font(.system(size: 50, weight: .medium))
                        .foregroundColor(trophy.isUnlocked ? Color("GoldDetail") : .white.opacity(0.3))
                }
                
                // Title and description
                VStack(spacing: 12) {
                    Text(trophy.title)
                        .font(.system(size: 24, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                    
                    Text(trophy.description)
                        .font(.system(size: 16, weight: .regular, design: .rounded))
                        .foregroundColor(.white.opacity(0.7))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 20)
                }
                
                // Status
                HStack(spacing: 8) {
                    Image(systemName: trophy.isUnlocked ? "checkmark.circle.fill" : "lock.fill")
                        .font(.system(size: 16))
                    
                    Text(trophy.isUnlocked ? "Unlocked" : "Locked")
                        .font(.system(size: 15, weight: .semibold, design: .rounded))
                }
                .foregroundColor(trophy.isUnlocked ? .green : .white.opacity(0.5))
                
                // Unlock date if available
                if let date = trophy.unlockedDate {
                    Text("Unlocked on \(formattedDate(date))")
                        .font(.system(size: 13, weight: .medium, design: .rounded))
                        .foregroundColor(.white.opacity(0.5))
                }
                
                // Close button
                Button(action: {
                    withAnimation(.spring(response: 0.3)) {
                        selectedTrophy = nil
                    }
                }) {
                    Text("Close")
                        .font(.system(size: 17, weight: .semibold, design: .rounded))
                        .foregroundColor(.white)
                        .frame(width: 200, height: 50)
                        .background(
                            RoundedRectangle(cornerRadius: 14)
                                .fill(Color("AccentHighlight"))
                        )
                }
                .padding(.top, 8)
            }
            .padding(32)
            .background(
                RoundedRectangle(cornerRadius: 24)
                    .fill(Color("PrimaryBackground"))
            )
            .padding(.horizontal, 32)
        }
    }
    
    private func formattedDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .none
        return formatter.string(from: date)
    }
}

// MARK: - Trophy Card

struct TrophyCard: View {
    let trophy: Trophy
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 10) {
                // Icon
                ZStack {
                    Circle()
                        .fill(trophy.isUnlocked ? Color("GoldDetail").opacity(0.2) : Color.white.opacity(0.05))
                        .frame(width: 56, height: 56)
                    
                    Image(systemName: trophy.icon)
                        .font(.system(size: 24, weight: .medium))
                        .foregroundColor(trophy.isUnlocked ? Color("GoldDetail") : .white.opacity(0.2))
                }
                
                // Title
                Text(trophy.title)
                    .font(.system(size: 11, weight: .semibold, design: .rounded))
                    .foregroundColor(trophy.isUnlocked ? .white : .white.opacity(0.4))
                    .lineLimit(2)
                    .multilineTextAlignment(.center)
                    .frame(height: 28)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .padding(.horizontal, 8)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color.white.opacity(trophy.isUnlocked ? 0.1 : 0.03))
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(
                                trophy.isUnlocked ? Color("GoldDetail").opacity(0.3) : Color.clear,
                                lineWidth: 1
                            )
                    )
            )
        }
        .buttonStyle(ScaleButtonStyle())
    }
}

#Preview {
    TrophiesView(gameState: GameStateManager.shared)
}

