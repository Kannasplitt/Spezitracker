//
//  AchievementManager.swift
//  Spezitracker
//
//  Created by Anthony on 04.03.26.
//

import Foundation
import SwiftData
import SwiftUI

/// Manager für Achievement-System
@Observable
class AchievementManager {
    static let shared = AchievementManager()
    
    var unlockedAchievement: Achievement?
    
    // Standard-Achievements die initialisiert werden
    static let defaultAchievements: [(id: String, title: String, description: String, icon: String, category: String)] = [
        // Tracking Achievements
        ("first_drink", "Erster Spezi 🎉", "Tracke deinen ersten Spezi", "cup.and.saucer.fill", "tracking"),
        ("ten_drinks", "Veteran", "Tracke 10 Spezis", "star.fill", "tracking"),
        ("fifty_drinks", "Spezi-Experte", "Tracke 50 Spezis", "star.circle.fill", "tracking"),
        ("hundred_drinks", "Spezi-Meister", "Tracke 100 Spezis", "crown.fill", "tracking"),
        ("with_photo", "Fotograf", "Tracke einen Spezi mit Foto", "camera.fill", "tracking"),
        
        // Reduktion Achievements
        ("week_under_goal", "Erfolgreiche Woche", "Eine Woche lang unter dem Tagesziel", "checkmark.circle.fill", "reduction"),
        ("three_days_under", "Auf dem richtigen Weg", "3 Tage hintereinander unter dem Ziel", "flag.fill", "reduction"),
        ("seven_days_under", "Streak Master", "7 Tage Streak unter dem Ziel", "flame.fill", "reduction"),
        ("thirty_days_under", "Spezi-Champion", "30 Tage Streak unter dem Ziel", "trophy.fill", "reduction"),
        
        // Zero Achievements
        ("first_zero", "Zero Hero", "Trinke deinen ersten Spezi Zero", "leaf.fill", "zero"),
        ("ten_zeros", "Zero Veteran", "Trinke 10 Spezi Zeros", "leaf.circle.fill", "zero"),
        ("saved_500g", "Zucker-Sparer", "Spare 500g Zucker mit Zero", "heart.fill", "zero"),
        ("saved_1kg", "Zucker-Meister", "Spare 1kg Zucker mit Zero", "heart.circle.fill", "zero"),
        
        // Streak Achievements
        ("streak_7", "Wöchentlicher Tracker", "7 Tage hintereinander getrackt", "calendar.badge.clock", "streak"),
        ("streak_30", "Monatlicher Tracker", "30 Tage hintereinander getrackt", "calendar.badge.checkmark", "streak"),
    ]
    
    private init() {}
    
    /// Initialisiere Standard-Achievements wenn noch nicht vorhanden
    func initializeDefaultAchievements(context: ModelContext) {
        let descriptor = FetchDescriptor<Achievement>()
        let existingAchievements = (try? context.fetch(descriptor)) ?? []
        
        // Erstelle nur fehlende Achievements
        for defaultAchievement in Self.defaultAchievements {
            if !existingAchievements.contains(where: { $0.achievementId == defaultAchievement.id }) {
                let achievement = Achievement(
                    achievementId: defaultAchievement.id,
                    title: defaultAchievement.title,
                    achievementDescription: defaultAchievement.description,
                    icon: defaultAchievement.icon,
                    category: defaultAchievement.category
                )
                context.insert(achievement)
            }
        }
        
        try? context.save()
    }
    
    /// Prüfe alle Achievements nach jedem Drink-Add
    func checkAchievements(context: ModelContext, drinks: [SpeziDrink], goals: [DailyGoal]) {
        let descriptor = FetchDescriptor<Achievement>()
        guard let achievements = try? context.fetch(descriptor) else { return }
        
        // Tracking Achievements
        checkTrackingAchievements(achievements: achievements, drinks: drinks, context: context)
        
        // Reduktion Achievements
        checkReductionAchievements(achievements: achievements, drinks: drinks, goals: goals, context: context)
        
        // Zero Achievements
        checkZeroAchievements(achievements: achievements, drinks: drinks, context: context)
        
        // Streak Achievements
        checkStreakAchievements(achievements: achievements, drinks: drinks, context: context)
        
        try? context.save()
    }
    
    private func checkTrackingAchievements(achievements: [Achievement], drinks: [SpeziDrink], context: ModelContext) {
        let totalDrinks = drinks.count
        let drinksWithPhotos = drinks.filter { $0.photoData != nil }.count
        
        // Erster Spezi
        if totalDrinks >= 1, let achievement = achievements.first(where: { $0.achievementId == "first_drink" }) {
            if !achievement.isUnlocked {
                achievement.unlock()
                unlockedAchievement = achievement
                NotificationManager.shared.notifyAchievementUnlocked(achievement: achievement)
            }
        }
        
        // 10 Spezis
        if totalDrinks >= 10, let achievement = achievements.first(where: { $0.achievementId == "ten_drinks" }) {
            if !achievement.isUnlocked {
                achievement.unlock()
                unlockedAchievement = achievement
                NotificationManager.shared.notifyAchievementUnlocked(achievement: achievement)
            }
        }
        
        // 50 Spezis
        if totalDrinks >= 50, let achievement = achievements.first(where: { $0.achievementId == "fifty_drinks" }) {
            if !achievement.isUnlocked {
                achievement.unlock()
                unlockedAchievement = achievement
                NotificationManager.shared.notifyAchievementUnlocked(achievement: achievement)
            }
        }
        
        // 100 Spezis
        if totalDrinks >= 100, let achievement = achievements.first(where: { $0.achievementId == "hundred_drinks" }) {
            if !achievement.isUnlocked {
                achievement.unlock()
                unlockedAchievement = achievement
                NotificationManager.shared.notifyAchievementUnlocked(achievement: achievement)
            }
        }
        
        // Mit Foto
        if drinksWithPhotos >= 1, let achievement = achievements.first(where: { $0.achievementId == "with_photo" }) {
            if !achievement.isUnlocked {
                achievement.unlock()
                unlockedAchievement = achievement
                NotificationManager.shared.notifyAchievementUnlocked(achievement: achievement)
            }
        }
    }
    
