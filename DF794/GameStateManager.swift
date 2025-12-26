//
//  GameStateManager.swift
//  DF794
//

import SwiftUI
import Combine

// MARK: - Enums

enum Difficulty: String, CaseIterable, Codable {
    case easy = "Easy"
    case normal = "Normal"
    case hard = "Hard"
    
    var levelsCount: Int {
        switch self {
        case .easy: return 5
        case .normal: return 7
        case .hard: return 10
        }
    }
    
    var color: Color {
        switch self {
        case .easy: return .green
        case .normal: return Color("GoldDetail")
        case .hard: return Color("AccentHighlight")
        }
    }
}

enum GameType: String, CaseIterable, Codable {
    case tempoStrike = "Tempo Strike"
    case phantomTrail = "Phantom Trail"
    case cipherFlow = "Cipher Flow"
    
    var description: String {
        switch self {
        case .tempoStrike: return "Train your reaction and timing"
        case .phantomTrail: return "Sharpen planning and attention"
        case .cipherFlow: return "Master logic and rhythm"
        }
    }
    
    var icon: String {
        switch self {
        case .tempoStrike: return "bolt.fill"
        case .phantomTrail: return "map.fill"
        case .cipherFlow: return "waveform.path"
        }
    }
}

// MARK: - Trophy System

struct Trophy: Identifiable, Codable {
    let id: String
    let title: String
    let description: String
    let icon: String
    var isUnlocked: Bool
    var unlockedDate: Date?
    
    static let allTrophies: [Trophy] = [
        Trophy(id: "first_win", title: "First Victory", description: "Complete your first level in any game", icon: "star.fill", isUnlocked: false),
        Trophy(id: "dash_easy", title: "Swift Reflexes", description: "Complete all Easy levels in Tempo Strike", icon: "hare.fill", isUnlocked: false),
        Trophy(id: "dash_normal", title: "Lightning Reactions", description: "Complete all Normal levels in Tempo Strike", icon: "bolt.circle.fill", isUnlocked: false),
        Trophy(id: "dash_hard", title: "Time Bender", description: "Complete all Hard levels in Tempo Strike", icon: "clock.badge.checkmark.fill", isUnlocked: false),
        Trophy(id: "path_easy", title: "Pathfinder", description: "Complete all Easy levels in Phantom Trail", icon: "figure.walk", isUnlocked: false),
        Trophy(id: "path_normal", title: "Navigator", description: "Complete all Normal levels in Phantom Trail", icon: "safari.fill", isUnlocked: false),
        Trophy(id: "path_hard", title: "Maze Master", description: "Complete all Hard levels in Phantom Trail", icon: "map.circle.fill", isUnlocked: false),
        Trophy(id: "sequence_easy", title: "Rhythm Keeper", description: "Complete all Easy levels in Cipher Flow", icon: "metronome.fill", isUnlocked: false),
        Trophy(id: "sequence_normal", title: "Pattern Weaver", description: "Complete all Normal levels in Cipher Flow", icon: "waveform.circle.fill", isUnlocked: false),
        Trophy(id: "sequence_hard", title: "Cipher Master", description: "Complete all Hard levels in Cipher Flow", icon: "graduationcap.fill", isUnlocked: false),
        Trophy(id: "flawless_dash", title: "Perfect Timing", description: "Complete any Tempo Strike level without mistakes", icon: "checkmark.seal.fill", isUnlocked: false),
        Trophy(id: "flawless_path", title: "True Sight", description: "Complete any Phantom Trail level without mistakes", icon: "eye.fill", isUnlocked: false),
        Trophy(id: "flawless_sequence", title: "Harmonic Mind", description: "Complete any Cipher Flow level without mistakes", icon: "brain.head.profile", isUnlocked: false),
        Trophy(id: "all_easy", title: "Apprentice", description: "Complete all Easy levels across all games", icon: "flame.fill", isUnlocked: false),
        Trophy(id: "all_normal", title: "Adept", description: "Complete all Normal levels across all games", icon: "flame.circle.fill", isUnlocked: false),
        Trophy(id: "all_hard", title: "Grand Master", description: "Complete all Hard levels across all games", icon: "crown.fill", isUnlocked: false),
        Trophy(id: "streak_5", title: "Focused Mind", description: "Win 5 levels in a row", icon: "sparkles", isUnlocked: false),
        Trophy(id: "streak_10", title: "Unstoppable", description: "Win 10 levels in a row", icon: "burst.fill", isUnlocked: false),
        Trophy(id: "play_30min", title: "Dedicated Practitioner", description: "Play for 30 minutes total", icon: "timer", isUnlocked: false),
        Trophy(id: "play_1hour", title: "True Expert", description: "Play for 1 hour total", icon: "hourglass.circle.fill", isUnlocked: false),
    ]
}

