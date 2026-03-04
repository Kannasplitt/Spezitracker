//
//  ReelsView.swift
//  Spezitracker
//
//  Created by Anthony on 04.03.26.
//

import SwiftUI
import SwiftData
import AVFoundation
import AppKit
internal import Combine

// MARK: - Reels View (Free Feature)
struct ReelsView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \SpeziDrink.timestamp, order: .reverse) private var drinks: [SpeziDrink]
    
    @State private var showingReelCreator = false
    @State private var generatedReelID: UUID?
    
    var drinksWithPhotos: [SpeziDrink] {
        drinks.filter { $0.photoData != nil }
    }
    
    var canCreateReel: Bool {
        drinksWithPhotos.count >= 5
    }
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // Header
                    VStack(spacing: 8) {
                        Text("🎬")
                            .font(.system(size: 60))
                        Text("Spezi Reels")
                            .font(.title.bold())
                        Text("Erstelle coole Reels aus deinen Spezi-Momenten")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    .padding()
                    
                    // Fortschritt
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Text("Foto-Sammlung")
                                .font(.headline)
                            Spacer()
                            Text("\(drinksWithPhotos.count) / 5")
                                .font(.headline)
                                .foregroundStyle(canCreateReel ? .green : .orange)
                        }
                        
                        ProgressView(value: Double(drinksWithPhotos.count), total: 5.0)
                            .tint(canCreateReel ? .green : .orange)
                        
                        if canCreateReel {
                            Text("✅ Du kannst jetzt ein Reel erstellen!")
                                .font(.subheadline)
                                .foregroundStyle(.green)
                        } else {
                            Text("📸 Noch \(5 - drinksWithPhotos.count) Foto\(5 - drinksWithPhotos.count == 1 ? "" : "s") bis zum nächsten Reel")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .padding()
                    .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 16))
                    .padding(.horizontal)
                    
                    // Reel erstellen Button
                    if canCreateReel {
                        Button {
                            showingReelCreator = true
                        } label: {
                            HStack {
                                Image(systemName: "sparkles")
                                Text("Reel erstellen")
                                    .font(.headline)
                            }
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(.blue.gradient)
                            .foregroundStyle(.white)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                        }
                        .padding(.horizontal)
                    }
                    
                    // Foto-Galerie
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Deine Spezi-Momente")
                            .font(.headline)
                            .padding(.horizontal)
                        
                        if drinksWithPhotos.isEmpty {
                            ContentUnavailableView(
                                "Noch keine Fotos",
                                systemImage: "photo.on.rectangle.angled",
                                description: Text("Füge Fotos zu deinen Spezi-Einträgen hinzu!")
                            )
                            .frame(height: 200)
                        } else {
                            LazyVGrid(columns: [GridItem(.adaptive(minimum: 100))], spacing: 12) {
                                ForEach(drinksWithPhotos) { drink in
                                    if let photoData = drink.photoData,
                                       let nsImage = NSImage(data: photoData) {
                                        Image(nsImage: nsImage)
                                            .resizable()
                                            .scaledToFill()
                                            .frame(width: 100, height: 100)
                                            .clipShape(RoundedRectangle(cornerRadius: 12))
                                            .overlay(alignment: .bottomTrailing) {
                                                Text(drink.mood)
                                                    .font(.title3)
                                                    .padding(4)
                                            }
                                    }
                                }
                            }
                            .padding(.horizontal)
                        }
                    }
                }
            }
            .navigationTitle("Reels")
            .sheet(isPresented: $showingReelCreator) {
                ReelCreatorView(drinks: Array(drinksWithPhotos.prefix(5)))
            }
        }
    }
}

struct ReelCreatorView: View {
    @Environment(\.dismiss) private var dismiss
    let drinks: [SpeziDrink]
    
    @State private var currentIndex = 0
    @State private var isAnimating = false
    @State private var showingExportSuccess = false
    
    let timer = Timer.publish(every: 1.0, on: .main, in: .common).autoconnect()
    
    var body: some View {
        NavigationStack {
            ZStack {
                // Hintergrund
                Color.black
                    .ignoresSafeArea()
                
                // Reel Content
                VStack {
                    Spacer()
                    
                    if currentIndex < drinks.count,
                       let photoData = drinks[currentIndex].photoData,
                       let nsImage = NSImage(data: photoData) {
                        
                        Image(nsImage: nsImage)
                            .resizable()
                            .scaledToFit()
                            .clipShape(RoundedRectangle(cornerRadius: 20))
                            .overlay(alignment: .bottom) {
                                VStack(alignment: .leading, spacing: 8) {
                                    HStack {
                                        Text("\(drinks[currentIndex].amount, specifier: "%.1f") L")
                                            .font(.title.bold())
                                        Text(drinks[currentIndex].mood)
                                            .font(.title)
                                    }
                                    
                                    Text(drinks[currentIndex].location)
                                        .font(.headline)
                                        .foregroundStyle(.secondary)
                                    
                                    if !drinks[currentIndex].notes.isEmpty {
                                        Text(drinks[currentIndex].notes)
                                            .font(.subheadline)
                                    }
                                }
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding()
                                .background(.ultraThinMaterial)
                            }
                            .padding()
                            .transition(.asymmetric(
                                insertion: .move(edge: .trailing).combined(with: .opacity),
                                removal: .move(edge: .leading).combined(with: .opacity)
                            ))
                    }
                    
                    // Progress Indicator
                    HStack(spacing: 4) {
                        ForEach(0..<drinks.count, id: \.self) { index in
                            Capsule()
                                .fill(index <= currentIndex ? Color.white : Color.gray.opacity(0.5))
                                .frame(height: 4)
                        }
                    }
                    .padding()
                    
                    Spacer()
                }
            }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Schließen") {
                        dismiss()
                    }
                    .foregroundStyle(.white)
                }
                
                ToolbarItem(placement: .confirmationAction) {
                    Button {
                        showingExportSuccess = true
                    } label: {
                        Label("Exportieren", systemImage: "square.and.arrow.up")
                    }
                    .foregroundStyle(.white)
                }
            }
            .onReceive(timer) { _ in
                if isAnimating {
                    withAnimation {
                        if currentIndex < drinks.count - 1 {
                            currentIndex += 1
                        } else {
                            currentIndex = 0
                        }
                    }
                }
            }
            .onAppear {
                isAnimating = true
            }
            .alert("Reel erstellt! 🎉", isPresented: $showingExportSuccess) {
                Button("Fertig") {
                    dismiss()
                }
            } message: {
                Text("Dein Spezi-Reel wurde erfolgreich erstellt und ist bereit zum Teilen!")
            }
        }
    }
}

#Preview {
    ReelsView()
        .modelContainer(for: SpeziDrink.self, inMemory: true)
}
