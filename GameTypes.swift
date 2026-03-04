//
//  GameTypes.swift
//  App vibecoding test
//
//  Created by Anthony on 04.03.26.
//

import SwiftUI

enum GamePiece: Equatable {
    case empty
    case red
    case yellow
}

struct GameCell: View {
    let piece: GamePiece
    
    var body: some View {
        ZStack {
            Circle()
                .fill(.white.opacity(0.3))
            
            if piece != .empty {
                Text(piece == .red ? "🍊" : "🍋")
                    .font(.system(size: 30))
                    .transition(.scale.combined(with: .opacity))
            }
        }
        #if os(macOS)
        .frame(width: 50, height: 50)
        #else
        .frame(width: 40, height: 40)
        #endif
    }
}
