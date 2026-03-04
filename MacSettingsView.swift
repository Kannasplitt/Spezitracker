//
//  MacSettingsView.swift
//  Spezitracker
//
//  Created by Anthony on 04.03.26.
//

import SwiftUI
import SwiftData
import AppKit

// MARK: - Settings View (macOS)
struct MacSettingsView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var subscriptions: [UserSubscription]
    @Query private var settings: [UserSettings]
    @Query private var goals: [DailyGoal]
    
    @State private var showingPremiumUpgrade = false
    @State private var selectedColorScheme = "auto"
    @State private var useSpecialTheme = false
    
    // Notification Settings
    @State private var dailyReminderEnabled = true
    @State private var goalWarningEnabled = true
    @State private var weeklyReportEnabled = true
    @State private var reminderHour = 20
    
    var isPremium: Bool {
        subscriptions.first?.isPremium ?? false
    }
    
    var userSettings: UserSettings? {
        settings.first
    }
    
    var body: some View {
        Form {
            // Premium Section
            Section {
                if isPremium {
                    HStack {
                        Label("Premium aktiv", systemImage: "crown.fill")
                            .foregroundStyle(.yellow)
                        Spacer()
                        Text("✓")
                            .foregroundStyle(.green)
                            .bold()
                    }
                    
                    if let sub = subscriptions.first, let date = sub.subscriptionDate {
                        Text("Seit: \(date, format: .dateTime.day().month().year())")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                } else {
                    Button {
                        showingPremiumUpgrade = true
                    } label: {
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                HStack {
                                    Text("Premium freischalten")
                                        .font(.headline)
                                    Image(systemName: "crown.fill")
                                        .foregroundStyle(.yellow)
                                }
                                Text("Kalender, Tipps, Statistiken & Minigame freischalten")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            
                            Spacer()
                            
                            Image(systemName: "chevron.right")
                                .foregroundStyle(.secondary)
                        }
                    }
                    .buttonStyle(.plain)
                }
            } header: {
                Text("Abo-Status")
            }
            
            // Notifications Section (FREE FEATURE!)
            Section {
                Toggle(isOn: $dailyReminderEnabled) {
                    Label("Tägliche Erinnerung", systemImage: "bell.fill")
                }
                .onChange(of: dailyReminderEnabled) { _, newValue in
                    saveNotificationSettings()
                    if newValue {
                        Task {
                            if await NotificationManager.shared.requestAuthorization() {
                                NotificationManager.shared.dailyReminderEnabled = true
                                NotificationManager.shared.scheduleDailyReminder()
                            }
                        }
                    } else {
                        NotificationManager.shared.cancelDailyReminder()
                    }
                }
                
                if dailyReminderEnabled {
                    Picker("Uhrzeit", selection: $reminderHour) {
                        ForEach(0..<24) { hour in
                            Text(String(format: "%02d:00 Uhr", hour)).tag(hour)
                        }
                    }
                    .onChange(of: reminderHour) { _, newValue in
                        saveNotificationSettings()
                        NotificationManager.shared.dailyReminderTime = DateComponents(hour: newValue, minute: 0)
                        NotificationManager.shared.scheduleDailyReminder()
                    }
                }
                
                Toggle(isOn: $goalWarningEnabled) {
                    Label("Ziel-Warnungen", systemImage: "exclamationmark.triangle.fill")
                }
                .onChange(of: goalWarningEnabled) { _, newValue in
                    saveNotificationSettings()
                    NotificationManager.shared.goalWarningEnabled = newValue
                }
                
                Toggle(isOn: $weeklyReportEnabled) {
                    Label("Wöchentlicher Report", systemImage: "calendar.badge.clock")
                }
                .onChange(of: weeklyReportEnabled) { _, newValue in
                    saveNotificationSettings()
                    if newValue {
                        Task {
                            if await NotificationManager.shared.requestAuthorization() {
                                NotificationManager.shared.weeklyReportEnabled = true
                                NotificationManager.shared.scheduleWeeklyReport()
                            }
                        }
                    } else {
                        NotificationManager.shared.cancelWeeklyReport()
                    }
                }
                
                Button("Benachrichtigungen testen") {
                    NotificationManager.shared.sendMotivationNotification(
                        title: "🎉 Test erfolgreich!",
                        message: "Benachrichtigungen funktionieren perfekt!"
                    )
                }
                .buttonStyle(.bordered)
                
            } header: {
                Text("Benachrichtigungen")
            } footer: {
                Text("Bleib motiviert mit Erinnerungen und Updates!")
            }
            
            // Design Section (Free!)
            Section {
                Picker("Farbschema", selection: $selectedColorScheme) {
                    Label("Automatisch", systemImage: "circle.lefthalf.filled")
                        .tag("auto")
                    Label("Hell", systemImage: "sun.max.fill")
                        .tag("light")
                    Label("Dunkel", systemImage: "moon.fill")
                        .tag("dark")
                }
                .pickerStyle(.segmented)
                .onChange(of: selectedColorScheme) { _, newValue in
                    updateColorScheme(newValue)
                }
                
                // Premium: Spezi-Design
                Toggle(isOn: $useSpecialTheme) {
                    HStack {
                        Text("🍋🍊 Spezi-Design")
                        if !isPremium {
                            Image(systemName: "crown.fill")
                                .foregroundStyle(.yellow)
                                .font(.caption)
                        }
                    }
                }
                .disabled(!isPremium)
                .onChange(of: useSpecialTheme) { _, newValue in
                    updateSpecialTheme(newValue)
                }
                
                if useSpecialTheme && isPremium {
                    Text("✨ Orange-Lila Farbverlauf aktiv")
                        .font(.caption)
                        .foregroundStyle(.orange)
                }
                
            } header: {
                Text("Design")
            } footer: {
                if isPremium {
                    Text("Wähle zwischen Standard- und Spezi-Design (Premium)")
                } else {
                    Text("Schalte Premium frei für das exklusive Spezi-Design 🍊")
                }
            }
            
            // Ziel Section
            Section {
                NavigationLink {
                    MacGoalSettingsView()
                } label: {
                    HStack {
                        Label("Tagesziel", systemImage: "target")
                        Spacer()
                        if let goal = goals.first {
                            Text("\(goal.targetAmount, specifier: "%.1f") L")
                                .foregroundStyle(.secondary)
                        } else {
                            Text("Nicht gesetzt")
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            } header: {
                Text("Einstellungen")
            }
            
            // Info Section
            Section {
                LabeledContent("Version", value: "1.0.0")
                LabeledContent("Build", value: "2026.03.04")
                LabeledContent("Plattform", value: "macOS")
            } header: {
                Text("Info")
            }
            
            // Debug Section (zum Testen)
            Section {
                Button("Premium aktivieren (Debug)") {
                    togglePremium()
                }
                .foregroundStyle(.blue)
                
                if let setting = userSettings {
                    LabeledContent("Highscore", value: "\(setting.highScore)")
                }
            } header: {
                Text("Debug")
            } footer: {
                Text("Nur zum Testen. In der echten App würde hier StoreKit verwendet.")
            }
        }
        .formStyle(.grouped)
        .frame(minWidth: 500, minHeight: 600)
        .onAppear {
            if let scheme = userSettings?.colorScheme {
                selectedColorScheme = scheme
            }
            
            if let special = userSettings?.useSpecialTheme {
                useSpecialTheme = special
            }
            
            // Load notification settings
            loadNotificationSettings()
            
            // Settings initialisieren falls nicht vorhanden
            if settings.isEmpty {
                let newSettings = UserSettings()
                modelContext.insert(newSettings)
            }
        }
        .sheet(isPresented: $showingPremiumUpgrade) {
            MacPremiumUpgradeView()
        }
    }
    
    func loadNotificationSettings() {
        dailyReminderEnabled = UserDefaults.standard.bool(forKey: "notification_daily_enabled")
        goalWarningEnabled = UserDefaults.standard.bool(forKey: "notification_goal_enabled")
        weeklyReportEnabled = UserDefaults.standard.bool(forKey: "notification_weekly_enabled")
        let hour = UserDefaults.standard.integer(forKey: "notification_hour")
        reminderHour = hour > 0 ? hour : 20
    }
    
    func saveNotificationSettings() {
        UserDefaults.standard.set(dailyReminderEnabled, forKey: "notification_daily_enabled")
        UserDefaults.standard.set(goalWarningEnabled, forKey: "notification_goal_enabled")
        UserDefaults.standard.set(weeklyReportEnabled, forKey: "notification_weekly_enabled")
        UserDefaults.standard.set(reminderHour, forKey: "notification_hour")
    }
    
    func updateColorScheme(_ scheme: String) {
        if let setting = userSettings {
            setting.colorScheme = scheme
        } else {
            let newSetting = UserSettings(colorScheme: scheme)
            modelContext.insert(newSetting)
        }
    }
    
    func updateSpecialTheme(_ enabled: Bool) {
        if let setting = userSettings {
            setting.useSpecialTheme = enabled
        }
    }
    
    func togglePremium() {
        if let sub = subscriptions.first {
            sub.isPremium.toggle()
            if sub.isPremium {
                sub.subscriptionDate = Date()
            }
        } else {
            let newSub = UserSubscription(isPremium: true, subscriptionDate: Date())
            modelContext.insert(newSub)
        }
    }
}

// MARK: - Premium Upgrade View (macOS)
struct MacPremiumUpgradeView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Query private var subscriptions: [UserSubscription]
    
    var body: some View {
        ScrollView {
            VStack(spacing: 30) {
                // Header
                VStack(spacing: 12) {
                    Image(systemName: "crown.fill")
                        .font(.system(size: 80))
                        .foregroundStyle(.yellow)
                    
                    Text("Premium")
                        .font(.largeTitle.bold())
                    
                    Text("Hol das Beste aus der Spezi Tracker App raus!")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                }
                .padding()
                
                // Features
                VStack(spacing: 20) {
                    MacPremiumFeature(
                        icon: "calendar",
                        title: "Spezi-Kalender",
                        description: "Visualisiere deinen Konsum im Kalender und erkenne Muster"
                    )
                    
                    MacPremiumFeature(
                        icon: "lightbulb.fill",
                        title: "Tipps & Tricks",
                        description: "Erhalte professionelle Tipps zur Reduktion deines Konsums"
                    )
                    
                    MacPremiumFeature(
                        icon: "gamecontroller.fill",
                        title: "Spezi 4-Gewinnt",
                        description: "Spiele das süchtig machende Minigame und knacke Highscores"
                    )
                    
                    MacPremiumFeature(
                        icon: "paintbrush.fill",
                        title: "🍋🍊 Spezi-Design",
                        description: "Exklusives Orange-Lila Farbschema im Spezi-Look"
                    )
                    
                    MacPremiumFeature(
                        icon: "cube.fill",
                        title: "Zucker-Tracker",
                        description: "Berechne gesparten Zucker mit Spezi Zero"
                    )
                }
                .padding()
                
                // Preis
                VStack(spacing: 12) {
                    Text("0,50 € einmalig")
                        .font(.title.bold())
                    
                    Text("Einmaliger Kauf - für immer behalten!")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .padding()
                .frame(maxWidth: .infinity)
                .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 16))
                .padding(.horizontal)
                
                // CTA Button
                Button {
                    activatePremium()
                } label: {
                    Text("Premium freischalten")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(.blue.gradient)
                        .foregroundStyle(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                }
                .buttonStyle(.plain)
                .padding(.horizontal)
                
                Button("Schließen") {
                    dismiss()
                }
                .buttonStyle(.plain)
            }
            .padding(.vertical)
        }
        .frame(width: 500, height: 600)
    }
    
    func activatePremium() {
        // In echter App: StoreKit Integration
        if let sub = subscriptions.first {
            sub.isPremium = true
            sub.subscriptionDate = Date()
        } else {
            let newSub = UserSubscription(isPremium: true, subscriptionDate: Date())
            modelContext.insert(newSub)
        }
        
        dismiss()
    }
}

struct MacPremiumFeature: View {
    let icon: String
    let title: String
    let description: String
    
    var body: some View {
        HStack(alignment: .top, spacing: 16) {
            Image(systemName: icon)
                .font(.system(size: 30))
                .foregroundStyle(.blue)
                .frame(width: 50)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.headline)
                Text(description)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            
            Spacer()
        }
        .padding()
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 12))
    }
}

