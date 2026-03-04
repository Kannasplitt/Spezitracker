//
//  ContentView.swift
//  Spezitracker
//
//  Created by Anthony on 04.03.26.
//

import SwiftUI
import SwiftData
import Charts
import AppKit
import UniformTypeIdentifiers

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \SpeziDrink.timestamp, order: .reverse) private var drinks: [SpeziDrink]
    @Query private var goals: [DailyGoal]
    @Query private var subscriptions: [UserSubscription]
    @Query private var settings: [UserSettings]
    
    @State private var showingAddDrink = false
    @State private var selectedView: NavigationItem? = .dashboard
    @State private var showingHelpAlert = false
    @State private var unlockedAchievement: Achievement?
    
    enum NavigationItem: String, CaseIterable {
        case dashboard = "Dashboard"
        case statistics = "Statistiken"
        case achievements = "Achievements"
        case calendar = "Kalender"
        case tips = "Tipps"
        case game = "Minigame"
        case settings = "Einstellungen"
        
        var icon: String {
            switch self {
            case .dashboard: return "chart.bar.fill"
            case .statistics: return "chart.xyaxis.line"
            case .achievements: return "trophy.fill"
            case .calendar: return "calendar"
            case .tips: return "lightbulb.fill"
            case .game: return "gamecontroller.fill"
            case .settings: return "gearshape.fill"
            }
        }
        
        var isPremium: Bool {
            switch self {
            case .calendar, .tips, .game, .statistics: return true
            default: return false
            }
        }
    }
    
    var isPremium: Bool {
        subscriptions.first?.isPremium ?? false
    }
    
    var userSettings: UserSettings? {
        settings.first
    }
    
    var availableNavigationItems: [NavigationItem] {
        NavigationItem.allCases.filter { !$0.isPremium || isPremium }
    }
    
    var todaysDrinks: [SpeziDrink] {
        let calendar = Calendar.current
        return drinks.filter { calendar.isDate($0.timestamp, inSameDayAs: Date()) }
    }
    
    var todaysTotal: Double {
        todaysDrinks.reduce(0) { $0 + $1.amount }
    }
    
    var thisWeekTotal: Double {
        let calendar = Calendar.current
        let weekAgo = calendar.date(byAdding: .day, value: -7, to: Date()) ?? Date()
        return drinks.filter { $0.timestamp >= weekAgo }.reduce(0) { $0 + $1.amount }
    }
    
    var currentGoal: DailyGoal? {
        goals.first
    }
    
    var statusColor: Color {
        guard let goal = currentGoal else { return .blue }
        let ratio = todaysTotal / goal.targetAmount
        if ratio <= 0.5 { return .green }
        if ratio <= 0.8 { return .orange }
        return .red
    }
    
    var body: some View {
        NavigationSplitView {
            // Sidebar
            List(selection: $selectedView) {
                Section("Navigation") {
                    ForEach(availableNavigationItems, id: \.self) { item in
                        NavigationLink(value: item) {
                            HStack {
                                Label(item.rawValue, systemImage: item.icon)
                                if item.isPremium {
                                    Spacer()
                                    Image(systemName: "crown.fill")
                                        .foregroundStyle(.yellow)
                                        .font(.caption)
                                }
                            }
                        }
                    }
                }
                
                Section("Heute") {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Konsum")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        Text(String(format: "%.1f L", todaysTotal))
                            .font(.title2.bold())
                            .foregroundStyle(speziAccentColor)
                    }
                    .padding(.vertical, 4)
                    
                    if let goal = currentGoal {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Ziel: \(String(format: "%.1f L", goal.targetAmount))")
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                            ProgressView(value: min(todaysTotal / goal.targetAmount, 1.0))
                                .tint(speziAccentColor)
                        }
                    }
                }
                
                Section("Diese Woche") {
                    VStack(alignment: .leading, spacing: 8) {
                        Text(String(format: "%.1f L", thisWeekTotal))
                            .font(.title3.bold())
                        Text("\(drinks.filter { Calendar.current.isDateInThisWeek($0.timestamp) }.count) Einträge")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }
                    .padding(.vertical, 4)
                }
            }
            .navigationSplitViewColumnWidth(min: 220, ideal: 250)
            .toolbar {
                ToolbarItem(placement: .automatic) {
                    Button {
                        showingAddDrink = true
                    } label: {
                        Label("Spezi hinzufügen", systemImage: "plus.circle.fill")
                    }
                    .tint(speziAccentColor)
                }
            }
        } detail: {
            detailView
        }
        .sheet(isPresented: $showingAddDrink) {
            MacAddDrinkView()
        }
        .preferredColorScheme(colorSchemePreference)
        .tint(speziAccentColor)
        .alert("⚠️ Warnung - Hilfe bei Suchtproblemen", isPresented: $showingHelpAlert) {
            Button("Telefonseelsorge anrufen", role: .none) {
                if let url = URL(string: "tel://08001110111") {
                    NSWorkspace.shared.open(url)
                }
            }
            Button("Website öffnen", role: .none) {
                if let url = URL(string: "https://www.telefonseelsorge.de") {
                    NSWorkspace.shared.open(url)
                }
            }
            Button("OK, verstanden", role: .cancel) { }
        } message: {
            Text("Du hast diese Woche bereits mehr als 10 Liter konsumiert. Das kann gesundheitlich bedenklich sein.\n\nFalls du Hilfe brauchst:\n\nTelefonseelsorge:\n0800 111 0 111 oder 0800 111 0 222\n(kostenlos, 24/7)\n\nDu bist nicht allein. Es gibt professionelle Hilfe.")
        }
        .onChange(of: thisWeekTotal) { oldValue, newValue in
            // Zeige Alert wenn mehr als 10L diese Woche getrunken wurde
            if newValue > 10.0 && oldValue <= 10.0 {
                showingHelpAlert = true
            }
        }
        .onAppear {
            if settings.isEmpty {
                let newSettings = UserSettings()
                modelContext.insert(newSettings)
            }
            // Prüfe auch beim Start, ob bereits über 10L
            if thisWeekTotal > 10.0 {
                showingHelpAlert = true
            }
            
            // Initialisiere Achievements
            AchievementManager.shared.initializeDefaultAchievements(context: modelContext)
            
            // Beobachte Achievement-Unlocks
            Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true) { _ in
                if let achievement = AchievementManager.shared.unlockedAchievement {
                    withAnimation {
                        unlockedAchievement = achievement
                        AchievementManager.shared.unlockedAchievement = nil
                    }
                }
            }
        }
        .achievementBanner($unlockedAchievement)
    }
    
    // Premium Feature: Spezi-Design
    var speziAccentColor: Color {
        if isPremium && (userSettings?.useSpecialTheme ?? false) {
            return .orange
        }
        return statusColor
    }
    
    var colorSchemePreference: ColorScheme? {
        guard let scheme = userSettings?.colorScheme else { return nil }
        switch scheme {
        case "light": return .light
        case "dark": return .dark
        default: return nil
        }
    }
    
    @ViewBuilder
    private var detailView: some View {
        switch selectedView {
        case .dashboard:
            MainDashboard()
        case .statistics:
            MacStatisticsView()
        case .achievements:
            MacAchievementsView()
        case .calendar:
            calendarDetailView
        case .tips:
            if isPremium {
                MacTipsView()
            } else {
                MacPremiumLockedView(featureName: "Tipps")
            }
        case .game:
            if isPremium {
                MacGameView()
            } else {
                MacPremiumLockedView(featureName: "Minigame")
            }
        case .settings:
            MacSettingsView()
        case .none:
            MainDashboard()
        }
    }
    
    @ViewBuilder
    private var calendarDetailView: some View {
        if isPremium {
            CalendarView()
        } else {
            MacPremiumLockedView(featureName: "Kalender")
        }
    }
}

