//
//  Item.swift
//  Spezitracker
//
//  Created by Anthony on 04.03.26.
//

import Foundation
import SwiftData

@Model
final class SpeziDrink {
    var timestamp: Date
    var amount: Double // in Litern
    var location: String
    var notes: String
    var mood: String // 😊 Gut, 😐 Neutral, 😔 Schlecht
    var photoData: Data? // Bild des Spezis
    var isZero: Bool // Spezi Zero oder normales Spezi
    
    init(timestamp: Date, amount: Double, location: String = "Unbekannt", notes: String = "", mood: String = "😐 Neutral", photoData: Data? = nil, isZero: Bool = false) {
        self.timestamp = timestamp
        self.amount = amount
        self.location = location
        self.notes = notes
        self.mood = mood
        self.photoData = photoData
        self.isZero = isZero
    }
    
    // Premium Feature: Berechne gesparten Zucker
    // Normales Spezi: ~105g Zucker pro Liter
    var savedSugar: Double {
        isZero ? amount * 105.0 : 0.0
    }
}

@Model
final class DailyGoal {
    var targetAmount: Double // Max Spezis pro Tag
    var startDate: Date
    
    init(targetAmount: Double, startDate: Date = Date()) {
        self.targetAmount = targetAmount
        self.startDate = startDate
    }
}

@Model
final class UserSubscription {
    var isPremium: Bool
    var subscriptionDate: Date?
    var expiryDate: Date?
    
    init(isPremium: Bool = false, subscriptionDate: Date? = nil, expiryDate: Date? = nil) {
        self.isPremium = isPremium
        self.subscriptionDate = subscriptionDate
        self.expiryDate = expiryDate
    }
}

@Model
final class UserSettings {
    var colorScheme: String // "light", "dark", "auto"
    var highScore: Int // Für Minigame
    var useSpecialTheme: Bool // Premium: Spezi-Design
    
    init(colorScheme: String = "auto", highScore: Int = 0, useSpecialTheme: Bool = false) {
        self.colorScheme = colorScheme
        self.highScore = highScore
        self.useSpecialTheme = useSpecialTheme
    }
}

@Model
final class SpeziTip {
    var title: String
    var content: String
    var category: String // "Reduktion", "Motivation", "Alternativen"
    var icon: String
    
    init(title: String, content: String, category: String, icon: String) {
        self.title = title
        self.content = content
        self.category = category
        self.icon = icon
    }
}

@Model
final class Achievement {
    var achievementId: String // Unique identifier
    var title: String
    var achievementDescription: String
    var icon: String
    var unlockedDate: Date?
    var isUnlocked: Bool
    var category: String // "tracking", "reduction", "zero", "streak"
    
    init(achievementId: String, title: String, achievementDescription: String, icon: String, category: String = "tracking") {
        self.achievementId = achievementId
        self.title = title
        self.achievementDescription = achievementDescription
        self.icon = icon
        self.isUnlocked = false
        self.category = category
    }
    
    func unlock() {
        if !isUnlocked {
            isUnlocked = true
            unlockedDate = Date()
        }
    }
}