// MARK: - Progress Data

struct LevelProgress: Codable {
    var completedLevels: [Difficulty: Set<Int>]
    var flawlessLevels: [Difficulty: Set<Int>]
    
    init() {
        completedLevels = [:]
        flawlessLevels = [:]
    }
    
    func isLevelCompleted(difficulty: Difficulty, level: Int) -> Bool {
        return completedLevels[difficulty]?.contains(level) ?? false
    }
    
    func isLevelFlawless(difficulty: Difficulty, level: Int) -> Bool {
        return flawlessLevels[difficulty]?.contains(level) ?? false
    }
    
    func isLevelUnlocked(difficulty: Difficulty, level: Int) -> Bool {
        if level == 1 { return true }
        return isLevelCompleted(difficulty: difficulty, level: level - 1)
    }
    
    func completedCount(for difficulty: Difficulty) -> Int {
        return completedLevels[difficulty]?.count ?? 0
    }
    
    func totalCompletedCount() -> Int {
        return Difficulty.allCases.reduce(0) { $0 + completedCount(for: $1) }
    }
    
    mutating func completeLevel(difficulty: Difficulty, level: Int, flawless: Bool) {
        if completedLevels[difficulty] == nil {
            completedLevels[difficulty] = []
        }
        completedLevels[difficulty]?.insert(level)
        
        if flawless {
            if flawlessLevels[difficulty] == nil {
                flawlessLevels[difficulty] = []
            }
            flawlessLevels[difficulty]?.insert(level)
        }
    }
    
    func allLevelsCompleted(for difficulty: Difficulty) -> Bool {
        return completedCount(for: difficulty) >= difficulty.levelsCount
    }
}

// MARK: - Game State Manager

class GameStateManager: ObservableObject {
    static let shared = GameStateManager()
    
    @Published var hasSeenOnboarding: Bool {
        didSet { saveState() }
    }
    
    @Published var gameProgress: [GameType: LevelProgress] {
        didSet { saveState() }
    }
    
    @Published var trophies: [Trophy] {
        didSet { saveState() }
    }
    
    @Published var totalPlayTimeSeconds: Int {
        didSet { saveState() }
    }
    
    @Published var currentStreak: Int {
        didSet { saveState() }
    }
    
    @Published var bestStreak: Int {
        didSet { saveState() }
    }
    
    @Published var gameHintsShown: [GameType: Bool] {
        didSet { saveState() }
    }
    
    private var playTimeTimer: Timer?
    private var sessionStartTime: Date?
    
    private init() {
        hasSeenOnboarding = false
        gameProgress = [:]
        trophies = Trophy.allTrophies
        totalPlayTimeSeconds = 0
        currentStreak = 0
        bestStreak = 0
        gameHintsShown = [:]
        loadState()
    }
    
    // MARK: - Persistence
    
