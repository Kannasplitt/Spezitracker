//
//  MacAchievementsView.swift
//  App vibecoding test
//
//  Created by Anthony on 04.03.26.
//

import SwiftUI
import SwiftData

struct MacAchievementsView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var achievements: [Achievement]
    @State private var selectedCategory: String = "all"
    
    let categories = [
        ("all", "Alle", "star.fill"),
        ("tracking", "Tracking", "chart.bar.fill"),
        ("reduction", "Reduktion", "arrow.down.circle.fill"),
        ("zero", "Zero", "leaf.fill"),
        ("streak", "Streaks", "flame.fill")
    ]
    
    var filteredAchievements: [Achievement] {
        if selectedCategory == "all" {
            return achievements
        }
        return achievements.filter { $0.category == selectedCategory }
    }
    
    var unlockedCount: Int {
        achievements.filter { $0.isUnlocked }.count
    }
    
    var totalCount: Int {
        achievements.count
    }
    
    var progressPercentage: Double {
        guard totalCount > 0 else { return 0 }
        return Double(unlockedCount) / Double(totalCount)
    }
    
    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Header
                VStack(spacing: 12) {
                    Text("🏆")
                        .font(.system(size: 60))
                    
                    Text("Achievements")
                        .font(.largeTitle.bold())
                    
                    Text("\(unlockedCount) von \(totalCount) freigeschaltet")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    
                    // Fortschrittsbalken
                    VStack(spacing: 8) {
                        ProgressView(value: progressPercentage)
                            .tint(.orange)
                            .frame(maxWidth: 400)
                        
                        Text(String(format: "%.0f%%", progressPercentage * 100))
                            .font(.headline)
                            .foregroundStyle(.orange)
                    }
                }
                .padding(.top, 32)
                
                // Kategorie-Filter
                HStack(spacing: 12) {
                    ForEach(categories, id: \.0) { category in
                        Button {
                            withAnimation {
                                selectedCategory = category.0
                            }
                        } label: {
                            HStack {
                                Image(systemName: category.2)
                                Text(category.1)
                            }
                            .padding(.horizontal, 16)
                            .padding(.vertical, 8)
                            .background(
                                selectedCategory == category.0 ?
                                    .orange.opacity(0.2) : .clear,
                                in: RoundedRectangle(cornerRadius: 8)
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: 8)
                                    .stroke(
                                        selectedCategory == category.0 ? .orange : .gray.opacity(0.3),
                                        lineWidth: selectedCategory == category.0 ? 2 : 1
                                    )
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal)
                
                // Achievements Grid
                LazyVGrid(columns: [
                    GridItem(.adaptive(minimum: 280, maximum: 320), spacing: 16)
                ], spacing: 16) {
                    ForEach(filteredAchievements.sorted(by: { 
                        // Unlocked zuerst, dann nach Datum
                        if $0.isUnlocked != $1.isUnlocked {
                            return $0.isUnlocked && !$1.isUnlocked
                        }
                        return ($0.unlockedDate ?? .distantPast) > ($1.unlockedDate ?? .distantPast)
                    })) { achievement in
                        AchievementCard(achievement: achievement)
                    }
                }
                .padding(.horizontal)
                .padding(.bottom, 32)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .onAppear {
            // Initialisiere Standard-Achievements
            AchievementManager.shared.initializeDefaultAchievements(context: modelContext)
        }
    }
}

struct AchievementCard: View {
    let achievement: Achievement
    
    var categoryColor: Color {
        switch achievement.category {
        case "tracking": return .blue
        case "reduction": return .green
        case "zero": return .mint
        case "streak": return .orange
        default: return .gray
        }
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                // Icon
                ZStack {
                    Circle()
                        .fill(achievement.isUnlocked ? 
                            categoryColor.opacity(0.2) : 
                            .gray.opacity(0.1))
                        .frame(width: 60, height: 60)
                    
                    Image(systemName: achievement.icon)
                        .font(.system(size: 28))
                        .foregroundStyle(achievement.isUnlocked ? 
                            categoryColor : 
                            .gray.opacity(0.5))
                }
                
                Spacer()
                
                // Status
                if achievement.isUnlocked {
                    VStack(alignment: .trailing, spacing: 2) {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundStyle(.green)
                            .font(.title2)
                        
                        if let date = achievement.unlockedDate {
                            Text(date, format: .dateTime.day().month().year())
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                        }
                    }
                } else {
                    Image(systemName: "lock.fill")
                        .foregroundStyle(.gray.opacity(0.4))
                        .font(.title2)
                }
            }
            
            // Titel
            Text(achievement.title)
                .font(.headline)
                .foregroundStyle(achievement.isUnlocked ? .primary : .secondary)
            
            // Beschreibung
            Text(achievement.achievementDescription)
                .font(.caption)
                .foregroundStyle(.secondary)
                .lineLimit(2)
            
            // Kategorie Badge
            HStack {
                Text(categoryName(achievement.category))
                    .font(.caption2)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(categoryColor.opacity(0.2), in: Capsule())
                    .foregroundStyle(categoryColor)
                
                Spacer()
            }
        }
        .padding()
        .frame(maxWidth: .infinity, minHeight: 180)
        .background(
            achievement.isUnlocked ?
                .regularMaterial :
                .ultraThinMaterial,
            in: RoundedRectangle(cornerRadius: 12)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(
                    achievement.isUnlocked ?
                        categoryColor.opacity(0.3) :
                        .gray.opacity(0.1),
                    lineWidth: achievement.isUnlocked ? 2 : 1
                )
        )
        .opacity(achievement.isUnlocked ? 1.0 : 0.6)
    }
    
    func categoryName(_ category: String) -> String {
        switch category {
        case "tracking": return "Tracking"
        case "reduction": return "Reduktion"
        case "zero": return "Zero"
        case "streak": return "Streak"
        default: return "Allgemein"
        }
    }
}

#Preview {
    MacAchievementsView()
        .modelContainer(for: Achievement.self, inMemory: true)
}
