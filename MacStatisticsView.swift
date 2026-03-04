//
//  MacStatisticsView.swift
//  Spezitracker
//
//  Created by Anthony on 04.03.26.
//

import SwiftUI
import SwiftData
import Charts

struct MacStatisticsView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \SpeziDrink.timestamp, order: .reverse) private var drinks: [SpeziDrink]
    @Query private var subscriptions: [UserSubscription]
    
    var isPremium: Bool {
        subscriptions.first?.isPremium ?? false
    }
    
    var body: some View {
        if isPremium {
            DetailedStatisticsContent(drinks: drinks)
        } else {
            MacPremiumLockedView(featureName: "Erweiterte Statistiken")
        }
    }
}

struct DetailedStatisticsContent: View {
    let drinks: [SpeziDrink]
    
    @State private var selectedTab: StatTab = .overview
    
    enum StatTab: String, CaseIterable {
        case overview = "Übersicht"
        case locations = "Orte"
        case moods = "Stimmung"
        case zero = "Zero vs Normal"
        case timeline = "Zeitverlauf"
    }
    
    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Header
                VStack(spacing: 12) {
                    Text("📊")
                        .font(.system(size: 60))
                    
                    Text("Erweiterte Statistiken")
                        .font(.largeTitle.bold())
                    
                    Text("Premium Feature")
                        .font(.subheadline)
                        .foregroundStyle(.orange)
                }
                .padding(.top, 32)
                
                // Tab-Auswahl
                Picker("Statistik", selection: $selectedTab) {
                    ForEach(StatTab.allCases, id: \.self) { tab in
                        Text(tab.rawValue).tag(tab)
                    }
                }
                .pickerStyle(.segmented)
                .padding(.horizontal)
                
                // Content basierend auf ausgewähltem Tab
                Group {
                    switch selectedTab {
                    case .overview:
                        OverviewStatsView(drinks: drinks)
                    case .locations:
                        LocationStatsView(drinks: drinks)
                    case .moods:
                        MoodStatsView(drinks: drinks)
                    case .zero:
                        ZeroStatsView(drinks: drinks)
                    case .timeline:
                        TimelineStatsView(drinks: drinks)
                    }
                }
                .padding(.horizontal)
                .padding(.bottom, 32)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

// MARK: - Overview Stats
struct OverviewStatsView: View {
    let drinks: [SpeziDrink]
    
    var totalLiters: Double {
        drinks.reduce(0) { $0 + $1.amount }
    }
    
    var averagePerDrink: Double {
        guard !drinks.isEmpty else { return 0 }
        return totalLiters / Double(drinks.count)
    }
    
    var totalSavedSugar: Double {
        drinks.filter { $0.isZero }.reduce(0) { $0 + $1.savedSugar }
    }
    
    var drinksWithPhotos: Int {
        drinks.filter { $0.photoData != nil }.count
    }
    
    var body: some View {
        VStack(spacing: 20) {
            // Gesamt-Statistiken Cards
            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: 16) {
                StatCard(
                    icon: "cup.and.saucer.fill",
                    title: "Gesamt Spezis",
                    value: "\(drinks.count)",
                    color: .blue
                )
                
                StatCard(
                    icon: "drop.fill",
                    title: "Gesamt Liter",
                    value: String(format: "%.1f L", totalLiters),
                    color: .orange
                )
                
                StatCard(
                    icon: "chart.bar.fill",
                    title: "Ø pro Spezi",
                    value: String(format: "%.2f L", averagePerDrink),
                    color: .purple
                )
                
                StatCard(
                    icon: "leaf.fill",
                    title: "Zucker gespart",
                    value: String(format: "%.0f g", totalSavedSugar),
                    color: .green
                )
                
                StatCard(
                    icon: "camera.fill",
                    title: "Mit Fotos",
                    value: "\(drinksWithPhotos)",
                    color: .pink
                )
                
                StatCard(
                    icon: "calendar.badge.clock",
                    title: "Tage getrackt",
                    value: "\(uniqueDays)",
                    color: .mint
                )
            }
            
            // Monatlicher Vergleich
            VStack(alignment: .leading, spacing: 12) {
                Text("Monatlicher Vergleich")
                    .font(.headline)
                
                Chart {
                    ForEach(monthlyData(), id: \.month) { data in
                        BarMark(
                            x: .value("Monat", data.month),
                            y: .value("Liter", data.amount)
                        )
                        .foregroundStyle(.orange.gradient)
                    }
                }
                .frame(height: 250)
                .padding()
                .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 12))
            }
        }
    }
    
    var uniqueDays: Int {
        let calendar = Calendar.current
        let uniqueDates = Set(drinks.map { calendar.startOfDay(for: $0.timestamp) })
        return uniqueDates.count
    }
    
    func monthlyData() -> [(month: String, amount: Double)] {
        var monthlyTotals: [String: Double] = [:]
        
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "MMM yyyy"
        
        for drink in drinks {
            let monthKey = dateFormatter.string(from: drink.timestamp)
            monthlyTotals[monthKey, default: 0] += drink.amount
        }
        
        return monthlyTotals.sorted { $0.key < $1.key }.map { ($0.key, $0.value) }.suffix(6)
    }
}

