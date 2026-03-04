//
//  NotificationManager.swift
//  Spezitracker
//
//  Created by Anthony on 04.03.26.
//

import Foundation
import UserNotifications
import SwiftUI

@Observable
class NotificationManager {
    static let shared = NotificationManager()
    
    var isAuthorized = false
    var dailyReminderEnabled = true
    var dailyReminderTime = DateComponents(hour: 20, minute: 0) // 20:00 Uhr
    var goalWarningEnabled = true
    var weeklyReportEnabled = true
    
    private init() {
        checkAuthorizationStatus()
    }
    
    // MARK: - Authorization
    func requestAuthorization() async -> Bool {
        do {
            let granted = try await UNUserNotificationCenter.current().requestAuthorization(
                options: [.alert, .sound, .badge]
            )
            await MainActor.run {
                isAuthorized = granted
            }
            return granted
        } catch {
            print("Fehler bei Notification-Berechtigung: \(error)")
            return false
        }
    }
    
    func checkAuthorizationStatus() {
        UNUserNotificationCenter.current().getNotificationSettings { settings in
            DispatchQueue.main.async {
                self.isAuthorized = settings.authorizationStatus == .authorized
            }
        }
    }
    
    // MARK: - Schedule Notifications
    
    /// Plane tägliche Erinnerung ans Tracken
    func scheduleDailyReminder() {
        guard isAuthorized && dailyReminderEnabled else { return }
        
        // Lösche alte Reminder
        UNUserNotificationCenter.current().removePendingNotificationRequests(
            withIdentifiers: ["daily_reminder"]
        )
        
        let content = UNMutableNotificationContent()
        content.title = "🍋🍊 Spezitracker"
        content.body = "Vergiss nicht, deine Spezis von heute zu tracken!"
        content.sound = .default
        content.categoryIdentifier = "DAILY_REMINDER"
        
        let trigger = UNCalendarNotificationTrigger(
            dateMatching: dailyReminderTime,
            repeats: true
        )
        
        let request = UNNotificationRequest(
            identifier: "daily_reminder",
            content: content,
            trigger: trigger
        )
        
        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("Fehler beim Planen der Erinnerung: \(error)")
            } else {
                print("✅ Tägliche Erinnerung geplant für \(self.dailyReminderTime.hour ?? 20):00")
            }
        }
    }
    
    /// Plane wöchentlichen Report (Sonntag 19:00)
    func scheduleWeeklyReport() {
        guard isAuthorized && weeklyReportEnabled else { return }
        
        // Lösche alte Reports
        UNUserNotificationCenter.current().removePendingNotificationRequests(
            withIdentifiers: ["weekly_report"]
        )
        
        let content = UNMutableNotificationContent()
        content.title = "📊 Wöchentliche Zusammenfassung"
        content.body = "Deine Spezi-Woche im Überblick wartet auf dich!"
        content.sound = .default
        content.categoryIdentifier = "WEEKLY_REPORT"
        
        var dateComponents = DateComponents()
        dateComponents.weekday = 1 // Sonntag
        dateComponents.hour = 19
        dateComponents.minute = 0
        
        let trigger = UNCalendarNotificationTrigger(
            dateMatching: dateComponents,
            repeats: true
        )
        
        let request = UNNotificationRequest(
            identifier: "weekly_report",
            content: content,
            trigger: trigger
        )
        
        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("Fehler beim Planen des Reports: \(error)")
            } else {
                print("✅ Wöchentlicher Report geplant")
            }
        }
    }
    
    /// Zeige Warnung bei Zielüberschreitung (sofort)
    func sendGoalWarning(current: Double, goal: Double) {
        guard isAuthorized && goalWarningEnabled else { return }
        
        let content = UNMutableNotificationContent()
        content.title = "⚠️ Achtung!"
        content.body = "Du hast bereits \(String(format: "%.1f", current)) L von \(String(format: "%.1f", goal)) L deines Tagesziels erreicht. Vorsicht!"
        content.sound = .defaultCritical
        content.categoryIdentifier = "GOAL_WARNING"
        
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 1, repeats: false)
        
        let request = UNNotificationRequest(
            identifier: "goal_warning_\(Date().timeIntervalSince1970)",
            content: content,
            trigger: trigger
        )
        
        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("Fehler beim Senden der Warnung: \(error)")
            }
        }
    }
    
    /// Motivations-Benachrichtigung (z.B. bei Achievement)
    func sendMotivationNotification(title: String, message: String) {
        guard isAuthorized else { return }
        
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = message
        content.sound = .default
        content.categoryIdentifier = "MOTIVATION"
        
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 1, repeats: false)
        
        let request = UNNotificationRequest(
            identifier: "motivation_\(Date().timeIntervalSince1970)",
            content: content,
            trigger: trigger
        )
        
        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("Fehler beim Senden der Motivation: \(error)")
            }
        }
    }
    
    /// Achievement freigeschaltet
    func notifyAchievementUnlocked(achievement: Achievement) {
        sendMotivationNotification(
            title: "🏆 Achievement freigeschaltet!",
            message: "\(achievement.title) - \(achievement.achievementDescription)"
        )
    }
    
    // MARK: - Cancel Notifications
    
    func cancelDailyReminder() {
        UNUserNotificationCenter.current().removePendingNotificationRequests(
            withIdentifiers: ["daily_reminder"]
        )
    }
    
    func cancelWeeklyReport() {
        UNUserNotificationCenter.current().removePendingNotificationRequests(
            withIdentifiers: ["weekly_report"]
        )
    }
    
    func cancelAllNotifications() {
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
    }
    
    // MARK: - Check Scheduled
    
    func printScheduledNotifications() {
        UNUserNotificationCenter.current().getPendingNotificationRequests { requests in
            print("📬 Geplante Benachrichtigungen: \(requests.count)")
            for request in requests {
                print("  - \(request.identifier): \(request.content.title)")
            }
        }
    }
}

// MARK: - User Settings Extension
extension UserSettings {
    var notificationSettings: NotificationSettings {
        get {
            // Lade aus UserDefaults oder verwende Defaults
            let daily = UserDefaults.standard.bool(forKey: "notification_daily_enabled")
            let goal = UserDefaults.standard.bool(forKey: "notification_goal_enabled")
            let weekly = UserDefaults.standard.bool(forKey: "notification_weekly_enabled")
            let hour = UserDefaults.standard.integer(forKey: "notification_hour")
            
            return NotificationSettings(
                dailyReminderEnabled: daily,
                goalWarningEnabled: goal,
                weeklyReportEnabled: weekly,
                reminderHour: hour > 0 ? hour : 20
            )
        }
        set {
            UserDefaults.standard.set(newValue.dailyReminderEnabled, forKey: "notification_daily_enabled")
            UserDefaults.standard.set(newValue.goalWarningEnabled, forKey: "notification_goal_enabled")
            UserDefaults.standard.set(newValue.weeklyReportEnabled, forKey: "notification_weekly_enabled")
            UserDefaults.standard.set(newValue.reminderHour, forKey: "notification_hour")
        }
    }
}

struct NotificationSettings {
    var dailyReminderEnabled: Bool = true
    var goalWarningEnabled: Bool = true
    var weeklyReportEnabled: Bool = true
    var reminderHour: Int = 20
}
