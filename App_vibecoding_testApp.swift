//
//  SpezitrackerApp.swift
//  Spezitracker
//
//  Created by Anthony on 04.03.26.
//

import SwiftUI
import SwiftData

@main
struct SpezitrackerApp: App {
    var sharedModelContainer: ModelContainer = {
        // Versuche zuerst mit dem einfacheren Ansatz
        do {
            return try ModelContainer(
                for: SpeziDrink.self,
                DailyGoal.self,
                UserSubscription.self,
                UserSettings.self,
                SpeziTip.self
            )
        } catch {
            print("⚠️ ModelContainer Fehler: \(error)")
            print("Fehlerbeschreibung: \(error.localizedDescription)")
            
            // Versuche die Datenbank zu löschen und neu zu erstellen
            let fileManager = FileManager.default
            if let appSupport = fileManager.urls(for: .applicationSupportDirectory, in: .userDomainMask).first {
                let storeURL = appSupport.appendingPathComponent("default.store")
                
                print("Versuche Datenbank zu löschen bei: \(storeURL.path)")
                
                // Lösche alle Datenbank-Dateien
                let extensions = ["", "-wal", "-shm"]
                for ext in extensions {
                    let fileURL = ext.isEmpty ? storeURL : URL(fileURLWithPath: storeURL.path + ext)
                    if fileManager.fileExists(atPath: fileURL.path) {
                        try? fileManager.removeItem(at: fileURL)
                        print("✅ Gelöscht: \(fileURL.lastPathComponent)")
                    }
                }
                
                // Versuche erneut
                do {
                    let container = try ModelContainer(
                        for: SpeziDrink.self,
                        DailyGoal.self,
                        UserSubscription.self,
                        UserSettings.self,
                        SpeziTip.self
                    )
                    print("✅ Neue Datenbank erfolgreich erstellt")
                    return container
                } catch {
                    print("❌ Zweiter Versuch fehlgeschlagen: \(error)")
                    fatalError("Could not create ModelContainer after reset: \(error)")
                }
            }
            
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(sharedModelContainer)
    }
}