// MARK: - Location Stats
struct LocationStatsView: View {
    let drinks: [SpeziDrink]
    
    var locationData: [(location: String, count: Int, amount: Double)] {
        var locations: [String: (count: Int, amount: Double)] = [:]
        
        for drink in drinks {
            let loc = drink.location.isEmpty ? "Unbekannt" : drink.location
            let current = locations[loc] ?? (0, 0.0)
            locations[loc] = (current.count + 1, current.amount + drink.amount)
        }
        
        return locations.map { ($0.key, $0.value.count, $0.value.amount) }
            .sorted { $0.count > $1.count }
    }
    
    var body: some View {
        VStack(spacing: 20) {
            VStack(alignment: .leading, spacing: 12) {
                Text("Top Lieblingsorte")
                    .font(.headline)
                
                if locationData.isEmpty {
                    ContentUnavailableView(
                        "Keine Daten",
                        systemImage: "location.slash",
                        description: Text("Tracke Spezis mit Orten")
                    )
                    .frame(height: 200)
                } else {
                    Chart {
                        ForEach(locationData.prefix(10), id: \.location) { data in
                            BarMark(
                                x: .value("Anzahl", data.count),
                                y: .value("Ort", data.location)
                            )
                            .foregroundStyle(.blue.gradient)
                        }
                    }
                    .frame(height: max(Double(locationData.prefix(10).count) * 40, 200))
                    .padding()
                    .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 12))
                }
            }
            
            // Detaillierte Liste
            VStack(alignment: .leading, spacing: 12) {
                Text("Alle Orte")
                    .font(.headline)
                
                VStack(spacing: 8) {
                    ForEach(locationData, id: \.location) { data in
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(data.location)
                                    .font(.subheadline.bold())
                                Text("\(data.count) Spezis • \(String(format: "%.1f", data.amount)) L")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            
                            Spacer()
                            
                            Text(String(format: "Ø %.2f L", data.amount / Double(data.count)))
                                .font(.caption)
                                .foregroundStyle(.blue)
                        }
                        .padding()
                        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 8))
                    }
                }
            }
        }
    }
}

// MARK: - Mood Stats
struct MoodStatsView: View {
    let drinks: [SpeziDrink]
    
    var moodData: [(mood: String, count: Int, percentage: Double)] {
        var moods: [String: Int] = [:]
        
        for drink in drinks {
            moods[drink.mood, default: 0] += 1
        }
        
        let total = drinks.count
        return moods.map { 
            ($0.key, $0.value, total > 0 ? Double($0.value) / Double(total) * 100 : 0) 
        }.sorted { $0.count > $1.count }
    }
    
    var body: some View {
        VStack(spacing: 20) {
            VStack(alignment: .leading, spacing: 12) {
                Text("Stimmungsverteilung")
                    .font(.headline)
                
                if moodData.isEmpty {
                    ContentUnavailableView(
                        "Keine Daten",
                        systemImage: "face.smiling",
                        description: Text("Tracke Spezis mit Stimmungen")
                    )
                    .frame(height: 200)
                } else {
                    Chart {
                        ForEach(moodData, id: \.mood) { data in
                            SectorMark(
                                angle: .value("Anzahl", data.count),
                                innerRadius: .ratio(0.5),
                                angularInset: 2
                            )
                            .foregroundStyle(by: .value("Stimmung", data.mood))
                            .annotation(position: .overlay) {
                                Text("\(data.count)")
                                    .font(.caption.bold())
                                    .foregroundStyle(.white)
                            }
                        }
                    }
                    .frame(height: 300)
                    .padding()
                    .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 12))
                }
            }
            
