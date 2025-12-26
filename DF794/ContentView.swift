//
//  ContentView.swift
//  DF794
//
//  Created by IGOR on 24/12/2025.
//

import SwiftUI

struct ContentView: View {
    @StateObject private var gameState = GameStateManager.shared
    
    var body: some View {
        Group {
            if gameState.hasSeenOnboarding {
                HomeView(gameState: gameState)
            } else {
                OnboardingView(gameState: gameState)
            }
        }
        .preferredColorScheme(.dark)
    }
}

#Preview {
    ContentView()
}
