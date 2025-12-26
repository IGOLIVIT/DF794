//
//  OnboardingView.swift
//  DF794
//

import SwiftUI

struct OnboardingPage: Identifiable {
    let id = UUID()
    let title: String
    let subtitle: String
    let icon: String
    let description: String
}

struct OnboardingView: View {
    @ObservedObject var gameState: GameStateManager
    @State private var currentPage = 0
    @State private var animateIcon = false
    @State private var animateText = false
    @State private var animateBackground = false
    
    let pages: [OnboardingPage] = [
        OnboardingPage(
            title: "Master the Art",
            subtitle: "of Illusions",
            icon: "eye.trianglebadge.exclamationmark",
            description: "Train your perception through carefully crafted challenges that test your focus and timing."
        ),
        OnboardingPage(
            title: "Sharpen Your",
            subtitle: "Focus & Strategy",
            icon: "brain.head.profile",
            description: "Each game teaches a different skill — from quick reactions to pattern recognition and planning."
        ),
        OnboardingPage(
            title: "Unlock Your",
            subtitle: "True Potential",
            icon: "sparkles",
            description: "Progress through levels, earn trophies, and become a master of perception and timing."
        )
    ]
    
    var body: some View {
        ZStack {
            // Animated background
            backgroundView
            
            VStack(spacing: 0) {
                // Page content
                TabView(selection: $currentPage) {
                    ForEach(Array(pages.enumerated()), id: \.element.id) { index, page in
                        pageView(page: page, index: index)
                            .tag(index)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                .animation(.easeInOut(duration: 0.3), value: currentPage)
                
                // Bottom section
                bottomSection
            }
        }
        .onAppear {
            startAnimations()
        }
        .onChange(of: currentPage) { _ in
            restartAnimations()
        }
    }
    
    // MARK: - Background
    
    private var backgroundView: some View {
        ZStack {
            Color("PrimaryBackground")
                .ignoresSafeArea()
            
            // Animated shapes
            GeometryReader { geometry in
                ZStack {
                    // Large circle
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [
                                    Color("AccentHighlight").opacity(0.3),
                                    Color.clear
                                ],
                                center: .center,
                                startRadius: 0,
                                endRadius: geometry.size.width * 0.5
                            )
                        )
                        .frame(width: geometry.size.width * 0.8)
                        .offset(
                            x: animateBackground ? -geometry.size.width * 0.2 : -geometry.size.width * 0.3,
                            y: -geometry.size.height * 0.2
                        )
                        .scaleEffect(animateBackground ? 1.1 : 1.0)
                    
                    // Medium circle
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [
                                    Color("GoldDetail").opacity(0.2),
                                    Color.clear
                                ],
                                center: .center,
                                startRadius: 0,
                                endRadius: geometry.size.width * 0.4
                            )
                        )
                        .frame(width: geometry.size.width * 0.6)
                        .offset(
                            x: animateBackground ? geometry.size.width * 0.3 : geometry.size.width * 0.4,
                            y: geometry.size.height * 0.3
                        )
                        .scaleEffect(animateBackground ? 1.0 : 1.1)
                    
                    // Small decorative shapes
                    ForEach(0..<5) { i in
                        RoundedRectangle(cornerRadius: 4)
                            .fill(Color("GoldDetail").opacity(0.1))
                            .frame(width: 40, height: 40)
                            .rotationEffect(.degrees(Double(i) * 45 + (animateBackground ? 15 : 0)))
                            .offset(
                                x: CGFloat.random(in: -geometry.size.width/2...geometry.size.width/2),
                                y: CGFloat.random(in: -geometry.size.height/2...geometry.size.height/2)
                            )
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
    }
    
    // MARK: - Page View
    
    private func pageView(page: OnboardingPage, index: Int) -> some View {
        VStack(spacing: 30) {
            Spacer()
            
            // Icon with animation
            ZStack {
                // Glow effect
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [
                                Color("AccentHighlight").opacity(0.4),
                                Color.clear
                            ],
                            center: .center,
                            startRadius: 20,
                            endRadius: 80
                        )
                    )
                    .frame(width: 160, height: 160)
                    .scaleEffect(animateIcon && currentPage == index ? 1.2 : 0.8)
                
                // Icon background
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [
                                Color("AccentHighlight"),
                                Color("AccentHighlight").opacity(0.7)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 120, height: 120)
                    .shadow(color: Color("AccentHighlight").opacity(0.5), radius: 20, x: 0, y: 10)
                
                // Icon
                Image(systemName: page.icon)
                    .font(.system(size: 50, weight: .medium))
                    .foregroundColor(.white)
                    .scaleEffect(animateIcon && currentPage == index ? 1.0 : 0.5)
            }
            .opacity(animateText && currentPage == index ? 1 : 0)
            
            // Title
            VStack(spacing: 8) {
                Text(page.title)
                    .font(.system(size: 32, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                
                Text(page.subtitle)
                    .font(.system(size: 32, weight: .bold, design: .rounded))
                    .foregroundColor(Color("GoldDetail"))
            }
            .multilineTextAlignment(.center)
            .opacity(animateText && currentPage == index ? 1 : 0)
            .offset(y: animateText && currentPage == index ? 0 : 30)
            
            // Description
            Text(page.description)
                .font(.system(size: 17, weight: .regular, design: .rounded))
                .foregroundColor(.white.opacity(0.8))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
                .opacity(animateText && currentPage == index ? 1 : 0)
                .offset(y: animateText && currentPage == index ? 0 : 20)
            
            Spacer()
            Spacer()
        }
    }
    
    // MARK: - Bottom Section
    
    private var bottomSection: some View {
        VStack(spacing: 24) {
            // Page indicators
            HStack(spacing: 10) {
                ForEach(0..<pages.count, id: \.self) { index in
                    Capsule()
                        .fill(currentPage == index ? Color("GoldDetail") : Color.white.opacity(0.3))
                        .frame(width: currentPage == index ? 24 : 8, height: 8)
                        .animation(.spring(response: 0.3), value: currentPage)
                }
            }
            
            // Button
            Button(action: {
                withAnimation(.spring(response: 0.4)) {
                    if currentPage < pages.count - 1 {
                        currentPage += 1
                    } else {
                        gameState.hasSeenOnboarding = true
                    }
                }
            }) {
                HStack(spacing: 12) {
                    Text(currentPage < pages.count - 1 ? "Continue" : "Let's Start")
                        .font(.system(size: 18, weight: .semibold, design: .rounded))
                    
                    Image(systemName: currentPage < pages.count - 1 ? "arrow.right" : "sparkles")
                        .font(.system(size: 16, weight: .semibold))
                }
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 56)
                .background(
                    LinearGradient(
                        colors: [
                            Color("AccentHighlight"),
                            Color("AccentHighlight").opacity(0.8)
                        ],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .cornerRadius(16)
                .shadow(color: Color("AccentHighlight").opacity(0.4), radius: 15, x: 0, y: 8)
            }
            .padding(.horizontal, 32)
        }
        .padding(.bottom, 50)
    }
    
    // MARK: - Animations
    
    private func startAnimations() {
        withAnimation(.easeOut(duration: 0.6)) {
            animateText = true
        }
        withAnimation(.easeOut(duration: 0.8)) {
            animateIcon = true
        }
        withAnimation(.easeInOut(duration: 3).repeatForever(autoreverses: true)) {
            animateBackground = true
        }
    }
    
    private func restartAnimations() {
        animateText = false
        animateIcon = false
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            withAnimation(.easeOut(duration: 0.5)) {
                animateText = true
            }
            withAnimation(.easeOut(duration: 0.7)) {
                animateIcon = true
            }
        }
    }
}

#Preview {
    OnboardingView(gameState: GameStateManager.shared)
}