            // Detaillierte Liste
            VStack(alignment: .leading, spacing: 12) {
                Text("Stimmungsdetails")
                    .font(.headline)
                
                VStack(spacing: 8) {
                    ForEach(moodData, id: \.mood) { data in
                        HStack {
                            Text(data.mood)
                                .font(.title2)
                            
                            VStack(alignment: .leading, spacing: 4) {
                                Text("\(data.count) Spezis")
                                    .font(.subheadline.bold())
                                Text(String(format: "%.1f%% aller Einträge", data.percentage))
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            
                            Spacer()
                            
                            // Progress Bar
                            ProgressView(value: data.percentage / 100)
                                .frame(width: 100)
                        }
                        .padding()
                        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 8))
                    }
                }
            }
        }
    }
}

// MARK: - Zero Stats
struct ZeroStatsView: View {
    let drinks: [SpeziDrink]
    
    var zeroCount: Int {
        drinks.filter { $0.isZero }.count
    }
    
    var normalCount: Int {
        drinks.filter { !$0.isZero }.count
    }
    
    var zeroPercentage: Double {
        guard !drinks.isEmpty else { return 0 }
        return Double(zeroCount) / Double(drinks.count) * 100
    }
    
    var totalSavedSugar: Double {
        drinks.filter { $0.isZero }.reduce(0) { $0 + $1.savedSugar }
    }
    
    var equivalentSugarCubes: Int {
        Int(totalSavedSugar / 4) // 1 Würfel ≈ 4g
    }
    
    var body: some View {
        VStack(spacing: 20) {
            // Pie Chart
            VStack(alignment: .leading, spacing: 12) {
                Text("Zero vs. Normal")
                    .font(.headline)
                
                Chart {
                    SectorMark(
                        angle: .value("Count", zeroCount),
                        innerRadius: .ratio(0.5),
                        angularInset: 2
                    )
                    .foregroundStyle(.green.gradient)
                    .annotation(position: .overlay) {
                        VStack {
                            Text("Zero")
                                .font(.caption.bold())
                            Text("\(zeroCount)")
                                .font(.caption2)
                        }
                        .foregroundStyle(.white)
                    }
                    
                    SectorMark(
                        angle: .value("Count", normalCount),
                        innerRadius: .ratio(0.5),
                        angularInset: 2
                    )
                    .foregroundStyle(.orange.gradient)
                    .annotation(position: .overlay) {
                        VStack {
                            Text("Normal")
                                .font(.caption.bold())
                            Text("\(normalCount)")
                                .font(.caption2)
                        }
                        .foregroundStyle(.white)
                    }
                }
                .frame(height: 300)
                .padding()
                .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 12))
            }
            
            // Stats Cards
            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: 16) {
                StatCard(
                    icon: "leaf.fill",
                    title: "Zero Anteil",
                    value: String(format: "%.1f%%", zeroPercentage),
                    color: .green
                )
                
                StatCard(
                    icon: "heart.fill",
                    title: "Zucker gespart",
                    value: String(format: "%.0f g", totalSavedSugar),
                    color: .red
                )
                
                StatCard(
                    icon: "cube.fill",
                    title: "Würfelzucker",
                    value: "\(equivalentSugarCubes) Stk",
                    color: .mint
                )
                
                StatCard(
                    icon: "trophy.fill",
                    title: "Zero Spezis",
                    value: "\(zeroCount)",
                    color: .yellow
                )
            }
            
            // Monatliche Zero-Entwicklung
            VStack(alignment: .leading, spacing: 12) {
                Text("Zero-Entwicklung über Zeit")
                    .font(.headline)
                
                Chart {
                    ForEach(monthlyZeroData(), id: \.month) { data in
                        LineMark(
                            x: .value("Monat", data.month),
                            y: .value("Prozent", data.percentage)
                        )
                        .foregroundStyle(.green)
                        .symbol(.circle)
                        
                        AreaMark(
                            x: .value("Monat", data.month),
                            y: .value("Prozent", data.percentage)
                        )
                        .foregroundStyle(.green.opacity(0.2))
                    }
                }
                .frame(height: 200)
                .padding()
                .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 12))
            }
        }
    }
    
    func monthlyZeroData() -> [(month: String, percentage: Double)] {
        var monthlyData: [String: (zero: Int, total: Int)] = [:]
        
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "MMM yyyy"
        
        for drink in drinks {
            let monthKey = dateFormatter.string(from: drink.timestamp)
            let current = monthlyData[monthKey] ?? (0, 0)
            monthlyData[monthKey] = (
                current.zero + (drink.isZero ? 1 : 0),
                current.total + 1
            )
        }
        
        return monthlyData.sorted { $0.key < $1.key }.map { 
            let percentage = Double($0.value.zero) / Double($0.value.total) * 100
            return ($0.key, percentage)
        }.suffix(6)
    }
}