    private func saveState() {
        let encoder = JSONEncoder()
        
        UserDefaults.standard.set(hasSeenOnboarding, forKey: "hasSeenOnboarding")
        
        if let data = try? encoder.encode(gameProgress) {
            UserDefaults.standard.set(data, forKey: "gameProgress")
        }
        
        if let data = try? encoder.encode(trophies) {
            UserDefaults.standard.set(data, forKey: "trophies")
        }
        
        UserDefaults.standard.set(totalPlayTimeSeconds, forKey: "totalPlayTimeSeconds")
        UserDefaults.standard.set(currentStreak, forKey: "currentStreak")
        UserDefaults.standard.set(bestStreak, forKey: "bestStreak")
        
        if let data = try? encoder.encode(gameHintsShown) {
            UserDefaults.standard.set(data, forKey: "gameHintsShown")
        }
    }
    
    private func loadState() {
        let decoder = JSONDecoder()
        
        hasSeenOnboarding = UserDefaults.standard.bool(forKey: "hasSeenOnboarding")
        
        if let data = UserDefaults.standard.data(forKey: "gameProgress"),
           let progress = try? decoder.decode([GameType: LevelProgress].self, from: data) {
            gameProgress = progress
        }
        
        if let data = UserDefaults.standard.data(forKey: "trophies"),
           let savedTrophies = try? decoder.decode([Trophy].self, from: data) {
            trophies = savedTrophies
        }
        
        totalPlayTimeSeconds = UserDefaults.standard.integer(forKey: "totalPlayTimeSeconds")
        currentStreak = UserDefaults.standard.integer(forKey: "currentStreak")
        bestStreak = UserDefaults.standard.integer(forKey: "bestStreak")
        
        if let data = UserDefaults.standard.data(forKey: "gameHintsShown"),
           let hints = try? decoder.decode([GameType: Bool].self, from: data) {
            gameHintsShown = hints
        }
    }
    
    // MARK: - Progress Management
    
    func getProgress(for game: GameType) -> LevelProgress {
        return gameProgress[game] ?? LevelProgress()
    }
    
    func completeLevel(game: GameType, difficulty: Difficulty, level: Int, flawless: Bool) {
        var progress = getProgress(for: game)
        let wasFirstLevel = totalLevelsCompleted() == 0
        
        progress.completeLevel(difficulty: difficulty, level: level, flawless: flawless)
        gameProgress[game] = progress
        
        currentStreak += 1
        if currentStreak > bestStreak {
            bestStreak = currentStreak
        }
        
        checkAndUnlockTrophies(game: game, difficulty: difficulty, flawless: flawless, wasFirstLevel: wasFirstLevel)
    }
    
    func resetStreak() {
        currentStreak = 0
    }
    
    func totalLevelsCompleted() -> Int {
        return GameType.allCases.reduce(0) { total, game in
            total + getProgress(for: game).totalCompletedCount()
        }
    }
    
    func overallProgress(for game: GameType) -> Double {
        let progress = getProgress(for: game)
        let totalLevels = Difficulty.allCases.reduce(0) { $0 + $1.levelsCount }
        let completed = progress.totalCompletedCount()
        return totalLevels > 0 ? Double(completed) / Double(totalLevels) : 0
    }
    
    // MARK: - Trophy Management
    