struct MainDashboard: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \SpeziDrink.timestamp, order: .reverse) private var drinks: [SpeziDrink]
    @Query private var goals: [DailyGoal]
    @Query private var subscriptions: [UserSubscription]
    @Query private var settings: [UserSettings]
    
    var isPremium: Bool {
        subscriptions.first?.isPremium ?? false
    }
    
    var useSpecialTheme: Bool {
        isPremium && (settings.first?.useSpecialTheme ?? false)
    }
    
    var currentGoal: DailyGoal? {
        goals.first
    }
    
    var todaysDrinks: [SpeziDrink] {
        let calendar = Calendar.current
        return drinks.filter { calendar.isDate($0.timestamp, inSameDayAs: Date()) }
    }
    
    var todaysTotal: Double {
        todaysDrinks.reduce(0) { $0 + $1.amount }
    }
    
    var thisWeekTotal: Double {
        let calendar = Calendar.current
        let weekAgo = calendar.date(byAdding: .day, value: -7, to: Date()) ?? Date()
        return drinks.filter { $0.timestamp >= weekAgo }.reduce(0) { $0 + $1.amount }
    }
    
    // Premium Feature: Gesparter Zucker diese Woche
    var thisWeekSavedSugar: Double {
        let calendar = Calendar.current
        let weekAgo = calendar.date(byAdding: .day, value: -7, to: Date()) ?? Date()
        return drinks.filter { $0.timestamp >= weekAgo && $0.isZero }
            .reduce(0) { $0 + $1.savedSugar }
    }
    
    var statusColor: Color {
        guard let goal = currentGoal else { return .blue }
        let ratio = todaysTotal / goal.targetAmount
        if ratio <= 0.5 { return .green }
        if ratio <= 0.8 { return .orange }
        return .red
    }
    
    var statusEmoji: String {
        guard let goal = currentGoal else { return "🎯" }
        let ratio = todaysTotal / goal.targetAmount
        if ratio <= 0.5 { return "💪" }
        if ratio <= 0.8 { return "⚠️" }
        if ratio < 1.0 { return "😰" }
        return "🚨"
    }
    
    var statusText: String {
        guard let goal = currentGoal else { return "Ziel setzen" }
        let ratio = todaysTotal / goal.targetAmount
        if ratio <= 0.5 { return "Stark!" }
        if ratio <= 0.8 { return "Vorsicht" }
        if ratio < 1.0 { return "Fast zu viel" }
        return "Ziel überschritten!"
    }
    
    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Header
                VStack(spacing: 8) {
                    Text("🍋🍊")
                        .font(.system(size: 60))
                    
                    if useSpecialTheme {
                        Text("Spezitracker")
                            .font(.largeTitle.bold())
                            .foregroundStyle(
                                LinearGradient(colors: [.orange, .purple], 
                                             startPoint: .leading, 
                                             endPoint: .trailing)
                            )
                    } else {
                        Text("Spezitracker")
                            .font(.largeTitle.bold())
                    }
                    
                    Text("Deine Sucht im Griff")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                .padding(.top, 32)
                
                // Status Cards
                HStack(spacing: 16) {
                    // Heutiger Status
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Heute")
                            .font(.headline)
                        
                        HStack {
                            VStack(alignment: .leading) {
                                Text(String(format: "%.1f L", todaysTotal))
                                    .font(.system(size: 36, weight: .bold))
                                    .foregroundStyle(statusColor)
                                
                                if let goal = currentGoal {
                                    Text("von \(String(format: "%.1f", goal.targetAmount)) L Ziel")
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                    
                                    ProgressView(value: min(todaysTotal / goal.targetAmount, 1.0))
                                        .tint(statusColor)
                                } else {
                                    Text("Kein Ziel gesetzt")
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                            }
                            
                            Spacer()
                            
                            VStack {
                                Text(statusEmoji)
                                    .font(.system(size: 44))
                                Text(statusText)
                                    .font(.caption)
                                    .multilineTextAlignment(.center)
                            }
                        }
                    }
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 12))
                    
                    // Wochenstatistik
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Diese Woche")
                            .font(.headline)
                        
                        Text(String(format: "%.1f L", thisWeekTotal))
                            .font(.system(size: 36, weight: .bold))
                        
                        Text("\(drinks.filter { Calendar.current.isDateInThisWeek($0.timestamp) }.count) Spezis")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 12))
                    
                    // Premium Feature: Gesparter Zucker
                    if isPremium && thisWeekSavedSugar > 0 {
                        VStack(alignment: .leading, spacing: 12) {
                            HStack {
                                Text("Zucker gespart")
                                    .font(.headline)
                                Image(systemName: "crown.fill")
                                    .foregroundStyle(.yellow)
                                    .font(.caption)
                            }
                            
                            VStack(alignment: .leading, spacing: 4) {
                                Text(String(format: "%.0f g", thisWeekSavedSugar))
                                    .font(.system(size: 36, weight: .bold))
                                    .foregroundStyle(.green)
                                
                                Text("durch Spezi Zero 🎉")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                                
                                Text("≈ \(Int(thisWeekSavedSugar / 4)) Würfelzucker")
                                    .font(.caption2)
                                    .foregroundStyle(.green)
                            }
                        }
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(
                            LinearGradient(colors: [.green.opacity(0.1), .mint.opacity(0.1)], 
                                         startPoint: .topLeading, 
                                         endPoint: .bottomTrailing),
                            in: RoundedRectangle(cornerRadius: 12)
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(.green.opacity(0.3), lineWidth: 1)
                        )
                    }
                }
                .padding(.horizontal)
                
                // Chart
                if drinks.count >= 2 {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("7-Tage-Verlauf")
                            .font(.headline)
                            .padding(.horizontal)
                        
                        Chart {
                            ForEach(last7DaysData(), id: \.date) { data in
                                BarMark(
                                    x: .value("Tag", data.date, unit: .day),
                                    y: .value("Liter", data.amount)
                                )
                                .foregroundStyle(useSpecialTheme ? 
                                    .linearGradient(colors: [.orange, .purple], 
                                                 startPoint: .bottom, 
                                                 endPoint: .top) : 
                                    .linearGradient(colors: [.orange], 
                                                 startPoint: .bottom, 
                                                 endPoint: .top))
                            }
                        }
                        .frame(height: 200)
                        .padding()
                        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 12))
                    }
                    .padding(.horizontal)
                }
                
                // Verlauf
                VStack(alignment: .leading, spacing: 12) {
                    Text("Verlauf")
                        .font(.headline)
                        .padding(.horizontal)
                    
                    if drinks.isEmpty {
                        ContentUnavailableView(
                            "Noch keine Spezis",
                            systemImage: "cup.and.saucer.fill",
                            description: Text("Tracke dein erstes Spezi!")
                        )
                        .frame(height: 200)
                    } else {
                        VStack(spacing: 8) {
                            ForEach(drinks.prefix(15)) { drink in
                                MacDrinkRow(drink: drink)
                            }
                        }
                    }
                }
                .padding(.horizontal)
                .padding(.bottom, 32)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    func last7DaysData() -> [(date: Date, amount: Double)] {
        let calendar = Calendar.current
        var data: [(Date, Double)] = []
        
        for i in 0..<7 {
            let date = calendar.date(byAdding: .day, value: -i, to: Date())!
            let dayStart = calendar.startOfDay(for: date)
            let amount = drinks.filter { calendar.isDate($0.timestamp, inSameDayAs: date) }
                .reduce(0) { $0 + $1.amount }
            data.append((dayStart, amount))
        }
        
        return data.reversed()
    }
}

