//
//  GameView.swift
//  App vibecoding test
//
//  Created by Anthony on 04.03.26.
//

import SwiftUI
import SwiftData

// MARK: - 4-Gewinnt Minigame (Premium Feature)
struct GameView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var subscriptions: [UserSubscription]
    @Query private var settings: [UserSettings]
    
    @State private var board: [[GamePiece]] = Array(repeating: Array(repeating: .empty, count: 7), count: 6)
    @State private var currentPlayer: GamePiece = .red
    @State private var gameOver = false
    @State private var winner: GamePiece? = nil
    @State private var score: Int = 0
    @State private var showingResetAlert = false
    
    var isPremium: Bool {
        subscriptions.first?.isPremium ?? false
    }
    
    var highScore: Int {
        settings.first?.highScore ?? 0
    }
    
    var body: some View {
        NavigationStack {
            if isPremium {
                VStack(spacing: 20) {
                    // Header
                    VStack(spacing: 8) {
                        Text("🎮")
                            .font(.system(size: 60))
                        Text("Spezi 4 Gewinnt")
                            .font(.title.bold())
                        Text("Schiebe 4 Spezi-Flaschen in eine Reihe")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    
                    // Scores
                    HStack(spacing: 40) {
                        VStack {
                            Text("Aktuell")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            Text("\(score)")
                                .font(.title.bold())
                        }
                        
                        VStack {
                            Text("Highscore")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            Text("\(highScore)")
                                .font(.title.bold())
                                .foregroundStyle(.yellow)
                        }
                    }
                    .padding()
                    .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 12))
                    
                    // Spieler-Anzeige
                    HStack {
                        Text("Am Zug:")
                        Text(currentPlayer == .red ? "🍊 Orange Spezi" : "🍋 Zitronen Spezi")
                            .font(.headline)
                    }
                    
                    // Spielbrett
                    VStack(spacing: 8) {
                        ForEach(0..<6, id: \.self) { row in
                            HStack(spacing: 8) {
                                ForEach(0..<7, id: \.self) { col in
                                    GameCell(piece: board[row][col])
                                        .onTapGesture {
                                            if !gameOver {
                                                dropPiece(in: col)
                                            }
                                        }
                                }
                            }
                        }
                    }
                    .padding()
                    .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16))
                    
                    // Buttons
                    HStack(spacing: 20) {
                        Button("Neues Spiel") {
                            resetGame()
                        }
                        .buttonStyle(.bordered)
                        
                        if gameOver {
                            Button("Weiter") {
                                if winner != nil {
                                    score += 1
                                    updateHighScore()
                                }
                                resetBoard()
                            }
                            .buttonStyle(.borderedProminent)
                        }
                    }
                    
                    Spacer()
                }
                .padding()
                .navigationTitle("Minigame")
                .alert(alertTitle, isPresented: $gameOver) {
                    Button("OK") {
                        if winner != nil {
                            score += 1
                            updateHighScore()
                        }
                        resetBoard()
                    }
                } message: {
                    Text(alertMessage)
                }
            } else {
                PremiumLockedView(featureName: "Minigame")
            }
        }
    }
    
    var alertTitle: String {
        if let winner = winner {
            return winner == .red ? "🍊 Orange gewinnt!" : "🍋 Zitrone gewinnt!"
        }
        return "Unentschieden!"
    }
    
    var alertMessage: String {
        if winner != nil {
            return "Glückwunsch! +1 Punkt"
        }
        return "Das Brett ist voll. Versuche es nochmal!"
    }
    
    func dropPiece(in column: Int) {
        // Finde die niedrigste freie Reihe in dieser Spalte
        for row in (0..<6).reversed() {
            if board[row][column] == .empty {
                withAnimation(.spring(response: 0.3)) {
                    board[row][column] = currentPlayer
                }
                
                if checkWin(row: row, col: column) {
                    winner = currentPlayer
                    gameOver = true
                } else if isBoardFull() {
                    winner = nil
                    gameOver = true
                } else {
                    currentPlayer = currentPlayer == .red ? .yellow : .red
                }
                
                return
            }
        }
    }
    
    func checkWin(row: Int, col: Int) -> Bool {
        let directions = [
            (0, 1),   // horizontal
            (1, 0),   // vertikal
            (1, 1),   // diagonal \
            (1, -1)   // diagonal /
        ]
        
        for (dRow, dCol) in directions {
            var count = 1
            
            // In beide Richtungen prüfen
            for direction in [-1, 1] {
                var r = row + dRow * direction
                var c = col + dCol * direction
                
                while r >= 0 && r < 6 && c >= 0 && c < 7 && board[r][c] == currentPlayer {
                    count += 1
                    r += dRow * direction
                    c += dCol * direction
                }
            }
            
            if count >= 4 {
                return true
            }
        }
        
        return false
    }
    
    func isBoardFull() -> Bool {
        for row in board {
            if row.contains(.empty) {
                return false
            }
        }
        return true
    }
    
    func resetBoard() {
        withAnimation {
            board = Array(repeating: Array(repeating: .empty, count: 7), count: 6)
            currentPlayer = .red
            gameOver = false
            winner = nil
        }
    }
    
    func resetGame() {
        score = 0
        resetBoard()
    }
    
    func updateHighScore() {
        if score > highScore {
            if let setting = settings.first {
                setting.highScore = score
            } else {
                let newSetting = UserSettings(highScore: score)
                modelContext.insert(newSetting)
            }
        }
    }
}

#Preview {
    GameView()
        .modelContainer(for: UserSettings.self, inMemory: true)
}
