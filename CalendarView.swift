//
//  CalendarView.swift
//  App vibecoding test
//
//  Created by Anthony on 04.03.26.
//

import SwiftUI
import SwiftData

// MARK: - Kalender View (Premium Feature)
struct CalendarView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \SpeziDrink.timestamp, order: .reverse) private var drinks: [SpeziDrink]
    @Query private var subscriptions: [UserSubscription]
    
    @State private var selectedDate = Date()
    @State private var selectedMonth = Date()
    
    var isPremium: Bool {
        subscriptions.first?.isPremium ?? false
    }
    
    var calendar: Calendar {
        Calendar.current
    }
    
    var body: some View {
        NavigationStack {
            if isPremium {
                ScrollView {
                    VStack(spacing: 20) {
                        // Monatsnavigation
                        HStack {
                            Button {
                                selectedMonth = calendar.date(byAdding: .month, value: -1, to: selectedMonth) ?? selectedMonth
                            } label: {
                                Image(systemName: "chevron.left")
                            }
                            
                            Spacer()
                            
                            Text(selectedMonth, format: .dateTime.month(.wide).year())
                                .font(.title2.bold())
                            
                            Spacer()
                            
                            Button {
                                selectedMonth = calendar.date(byAdding: .month, value: 1, to: selectedMonth) ?? selectedMonth
                            } label: {
                                Image(systemName: "chevron.right")
                            }
                        }
                        .padding()
                        
                        // Kalender Grid
                        LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 7), spacing: 12) {
                            // Wochentage
                            ForEach(["Mo", "Di", "Mi", "Do", "Fr", "Sa", "So"], id: \.self) { day in
                                Text(day)
                                    .font(.caption.bold())
                                    .foregroundStyle(.secondary)
                            }
                            
                            // Tage des Monats
                            ForEach(daysInMonth(), id: \.self) { date in
                                if let date = date {
                                    DayCell(date: date, drinks: drinksForDate(date))
                                        .onTapGesture {
                                            selectedDate = date
                                        }
                                } else {
                                    Color.clear
                                        .frame(height: 60)
                                }
                            }
                        }
                        .padding()
                        
                        // Details für ausgewählten Tag
                        VStack(alignment: .leading, spacing: 12) {
                            Text(selectedDate, format: .dateTime.day().month(.wide))
                                .font(.headline)
                            
                            let dayDrinks = drinksForDate(selectedDate)
                            let total = dayDrinks.reduce(0) { $0 + $1.amount }
                            
                            HStack {
                                Text("\(total, specifier: "%.1f") L")
                                    .font(.title.bold())
                                Text("(\(dayDrinks.count) Spezi\(dayDrinks.count == 1 ? "" : "s"))")
                                    .foregroundStyle(.secondary)
                            }
                            
                            if !dayDrinks.isEmpty {
                                Divider()
                                
                                ForEach(dayDrinks) { drink in
                                    HStack {
                                        Text(drink.timestamp, format: .dateTime.hour().minute())
                                            .foregroundStyle(.secondary)
                                        Text("\(drink.amount, specifier: "%.1f") L")
                                            .font(.headline)
                                        if !drink.location.isEmpty && drink.location != "Unbekannt" {
                                            Text("• \(drink.location)")
                                                .foregroundStyle(.secondary)
                                        }
                                        Spacer()
                                        Text(drink.mood)
                                    }
                                }
                            }
                        }
                        .padding()
                        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 16))
                        .padding(.horizontal)
                    }
                }
                .navigationTitle("📅 Spezi-Kalender")
            } else {
                PremiumLockedView(featureName: "Kalender")
            }
        }
    }
    
    func daysInMonth() -> [Date?] {
        var days: [Date?] = []
        
        let components = calendar.dateComponents([.year, .month], from: selectedMonth)
        guard let firstDayOfMonth = calendar.date(from: components) else { return [] }
        
        let range = calendar.range(of: .day, in: .month, for: firstDayOfMonth)!
        let firstWeekday = calendar.component(.weekday, from: firstDayOfMonth)
        
        // Montag = 1, Sonntag = 7 (deutsche Wochenansicht)
        let startingSpaces = (firstWeekday == 1 ? 6 : firstWeekday - 2)
        
        for _ in 0..<startingSpaces {
            days.append(nil)
        }
        
        for day in range {
            var dateComponents = components
            dateComponents.day = day
            days.append(calendar.date(from: dateComponents))
        }
        
        return days
    }
    
    func drinksForDate(_ date: Date) -> [SpeziDrink] {
        drinks.filter { calendar.isDate($0.timestamp, inSameDayAs: date) }
    }
}

struct DayCell: View {
    let date: Date
    let drinks: [SpeziDrink]
    
    var total: Double {
        drinks.reduce(0) { $0 + $1.amount }
    }
    
    var isToday: Bool {
        Calendar.current.isDateInToday(date)
    }
    
    var body: some View {
        VStack(spacing: 4) {
            Text(date, format: .dateTime.day())
                .font(.headline)
                .foregroundStyle(isToday ? .white : .primary)
            
            if total > 0 {
                Text("\(total, specifier: "%.1f")L")
                    .font(.caption2.bold())
                    .foregroundStyle(colorForAmount)
            } else {
                Text("—")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
        }
        .frame(height: 60)
        .frame(maxWidth: .infinity)
        .background(isToday ? Color.blue : Color.clear)
        .background(.regularMaterial.opacity(total > 0 ? 0.5 : 0.2))
        .clipShape(RoundedRectangle(cornerRadius: 8))
    }
    
    var colorForAmount: Color {
        if total <= 0.5 { return .green }
        if total <= 1.0 { return .orange }
        return .red
    }
}

#Preview {
    CalendarView()
        .modelContainer(for: SpeziDrink.self, inMemory: true)
}
