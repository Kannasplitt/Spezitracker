//
//  MobileContentView.swift
//  Spezitracker
//
//  Created by Anthony on 04.03.26.
//

import SwiftUI
import SwiftData
import Charts

// MARK: - Spezi Color Theme
extension Color {
    static let speziOrange = Color(red: 1.0, green: 0.6, blue: 0.0) // Paulaner Spezi Orange
    static let speziYellow = Color(red: 1.0, green: 0.8, blue: 0.0) // Spezi Gelb
    static let speziBrown = Color(red: 0.4, green: 0.2, blue: 0.0) // Spezi Dunkelbraun
    static let speziLightOrange = Color(red: 1.0, green: 0.75, blue: 0.4) // Helles Orange
}

// MARK: - macOS Content View
struct MobileContentView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \SpeziDrink.timestamp, order: .reverse) private var drinks: [SpeziDrink]
    @Query private var goals: [DailyGoal]
    @Query private var subscriptions: [UserSubscription]
    @Query private var settings: [UserSettings]
    
    @State private var showingAddDrink = false
    
    var isPremium: Bool {
        subscriptions.first?.isPremium ?? false
    }
    
    var userSettings: UserSettings? {
        settings.first
    }
    
    var body: some View {
        NavigationSplitView {
            // Sidebar mit Spezi-Design
            ZStack {
                // Gradient Background
                LinearGradient(
                    colors: [.speziOrange, .speziYellow],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
                
                List {
                    NavigationLink {
                        HomeView(showingAddDrink: $showingAddDrink)
                    } label: {
                        Label("Home", systemImage: "house.fill")
                            .foregroundStyle(.white)
                    }
                    .listRowBackground(Color.white.opacity(0.2))
                    
                    if isPremium {
                        NavigationLink {
                            GameView()
                        } label: {
                            Label("Spiel", systemImage: "gamecontroller.fill")
                                .foregroundStyle(.white)
                        }
                        .listRowBackground(Color.white.opacity(0.2))
                    }
                    
                    NavigationLink {
                        SettingsView()
                    } label: {
                        Label("Einstellungen", systemImage: "gear")
                            .foregroundStyle(.white)
                    }
                    .listRowBackground(Color.white.opacity(0.2))
                }
                .scrollContentBackground(.hidden)
            }
            .navigationSplitViewColumnWidth(min: 200, ideal: 250)
        } detail: {
            HomeView(showingAddDrink: $showingAddDrink)
        }
        .sheet(isPresented: $showingAddDrink) {
            AddDrinkView()
        }
        .preferredColorScheme(colorSchemePreference)
        .onAppear {
            // Initialisiere Settings falls nicht vorhanden
            if settings.isEmpty {
                let newSettings = UserSettings()
                modelContext.insert(newSettings)
            }
        }
    }
    
    var colorSchemePreference: ColorScheme? {
        guard let scheme = userSettings?.colorScheme else { return nil }
        switch scheme {
        case "light": return .light
        case "dark": return .dark
        default: return nil
        }
    }
}

