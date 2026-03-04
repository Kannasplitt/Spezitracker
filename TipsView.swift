//
//  TipsView.swift
//  Spezitracker
//
//  Created by Anthony on 04.03.26.
//

import SwiftUI
import SwiftData
import AppKit

// MARK: - Tipps View (Premium Feature - macOS)
struct MacTipsView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var subscriptions: [UserSubscription]
    @Query private var tips: [SpeziTip]
    
    @State private var selectedCategory = "Alle"
    
    let categories = ["Alle", "Reduktion", "Motivation", "Alternativen"]
    
    var isPremium: Bool {
        subscriptions.first?.isPremium ?? false
    }
    
    var filteredTips: [SpeziTip] {
        if selectedCategory == "Alle" {
            return tips
        }
        return tips.filter { $0.category == selectedCategory }
    }
    
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Header
                VStack(spacing: 8) {
                    Text("💡")
                        .font(.system(size: 60))
                    Text("Tipps & Tricks")
                        .font(.title.bold())
                    Text("So bekommst du deine Spezi-Sucht in den Griff")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                }
                .padding()
                
                // Filter
                Picker("Kategorie", selection: $selectedCategory) {
                    ForEach(categories, id: \.self) { category in
                        Text(category)
                    }
                }
                .pickerStyle(.segmented)
                .padding(.horizontal)
                
                // Tips
                if filteredTips.isEmpty {
                    Button("Standard-Tipps laden") {
                        loadDefaultTips()
                    }
                    .buttonStyle(.borderedProminent)
                    .padding()
                } else {
                    ForEach(filteredTips) { tip in
                        TipCard(tip: tip)
                    }
                    .padding(.horizontal)
                }
            }
            .padding()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .onAppear {
            if tips.isEmpty {
                loadDefaultTips()
            }
        }
    }
    
    func loadDefaultTips() {
        let defaultTips = [
            SpeziTip(
                title: "Wasser statt Spezi",
                content: "Ersetze jedes zweite Spezi durch ein Glas Wasser. Dein Körper wird es dir danken!",
                category: "Reduktion",
                icon: "💧"
            ),
            SpeziTip(
                title: "Kleine Schritte",
                content: "Reduziere deinen Konsum schrittweise um 0,1 L pro Woche. Langsame Veränderungen sind nachhaltiger.",
                category: "Reduktion",
                icon: "👣"
            ),
            SpeziTip(
                title: "Ziele visualisieren",
                content: "Nutze den Kalender, um deine Fortschritte zu sehen. Erfolge motivieren!",
                category: "Motivation",
                icon: "🎯"
            ),
            SpeziTip(
                title: "Belohne dich",
                content: "Wenn du eine Woche unter deinem Ziel bleibst, gönne dir etwas Schönes (außer Spezi 😉)",
                category: "Motivation",
                icon: "🎁"
            ),
            SpeziTip(
                title: "Sprudel mit Zitrone",
                content: "Sprudelwasser mit frischer Zitrone ist eine erfrischende Alternative ohne Zucker.",
                category: "Alternativen",
                icon: "🍋"
            ),
            SpeziTip(
                title: "Tee-Zeit",
                content: "Eistee (selbst gemacht, wenig Zucker) kann das Verlangen nach Spezi reduzieren.",
                category: "Alternativen",
                icon: "🍵"
            ),
            SpeziTip(
                title: "Fruchtschorle",
                content: "Apfel- oder Orangensaftschorle bietet Geschmack mit weniger Zucker als Spezi.",
                category: "Alternativen",
                icon: "🍊"
            ),
            SpeziTip(
                title: "Keine Vorräte",
                content: "Kaufe keine großen Spezi-Vorräte. Was nicht da ist, kann nicht getrunken werden!",
                category: "Reduktion",
                icon: "🚫"
            ),
            SpeziTip(
                title: "Trinke bewusst",
                content: "Genieße dein Spezi bewusst, statt es nebenbei zu trinken. Du wirst weniger brauchen.",
                category: "Motivation",
                icon: "🧘"
            ),
            SpeziTip(
                title: "Community-Support",
                content: "Teile deine Erfolge mit Freunden. Gemeinsam fällt die Reduktion leichter!",
                category: "Motivation",
                icon: "👥"
            ),
        ]
        
        for tip in defaultTips {
            modelContext.insert(tip)
        }
    }
}

struct TipCard: View {
    let tip: SpeziTip
    
    var body: some View {
        HStack(alignment: .top, spacing: 16) {
            Text(tip.icon)
                .font(.system(size: 40))
            
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text(tip.title)
                        .font(.headline)
                    Spacer()
                    Text(tip.category)
                        .font(.caption)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(categoryColor.opacity(0.2))
                        .foregroundStyle(categoryColor)
                        .clipShape(Capsule())
                }
                
                Text(tip.content)
                    .font(.body)
                    .foregroundStyle(.secondary)
            }
        }
        .padding()
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 16))
    }
    
    var categoryColor: Color {
        switch tip.category {
        case "Reduktion": return .red
        case "Motivation": return .green
        case "Alternativen": return .blue
        default: return .gray
        }
    }
}

#Preview {
    MacTipsView()
        .modelContainer(for: SpeziTip.self, inMemory: true)
}