struct MacDrinkRow: View {
    let drink: SpeziDrink
    @Environment(\.modelContext) private var modelContext
    
    var body: some View {
        HStack {
            // Bild wenn vorhanden (macOS: NSImage)
            if let photoData = drink.photoData,
               let nsImage = NSImage(data: photoData) {
                Image(nsImage: nsImage)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 60, height: 60)
                    .clipShape(RoundedRectangle(cornerRadius: 8))
            }
            
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(String(format: "%.1f L", drink.amount))
                        .font(.headline)
                    if drink.isZero {
                        Text("ZERO")
                            .font(.caption2.bold())
                            .foregroundStyle(.white)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(.green, in: RoundedRectangle(cornerRadius: 4))
                    }
                    Text("• \(drink.location)")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                
                Text(drink.timestamp, format: .dateTime.day().month().hour().minute())
                    .font(.caption)
                    .foregroundStyle(.secondary)
                
                if drink.isZero {
                    Text("🎉 \(String(format: "%.0f", drink.savedSugar))g Zucker gespart")
                        .font(.caption)
                        .foregroundStyle(.green)
                }
                
                if !drink.notes.isEmpty {
                    Text(drink.notes)
                        .font(.caption)
                        .foregroundStyle(.blue)
                }
            }
            
            Spacer()
            