// MARK: - Timeline Stats
struct TimelineStatsView: View {
    let drinks: [SpeziDrink]
    
    var weekdayData: [(day: String, average: Double)] {
        let calendar = Calendar.current
        var weekdayTotals: [Int: (sum: Double, count: Int)] = [:]
        
        for drink in drinks {
            let weekday = calendar.component(.weekday, from: drink.timestamp)
            let current = weekdayTotals[weekday] ?? (0, 0)
            weekdayTotals[weekday] = (current.sum + drink.amount, current.count + 1)
        }
        
        let dayNames = ["So", "Mo", "Di", "Mi", "Do", "Fr", "Sa"]
        return (1...7).map { day in
            let data = weekdayTotals[day] ?? (0, 1)
            return (dayNames[day - 1], data.sum / Double(data.count))
        }
    }
    
    var hourData: [(hour: Int, count: Int)] {
        var hourCounts: [Int: Int] = [:]
        
        for drink in drinks {
            let hour = Calendar.current.component(.hour, from: drink.timestamp)
            hourCounts[hour, default: 0] += 1
        }
        
        return (0...23).map { hour in
            (hour, hourCounts[hour] ?? 0)
        }
    }
    
    var body: some View {
        VStack(spacing: 20) {
            // Wochentag-Analyse
            VStack(alignment: .leading, spacing: 12) {
                Text("Durchschnitt nach Wochentag")
                    .font(.headline)
                
                Chart {
                    ForEach(weekdayData, id: \.day) { data in
                        BarMark(
                            x: .value("Tag", data.day),
                            y: .value("Ø Liter", data.average)
                        )
                        .foregroundStyle(.purple.gradient)
                    }
                }
                .frame(height: 200)
                .padding()
                .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 12))
            }
            
            // Tageszeit-Analyse
            VStack(alignment: .leading, spacing: 12) {
                Text("Aktivität nach Tageszeit")
                    .font(.headline)
                
                Chart {
                    ForEach(hourData, id: \.hour) { data in
                        BarMark(
                            x: .value("Stunde", data.hour),
                            y: .value("Anzahl", data.count)
                        )
                        .foregroundStyle(.blue.gradient)
                    }
                }
                .frame(height: 200)
                .padding()
                .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 12))
            }
            
            // Insights
            VStack(alignment: .leading, spacing: 12) {
                Text("📌 Insights")
                    .font(.headline)
                
                VStack(spacing: 8) {
                    if let peakDay = weekdayData.max(by: { $0.average < $1.average }) {
                        InsightCard(
                            icon: "calendar",
                            text: "Dein stärkster Tag ist \(peakDay.day) mit Ø \(String(format: "%.2f", peakDay.average)) L"
                        )
                    }
                    
                    if let peakHour = hourData.max(by: { $0.count < $1.count }), peakHour.count > 0 {
                        InsightCard(
                            icon: "clock",
                            text: "Du trinkst am häufigsten um \(peakHour.hour):00 Uhr"
                        )
                    }
                }
            }
        }
    }
}

// MARK: - Helper Views
struct StatCard: View {
    let icon: String
    let title: String
    let value: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 32))
                .foregroundStyle(color)
            
            VStack(spacing: 4) {
                Text(value)
                    .font(.title.bold())
                    .foregroundStyle(color)
                
                Text(title)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 12))
    }
}

struct InsightCard: View {
    let icon: String
    let text: String
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .foregroundStyle(.orange)
                .font(.title3)
            
            Text(text)
                .font(.subheadline)
            
            Spacer()
        }
        .padding()
        .background(.orange.opacity(0.1), in: RoundedRectangle(cornerRadius: 8))
        .overlay(
            RoundedRectangle(cornerRadius: 8)
                .stroke(.orange.opacity(0.3), lineWidth: 1)
        )
    }
}

#Preview {
    MacStatisticsView()
        .modelContainer(for: SpeziDrink.self, inMemory: true)
}