// MARK: - Premium Locked View (macOS)
struct MacPremiumLockedView: View {
    let featureName: String
    
    var body: some View {
        ContentUnavailableView {
            Label("Premium Feature", systemImage: "crown.fill")
        } description: {
            Text("\(featureName) ist nur mit Premium verfügbar")
        } actions: {
            NavigationLink {
                MacPremiumUpgradeView()
            } label: {
                Text("Premium freischalten")
                    .font(.headline)
            }
            .buttonStyle(.borderedProminent)
        }
    }
}

// MARK: - Goal Settings View (macOS)
struct MacGoalSettingsView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var goals: [DailyGoal]
    
    @State private var targetAmount: Double = 1.0
    
    var currentGoal: DailyGoal? {
        goals.first
    }
    
    var body: some View {
        Form {
            Section {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Tägliches Ziel")
                        .font(.headline)
                    Text("Setze ein maximales Limit für deinen täglichen Spezi-Konsum")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            
            Section("Ziel") {
                HStack {
                    Text("\(targetAmount, specifier: "%.1f") L")
                        .font(.title2.bold())
                        .frame(width: 80)
                    Slider(value: $targetAmount, in: 0.1...5.0, step: 0.1)
                }
                
                Button("Ziel speichern") {
                    saveGoal()
                }
                .buttonStyle(.borderedProminent)
            }
            
            if let goal = currentGoal {
                Section("Aktuelles Ziel") {
                    LabeledContent("Maximale Menge") {
                        Text("\(goal.targetAmount, specifier: "%.1f") L")
                    }
                    LabeledContent("Seit", value: goal.startDate, format: .dateTime.day().month().year())
                }
            }
        }
        .formStyle(.grouped)
        .frame(minWidth: 500, minHeight: 400)
        .onAppear {
            if let goal = currentGoal {
                targetAmount = goal.targetAmount
            }
        }
    }
    
    func saveGoal() {
        withAnimation {
            // Lösche altes Ziel
            for goal in goals {
                modelContext.delete(goal)
            }
            
            // Erstelle neues Ziel
            let newGoal = DailyGoal(targetAmount: targetAmount)
            modelContext.insert(newGoal)
        }
    }
}

#Preview {
    MacSettingsView()
        .modelContainer(for: UserSubscription.self, inMemory: true)
}
