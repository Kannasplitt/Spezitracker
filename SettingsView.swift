//
//  SettingsView.swift
//  App vibecoding test
//
//  Created by Anthony on 04.03.26.
//

import SwiftUI
import SwiftData

// MARK: - Settings View
struct SettingsView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var subscriptions: [UserSubscription]
    @Query private var settings: [UserSettings]
    @Query private var goals: [DailyGoal]
    
    @State private var showingPremiumUpgrade = false
    @State private var selectedColorScheme = "auto"
    
    var isPremium: Bool {
        subscriptions.first?.isPremium ?? false
    }
    
    var userSettings: UserSettings? {
        settings.first
    }
    
    var body: some View {
        NavigationStack {
            List {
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
                                    Text("Kalender, Tipps & Minigame freischalten")
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                                
                                Spacer()
                                
                                Image(systemName: "chevron.right")
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                } header: {
                    Text("Abo-Status")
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
                    .onChange(of: selectedColorScheme) { _, newValue in
                        updateColorScheme(newValue)
                    }
                } header: {
                    Text("Design (Free Feature! 🎨)")
                } footer: {
                    Text("Wähle zwischen hellem, dunklem oder automatischem Design")
                }
                
                // Ziel Section
                Section {
                    NavigationLink {
                        GoalSettingsView()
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
            .navigationTitle("Einstellungen")
            .onAppear {
                if let scheme = userSettings?.colorScheme {
                    selectedColorScheme = scheme
                }
                
                // Settings initialisieren falls nicht vorhanden
                if settings.isEmpty {
                    let newSettings = UserSettings()
                    modelContext.insert(newSettings)
                }
            }
            .sheet(isPresented: $showingPremiumUpgrade) {
                PremiumUpgradeView()
            }
        }
    }
    
    func updateColorScheme(_ scheme: String) {
        if let setting = userSettings {
            setting.colorScheme = scheme
        } else {
            let newSetting = UserSettings(colorScheme: scheme)
            modelContext.insert(newSetting)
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

// MARK: - Premium Upgrade View
struct PremiumUpgradeView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Query private var subscriptions: [UserSubscription]
    
    var body: some View {
        NavigationStack {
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
                        PremiumFeature(
                            icon: "calendar",
                            title: "Spezi-Kalender",
                            description: "Visualisiere deinen Konsum im Kalender und erkenne Muster"
                        )
                        
                        PremiumFeature(
                            icon: "lightbulb.fill",
                            title: "Tipps & Tricks",
                            description: "Erhalte professionelle Tipps zur Reduktion deines Konsums"
                        )
                        
                        PremiumFeature(
                            icon: "gamecontroller.fill",
                            title: "Spezi 4-Gewinnt",
                            description: "Spiele das süchtig machende Minigame und knacke Highscores"
                        )
                    }
                    .padding()
                    
                    // Preis
                    VStack(spacing: 12) {
                        Text("4,99 € / Monat")
                            .font(.title.bold())
                        
                        Text("Jederzeit kündbar")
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
                    .padding(.horizontal)
                }
                .padding(.vertical)
            }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Schließen") {
                        dismiss()
                    }
                }
            }
        }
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

struct PremiumFeature: View {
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

// MARK: - Premium Locked View
struct PremiumLockedView: View {
    let featureName: String
    
    var body: some View {
        ContentUnavailableView {
            Label("Premium Feature", systemImage: "crown.fill")
        } description: {
            Text("\(featureName) ist nur mit Premium verfügbar")
        } actions: {
            NavigationLink {
                PremiumUpgradeView()
            } label: {
                Text("Premium freischalten")
                    .font(.headline)
            }
            .buttonStyle(.borderedProminent)
        }
    }
}

// MARK: - Goal Settings View
struct GoalSettingsView: View {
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
        .navigationTitle("Ziele")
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
    SettingsView()
        .modelContainer(for: UserSubscription.self, inMemory: true)
}