            Text(drink.mood)
                .font(.title2)
            
            Button {
                withAnimation {
                    modelContext.delete(drink)
                }
            } label: {
                Image(systemName: "trash")
                    .foregroundStyle(.red)
            }
            .buttonStyle(.plain)
        }
        .padding()
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 8))
    }
}

// MARK: - Mac Add Drink View
struct MacAddDrinkView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    
    @State private var amount: Double = 0.5
    @State private var location: String = ""
    @State private var notes: String = ""
    @State private var mood: String = "😐 Neutral"
    @State private var photoData: Data?
    @State private var showingImagePicker = false
    @State private var isZero: Bool = false
    
    let moods = ["😊 Gut", "😐 Neutral", "😔 Schlecht"]
    
    var body: some View {
        VStack(spacing: 0) {
            // Header
            HStack {
                Text("Spezi hinzufügen")
                    .font(.title2.bold())
                Spacer()
                Button("Fertig") {
                    addDrink()
                }
                .buttonStyle(.borderedProminent)
                .keyboardShortcut(.defaultAction)
            }
            .padding()
            .background(.regularMaterial)
            
            // Form
            Form {
                Section("Menge") {
                    HStack {
                        Text(String(format: "%.1f L", amount))
                            .font(.title2.bold())
                            .frame(width: 80)
                        Slider(value: $amount, in: 0.1...2.0, step: 0.1)
                    }
                    
                    HStack(spacing: 12) {
                        ForEach([0.33, 0.5, 1.0], id: \.self) { preset in
                            Button(String(format: "%.2f L", preset)) {
                                amount = preset
                            }
                            .buttonStyle(.bordered)
                        }
                    }
                }
                
                Section("Foto (Free Feature 📸)") {
                    if let photoData, let nsImage = NSImage(data: photoData) {
                        Image(nsImage: nsImage)
                            .resizable()
                            .scaledToFit()
                            .frame(maxHeight: 200)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                    
                    Button("Foto auswählen") {
                        selectImage()
                    }
                    .buttonStyle(.bordered)
                }
                
                Section("Details") {
                    TextField("Wo?", text: $location)
                    
                    // Premium Feature: Zero Option
                    Toggle(isOn: $isZero) {
                        HStack {
                            Text("Spezi Zero")
                            if isZero {
                                Text("(Gespart: \(String(format: "%.0f", amount * 105.0))g Zucker 🎉)")
                                    .font(.caption)
                                    .foregroundStyle(.green)
                            }
                        }
                    }
                    
                    Picker("Stimmung", selection: $mood) {
                        ForEach(moods, id: \.self) { mood in
                            Text(mood)
                        }
                    }
                    
                    TextField("Notizen", text: $notes, axis: .vertical)
                        .lineLimit(3...6)
                }
            }
            .formStyle(.grouped)
        }
        .frame(width: 500, height: 550)
    }
    
    func selectImage() {
        let panel = NSOpenPanel()
        panel.allowsMultipleSelection = false
        panel.canChooseDirectories = false
        panel.canChooseFiles = true
        panel.allowedContentTypes = [.image, .jpeg, .png, .heic]
        
        if panel.runModal() == .OK, let url = panel.url {
            if let data = try? Data(contentsOf: url) {
                photoData = data
            }
        }
    }
    
    func addDrink() {
        withAnimation {
            let drink = SpeziDrink(
                timestamp: Date(),
                amount: amount,
                location: location.isEmpty ? "Unbekannt" : location,
                notes: notes,
                mood: mood,
                photoData: photoData,
                isZero: isZero
            )
            modelContext.insert(drink)
            
            // Prüfe Achievements
            let drinkDescriptor = FetchDescriptor<SpeziDrink>(sortBy: [SortDescriptor(\.timestamp, order: .reverse)])
            let goalDescriptor = FetchDescriptor<DailyGoal>()
            
            if let allDrinks = try? modelContext.fetch(drinkDescriptor),
               let goals = try? modelContext.fetch(goalDescriptor) {
                AchievementManager.shared.checkAchievements(
                    context: modelContext,
                    drinks: allDrinks,
                    goals: goals
                )
            }
            
            // Prüfe Ziel-Warnung
            let goalDescriptor2 = FetchDescriptor<DailyGoal>()
            if let goals = try? modelContext.fetch(goalDescriptor2),
               let goal = goals.first {
                let calendar = Calendar.current
                let drinkDescriptor2 = FetchDescriptor<SpeziDrink>(sortBy: [SortDescriptor(\.timestamp, order: .reverse)])
                if let drinks = try? modelContext.fetch(drinkDescriptor2) {
                    let todaysDrinks = drinks.filter { calendar.isDate($0.timestamp, inSameDayAs: Date()) }
                    let todaysTotal = todaysDrinks.reduce(0.0) { $0 + $1.amount }
                    
                    // Warnung bei 80% des Ziels
                    if todaysTotal >= goal.targetAmount * 0.8 && todaysTotal < goal.targetAmount {
                        NotificationManager.shared.sendGoalWarning(current: todaysTotal, goal: goal.targetAmount)
                    }
                }
            }
            
            dismiss()
        }
    }
}

extension Calendar {
    func isDateInThisWeek(_ date: Date) -> Bool {
        isDate(date, equalTo: Date(), toGranularity: .weekOfYear)
    }
}

#Preview {
    ContentView()
        .modelContainer(for: SpeziDrink.self, inMemory: true)
}