// MARK: - Home View
struct HomeView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \SpeziDrink.timestamp, order: .reverse) private var drinks: [SpeziDrink]
    @Query private var goals: [DailyGoal]
    @Query private var subscriptions: [UserSubscription]
    
    @Binding var showingAddDrink: Bool
    @State private var showingEmergencyAlert = false
    
    var isPremium: Bool {
        subscriptions.first?.isPremium ?? false
    }
    
    var currentGoal: DailyGoal? {
        goals.first
    }
    
    var todaysDrinks: [SpeziDrink] {
        drinks.filter { Calendar.current.isDate($0.timestamp, inSameDayAs: Date()) }
    }
    
    var todaysTotal: Double {
        todaysDrinks.reduce(0) { $0 + $1.amount }
    }
    
    var thisWeekTotal: Double {
        let calendar = Calendar.current
        let weekAgo = calendar.date(byAdding: .day, value: -7, to: Date()) ?? Date()
        return drinks.filter { $0.timestamp >= weekAgo }.reduce(0) { $0 + $1.amount }
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                // Spezi-Gradient Background
                LinearGradient(
                    colors: [.speziYellow.opacity(0.1), .speziOrange.opacity(0.1)],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 20) {
                        // Header mit Premium Badge
                        VStack(spacing: 8) {
                            HStack {
                                Spacer()
                                if isPremium {
                                    Label("Premium", systemImage: "crown.fill")
                                        .font(.caption.bold())
                                        .foregroundStyle(.white)
                                        .padding(.horizontal, 12)
                                        .padding(.vertical, 6)
                                        .background(
                                            LinearGradient(
                                                colors: [.speziOrange, .speziYellow],
                                                startPoint: .leading,
                                                endPoint: .trailing
                                            ),
                                            in: Capsule()
                                        )
                                        .shadow(color: .speziOrange.opacity(0.3), radius: 5)
                                }
                            }
                            .padding(.horizontal)
                            
                            Text("🍋🍊")
                                .font(.system(size: 60))
                            Text("Spezitracker")
                                .font(.largeTitle.bold())
                                .foregroundStyle(
                                    LinearGradient(
                                        colors: [.speziOrange, .speziYellow],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                            Text("Deine Sucht im Griff")
                                .font(.subheadline)
                                .foregroundColor(Color.speziBrown)
                        }
                        .padding(.top)
                        
                        // Heutiger Status
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Heute")
                                .font(.headline)
                                .foregroundColor(Color.speziBrown)
                            
                            HStack {
                                VStack(alignment: .leading) {
                                    Text("\(todaysTotal, specifier: "%.1f") L")
                                        .font(.system(size: 40, weight: .bold))
                                        .foregroundStyle(
                                            LinearGradient(
                                                colors: [statusColor, statusColor.opacity(0.7)],
                                                startPoint: .leading,
                                                endPoint: .trailing
                                            )
                                        )
                                    
                                    if let goal = currentGoal {
                                        Text("von \(goal.targetAmount, specifier: "%.1f") L Ziel")
                                            .font(.caption)
                                            .foregroundColor(Color.speziBrown.opacity(0.7))
                                        
                                        ProgressView(value: min(todaysTotal / goal.targetAmount, 1.0))
                                            .tint(
                                                LinearGradient(
                                                    colors: [.speziOrange, .speziYellow],
                                                    startPoint: .leading,
                                                    endPoint: .trailing
                                                )
                                            )
                                    } else {
                                        Text("Kein Ziel gesetzt")
                                            .font(.caption)
                                            .foregroundColor(Color.speziBrown.opacity(0.7))
                                    }
                                }
                                
                                Spacer()
                                
                                VStack {
                                    Text(statusEmoji)
                                        .font(.system(size: 50))
                                    Text(statusText)
                                        .font(.caption)
                                        .multilineTextAlignment(.center)
                                        .foregroundColor(Color.speziBrown)
                                }
                            }
                        }
                        .padding()
                        .background(
                            RoundedRectangle(cornerRadius: 16)
                                .fill(.white)
                                .shadow(color: .speziOrange.opacity(0.2), radius: 10)
                        )
                        .padding(.horizontal)
                        
                        // Wochenstatistik
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Diese Woche")
                                .font(.headline)
                                .foregroundColor(Color.speziBrown)
                            
                            Text("\(thisWeekTotal, specifier: "%.1f") L")
                                .font(.title2.bold())
                                .foregroundStyle(Color.speziOrange)
                            
                            if drinks.count >= 2 {
                                Chart {
                                    ForEach(last7DaysData(), id: \.date) { data in
                                        BarMark(
                                            x: .value("Tag", data.date, unit: .day),
                                            y: .value("Liter", data.amount)
                                        )
                                        .foregroundStyle(
                                            LinearGradient(
                                                colors: [.speziOrange, .speziYellow],
                                                startPoint: .bottom,
                                                endPoint: .top
                                            )
                                        )
                                    }
                                }
                                .frame(height: 150)
                            }
                        }
                        .padding()
                        .background(
                            RoundedRectangle(cornerRadius: 16)
                                .fill(.white)
                                .shadow(color: .speziOrange.opacity(0.2), radius: 10)
                        )
                        .padding(.horizontal)
                        
                        // Letzte Drinks
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Verlauf")
                                .font(.headline)
                                .foregroundColor(Color.speziBrown)
                                .padding(.horizontal)
                            
                            if drinks.isEmpty {
                                ContentUnavailableView(
                                    "Noch keine Spezis",
                                    systemImage: "cup.and.saucer.fill",
                                    description: Text("Tracke dein erstes Spezi!")
                                )
                                .foregroundStyle(Color.speziOrange)
                                .padding()
                            } else {
                                ForEach(drinks.prefix(10)) { drink in
                                    DrinkRow(drink: drink)
                                }
                            }
                        }
                        .padding(.vertical)
                    }
                }
            }
            .navigationTitle("Spezi Sucht")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        showingAddDrink = true
                    } label: {
                        Label("Spezi hinzufügen", systemImage: "plus.circle.fill")
                            .foregroundStyle(.white)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(
                        LinearGradient(
                            colors: [.speziOrange, .speziYellow],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                }
            }
            .alert("🚨 NOTFALL 🚨", isPresented: $showingEmergencyAlert) {
                Button("Telefonseelsorge anrufen", role: .none) {
                    if let url = URL(string: "tel://08001110111") {
                        NSWorkspace.shared.open(url)
                    }
                }
                Button("Ich schaffe das alleine", role: .cancel) {}
            } message: {
                Text("Du hast heute bereits \(String(format: "%.1f", todaysTotal)) Liter Spezi getrunken!\n\nDas ist EXTREM gefährlich! 😰\n\nTelefonseelsorge: 0800 111 0 111\n(kostenlos & anonym)")
            }
            .onChange(of: todaysTotal) { oldValue, newValue in
                if newValue > 10.0 && oldValue <= 10.0 {
                    showingEmergencyAlert = true
                }
            }
            .onAppear {
                // Check beim Start
                if todaysTotal > 10.0 {
                    showingEmergencyAlert = true
                }
            }
        }
    }
    
    var statusColor: Color {
        guard let goal = currentGoal else { return .speziOrange }
        let ratio = todaysTotal / goal.targetAmount
        if ratio <= 0.5 { return .green }
        if ratio <= 0.8 { return .speziOrange }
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
        guard let goal = currentGoal else { return "Ziel\nsetzen" }
        let ratio = todaysTotal / goal.targetAmount
        if ratio <= 0.5 { return "Stark!" }
        if ratio <= 0.8 { return "Vorsicht" }
        if ratio < 1.0 { return "Fast\nzu viel" }
        return "Ziel\nüberschritten!"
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

// MARK: - Drink Row
struct DrinkRow: View {
    let drink: SpeziDrink
    @Environment(\.modelContext) private var modelContext
    
    var body: some View {
        HStack(spacing: 12) {
            // Spezi-Icon
            Circle()
                .fill(
                    LinearGradient(
                        colors: [.speziOrange, .speziYellow],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: 50, height: 50)
                .overlay {
                    Text("🥤")
                        .font(.title2)
                }
            
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text("\(drink.amount, specifier: "%.1f") L")
                        .font(.headline)
                        .foregroundStyle(Color.speziOrange)
                    Text("• \(drink.location)")
                        .font(.subheadline)
                        .foregroundColor(Color.speziBrown.opacity(0.7))
                }
                
                Text(drink.timestamp, format: .dateTime.day().month().hour().minute())
                    .font(.caption)
                    .foregroundColor(Color.speziBrown.opacity(0.5))
                
                if !drink.notes.isEmpty {
                    Text(drink.notes)
                        .font(.caption)
                        .foregroundStyle(Color.speziOrange.opacity(0.8))
                }
            }
            
            Spacer()
            
            Text(drink.mood)
                .font(.title2)
            
            Button(role: .destructive) {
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
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(.white)
                .shadow(color: .speziOrange.opacity(0.15), radius: 5)
        )
        .padding(.horizontal)
    }
}

// MARK: - Add Drink View
struct AddDrinkView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    
    @State private var amount: Double = 0.5
    @State private var location: String = ""
    @State private var notes: String = ""
    @State private var mood: String = "😐 Neutral"
    
    let moods = ["😊 Gut", "😐 Neutral", "😔 Schlecht"]
    
    var body: some View {
        NavigationStack {
            ZStack {
                // Spezi Background
                LinearGradient(
                    colors: [.speziYellow.opacity(0.1), .speziOrange.opacity(0.1)],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()
                
                Form {
                    Section {
                        HStack {
                            Text("\(amount, specifier: "%.1f") L")
                                .font(.title2.bold())
                                .foregroundStyle(Color.speziOrange)
                                .frame(width: 80)
                            Slider(value: $amount, in: 0.1...2.0, step: 0.1)
                                .tint(.speziOrange)
                        }
                        
                        HStack(spacing: 12) {
                            ForEach([0.33, 0.5, 1.0], id: \.self) { preset in
                                Button("\(preset, specifier: "%.2f") L") {
                                    amount = preset
                                }
                                .buttonStyle(.bordered)
                                .tint(.speziOrange)
                            }
                        }
                    } header: {
                        Text("Menge")
                            .foregroundStyle(Color.speziBrown)
                    }
                    .listRowBackground(Color.white.opacity(0.8))
                    
                    Section {
                        TextField("Wo?", text: $location)
                        
                        Picker("Stimmung", selection: $mood) {
                            ForEach(moods, id: \.self) { mood in
                                Text(mood)
                            }
                        }
                        
                        TextField("Notizen", text: $notes, axis: .vertical)
                            .lineLimit(3...6)
                    } header: {
                        Text("Details")
                            .foregroundStyle(Color.speziBrown)
                    }
                    .listRowBackground(Color.white.opacity(0.8))
                }
                .scrollContentBackground(.hidden)
            }
            .navigationTitle("Spezi hinzufügen")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Abbrechen") {
                        dismiss()
                    }
                    .foregroundColor(Color.speziBrown)
                }
                
                ToolbarItem(placement: .confirmationAction) {
                    Button("Speichern") {
                        addDrink()
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(
                        LinearGradient(
                            colors: [.speziOrange, .speziYellow],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                }
            }
            .frame(minWidth: 400, minHeight: 300)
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
                photoData: nil
            )
            modelContext.insert(drink)
            dismiss()
        }
    }
}

#Preview {
    MobileContentView()
        .modelContainer(for: SpeziDrink.self, inMemory: true)
}