    private func checkReductionAchievements(achievements: [Achievement], drinks: [SpeziDrink], goals: [DailyGoal], context: ModelContext) {
        guard let goal = goals.first else { return }
        
        let calendar = Calendar.current
        let today = Date()
        
        // Prüfe die letzten 30 Tage für Streaks
        var consecutiveDaysUnderGoal = 0
        
        for i in 0..<30 {
            guard let date = calendar.date(byAdding: .day, value: -i, to: today) else { continue }
            let dayDrinks = drinks.filter { calendar.isDate($0.timestamp, inSameDayAs: date) }
            let dayTotal = dayDrinks.reduce(0.0) { $0 + $1.amount }
            
            if dayTotal > 0 && dayTotal <= goal.targetAmount {
                consecutiveDaysUnderGoal += 1
            } else if dayTotal > goal.targetAmount {
                break // Streak unterbrochen
            }
        }
        
        // 3 Tage Streak
        if consecutiveDaysUnderGoal >= 3, let achievement = achievements.first(where: { $0.achievementId == "three_days_under" }) {
            achievement.unlock()
        }
        
        // 7 Tage Streak
        if consecutiveDaysUnderGoal >= 7, let achievement = achievements.first(where: { $0.achievementId == "seven_days_under" }) {
            achievement.unlock()
        }
        
        // Eine erfolgreiche Woche
        let weekAgo = calendar.date(byAdding: .day, value: -7, to: today) ?? today
        let weekDrinks = drinks.filter { $0.timestamp >= weekAgo }
        var allDaysUnderGoal = true
        
        for i in 0..<7 {
            guard let date = calendar.date(byAdding: .day, value: -i, to: today) else { continue }
            let dayDrinks = weekDrinks.filter { calendar.isDate($0.timestamp, inSameDayAs: date) }
            let dayTotal = dayDrinks.reduce(0.0) { $0 + $1.amount }
            
            if dayTotal > goal.targetAmount {
                allDaysUnderGoal = false
                break
            }
        }
        
        if allDaysUnderGoal, let achievement = achievements.first(where: { $0.achievementId == "week_under_goal" }) {
            achievement.unlock()
        }
        
        // 30 Tage Streak
        if consecutiveDaysUnderGoal >= 30, let achievement = achievements.first(where: { $0.achievementId == "thirty_days_under" }) {
            achievement.unlock()
        }
    }
    
    private func checkZeroAchievements(achievements: [Achievement], drinks: [SpeziDrink], context: ModelContext) {
        let zeroDrinks = drinks.filter { $0.isZero }
        let totalSavedSugar = zeroDrinks.reduce(0.0) { $0 + $1.savedSugar }
        
        // Erster Zero
        if zeroDrinks.count >= 1, let achievement = achievements.first(where: { $0.achievementId == "first_zero" }) {
            achievement.unlock()
        }
        
        // 10 Zeros
        if zeroDrinks.count >= 10, let achievement = achievements.first(where: { $0.achievementId == "ten_zeros" }) {
            achievement.unlock()
        }
        
        // 500g gespart
        if totalSavedSugar >= 500, let achievement = achievements.first(where: { $0.achievementId == "saved_500g" }) {
            achievement.unlock()
        }
        
        // 1kg gespart
        if totalSavedSugar >= 1000, let achievement = achievements.first(where: { $0.achievementId == "saved_1kg" }) {
            achievement.unlock()
        }
    }
    
    private func checkStreakAchievements(achievements: [Achievement], drinks: [SpeziDrink], context: ModelContext) {
        let calendar = Calendar.current
        let today = Date()
        
        // Prüfe Tracking-Streak (Tage mit mindestens 1 Eintrag)
        var consecutiveTrackingDays = 0
        
        for i in 0..<60 {
            guard let date = calendar.date(byAdding: .day, value: -i, to: today) else { continue }
            let dayDrinks = drinks.filter { calendar.isDate($0.timestamp, inSameDayAs: date) }
            
            if dayDrinks.count > 0 {
                consecutiveTrackingDays += 1
            } else {
                break // Streak unterbrochen
            }
        }
        
        // 7 Tage Tracking Streak
        if consecutiveTrackingDays >= 7, let achievement = achievements.first(where: { $0.achievementId == "streak_7" }) {
            achievement.unlock()
        }
        
        // 30 Tage Tracking Streak
        if consecutiveTrackingDays >= 30, let achievement = achievements.first(where: { $0.achievementId == "streak_30" }) {
            achievement.unlock()
        }
    }
    
    /// Zeige Achievement-Unlock-Banner
    func showUnlockBanner(achievement: Achievement) {
        // Hier könnte eine Notification oder Banner-Animation gezeigt werden
        print("🏆 Achievement freigeschaltet: \(achievement.title)")
    }
}