    private func checkAndUnlockTrophies(game: GameType, difficulty: Difficulty, flawless: Bool, wasFirstLevel: Bool) {
        // First win
        if wasFirstLevel {
            unlockTrophy(id: "first_win")
        }
        
        // Flawless trophies
        if flawless {
            switch game {
            case .tempoStrike: unlockTrophy(id: "flawless_dash")
            case .phantomTrail: unlockTrophy(id: "flawless_path")
            case .cipherFlow: unlockTrophy(id: "flawless_sequence")
            }
        }
        
        // Game-specific difficulty completion
        let progress = getProgress(for: game)
        
        switch game {
        case .tempoStrike:
            if progress.allLevelsCompleted(for: .easy) { unlockTrophy(id: "dash_easy") }
            if progress.allLevelsCompleted(for: .normal) { unlockTrophy(id: "dash_normal") }
            if progress.allLevelsCompleted(for: .hard) { unlockTrophy(id: "dash_hard") }
        case .phantomTrail:
            if progress.allLevelsCompleted(for: .easy) { unlockTrophy(id: "path_easy") }
            if progress.allLevelsCompleted(for: .normal) { unlockTrophy(id: "path_normal") }
            if progress.allLevelsCompleted(for: .hard) { unlockTrophy(id: "path_hard") }
        case .cipherFlow:
            if progress.allLevelsCompleted(for: .easy) { unlockTrophy(id: "sequence_easy") }
            if progress.allLevelsCompleted(for: .normal) { unlockTrophy(id: "sequence_normal") }
            if progress.allLevelsCompleted(for: .hard) { unlockTrophy(id: "sequence_hard") }
        }
        
        // All easy/normal/hard
        let allEasyComplete = GameType.allCases.allSatisfy { getProgress(for: $0).allLevelsCompleted(for: .easy) }
        let allNormalComplete = GameType.allCases.allSatisfy { getProgress(for: $0).allLevelsCompleted(for: .normal) }
        let allHardComplete = GameType.allCases.allSatisfy { getProgress(for: $0).allLevelsCompleted(for: .hard) }
        
        if allEasyComplete { unlockTrophy(id: "all_easy") }
        if allNormalComplete { unlockTrophy(id: "all_normal") }
        if allHardComplete { unlockTrophy(id: "all_hard") }
        
        // Streak trophies
        if currentStreak >= 5 { unlockTrophy(id: "streak_5") }
        if currentStreak >= 10 { unlockTrophy(id: "streak_10") }
        
        // Time trophies
        if totalPlayTimeSeconds >= 30 * 60 { unlockTrophy(id: "play_30min") }
        if totalPlayTimeSeconds >= 60 * 60 { unlockTrophy(id: "play_1hour") }
    }
    
    private func unlockTrophy(id: String) {
        if let index = trophies.firstIndex(where: { $0.id == id && !$0.isUnlocked }) {
            trophies[index].isUnlocked = true
            trophies[index].unlockedDate = Date()
        }
    }
    
    func unlockedTrophiesCount() -> Int {
        return trophies.filter { $0.isUnlocked }.count
    }
    
    // MARK: - Play Time Tracking
    
    func startPlayTimeTracking() {
        sessionStartTime = Date()
        playTimeTimer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
            self?.totalPlayTimeSeconds += 1
            self?.checkTimeTrophies()
        }
    }
    
    func stopPlayTimeTracking() {
        playTimeTimer?.invalidate()
        playTimeTimer = nil
    }
    
    private func checkTimeTrophies() {
        if totalPlayTimeSeconds >= 30 * 60 { unlockTrophy(id: "play_30min") }
        if totalPlayTimeSeconds >= 60 * 60 { unlockTrophy(id: "play_1hour") }
    }
    
    func formattedPlayTime() -> String {
        let hours = totalPlayTimeSeconds / 3600
        let minutes = (totalPlayTimeSeconds % 3600) / 60
        let seconds = totalPlayTimeSeconds % 60
        
        if hours > 0 {
            return String(format: "%dh %dm %ds", hours, minutes, seconds)
        } else if minutes > 0 {
            return String(format: "%dm %ds", minutes, seconds)
        } else {
            return String(format: "%ds", seconds)
        }
    }
    
    // MARK: - Hints
    
    func shouldShowHint(for game: GameType) -> Bool {
        return !(gameHintsShown[game] ?? false)
    }
    
    func markHintShown(for game: GameType) {
        gameHintsShown[game] = true
    }
    
    // MARK: - Reset
    
    func resetAllProgress() {
        hasSeenOnboarding = false
        gameProgress = [:]
        trophies = Trophy.allTrophies
        totalPlayTimeSeconds = 0
        currentStreak = 0
        bestStreak = 0
        gameHintsShown = [:]
        
        // Clear UserDefaults
        let keys = ["hasSeenOnboarding", "gameProgress", "trophies", "totalPlayTimeSeconds", "currentStreak", "bestStreak", "gameHintsShown"]
        keys.forEach { UserDefaults.standard.removeObject(forKey: $0) }
    }
}

