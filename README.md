# 🍋🍊 Spezitracker (macOS)

Eine macOS-App, die Menschen hilft, ihre Paulaner Spezi-Sucht in den Griff zu bekommen! 

## 🎯 Features

### 🆓 Free Features

#### 📊 Dashboard & Tracking
- Tracke deine Spezi-Drinks mit Menge, Ort, Stimmung und Notizen
- Visualisiere deinen täglichen und wöchentlichen Konsum
- Setze tägliche Ziele für deinen maximalen Konsum
- Farbcodierte Status-Anzeige (Grün = gut, Orange = Vorsicht, Rot = zu viel!)
- 7-Tage-Chart zur Visualisierung deines Verlaufs

#### 🏆 Achievement System (NEU!)
- **15 verschiedene Achievements** in 4 Kategorien
- **Tracking**: Erster Spezi, 10/50/100 Spezis, Mit Foto
- **Reduktion**: 3/7/30 Tage Streak unter Ziel, Erfolgreiche Woche
- **Zero**: Erster Zero, 10 Zeros, 500g/1kg Zucker gespart
- **Streak**: 7/30 Tage hintereinander getrackt
- Visuelle Unlock-Banner mit Animation
- Fortschrittsanzeige und Kategorie-Filter
- Persistente Speicherung aller Achievements

#### 🔔 Benachrichtigungen (NEU!)
- **Tägliche Erinnerung**: Tracke deine Spezis jeden Tag (konfigurierbare Uhrzeit)
- **Ziel-Warnungen**: Werde gewarnt bei 80% des Tagesziels
- **Wöchentlicher Report**: Jeden Sonntag deine Zusammenfassung
- **Achievement-Notifications**: Sofortige Benachrichtigung bei Unlock
- Vollständig konfigurierbar in den Einstellungen

#### 📸 Foto-Upload
- Füge Fotos zu jedem Spezi-Eintrag hinzu via NSOpenPanel
- Erstelle eine visuelle Galerie deiner Spezi-Momente
- Unterstützt JPEG, PNG und HEIC-Formate

#### 🎨 Design-Auswahl
- Wähle zwischen hellem, dunklem oder automatischem Farbschema
- Einstellungen werden persistent gespeichert
- Gilt app-weit

### 👑 Premium Features

#### 📈 Erweiterte Statistiken (NEU!)
- **Übersicht**: 6 Statistik-Cards mit Gesamt-Daten
- **Lieblingsorte**: Bar-Chart deiner Top-Locations
- **Stimmungsanalyse**: Pie-Chart und detaillierte Verteilung
- **Zero vs. Normal**: Verhältnis, gesparter Zucker, Entwicklung
- **Zeitverlauf**: Wochentag-Analyse & Tageszeit-Heatmap
- **Insights**: Automatische Muster-Erkennung
- Monatlicher/Jährlicher Vergleich mit Charts

#### 📅 Spezi-Kalender
- Monatliche Kalender-Ansicht deines Konsums
- Farbcodierte Tage basierend auf Konsum
- Detailansicht für jeden Tag
- Navigation durch Monate
- Heute-Markierung

#### 💡 Tipps & Tricks
- Professionelle Tipps zur Reduktion des Spezi-Konsums
- Kategorien: Reduktion, Motivation, Alternativen
- 10 vorinstallierte Tipps
- Filterbare Ansicht nach Kategorie

#### 🎮 Spezi 4-Gewinnt Minigame
- Klassisches 4-Gewinnt mit Spezi-Flaschen (🍊 vs 🍋)
- Highscore-System
- Persistente Score-Speicherung
- Win-Detection-Algorithmus
- Unentschieden-Erkennung

## 🏗️ Technische Details

### Architektur
- **SwiftUI** - Modernes UI-Framework
- **SwiftData** - Persistente Datenspeicherung
- **Swift Charts** - Datenvisualisierung
- **AppKit (NSOpenPanel)** - Foto-Integration für macOS
- **MVVM-Pattern** - Saubere Architektur

### Datenmodelle
- `SpeziDrink` - Drink-Einträge mit Fotos (Data)
- `DailyGoal` - Tagesziele
- `UserSubscription` - Premium-Status
- `UserSettings` - App-Einstellungen (Farbschema, Highscore)
- `SpeziTip` - Tipps & Tricks
- `Achievement` - Achievement-System mit 15 Achievements (NEU!)

### Plattform-Support
- **macOS 15+** - NavigationSplitView mit Sidebar
- Optimiert für Maus/Trackpad-Interaktion
- Native macOS-Dialoge und Panels

### macOS-spezifische Features
- `NSOpenPanel` für Dateiauswahl
- `NSImage` für Bildverarbeitung
- NavigationSplitView mit klassischer Sidebar
- macOS-typische Form-Styles und Layouts

## 📱 UI-Struktur

### Sidebar
- Navigation zu allen Features
- Live-Statistiken (Heute, Diese Woche)
- Premium-Status-Anzeige
- Plus-Button zum Hinzufügen

### Detail Views
- Dashboard mit Charts und Verlauf
- Kalender mit Monatsansicht (Premium)
- Tipps mit Kategoriefilter (Premium)
- Minigame mit Highscore (Premium)
- Erweiterte Statistiken (Premium)
- Achievements-Übersicht
- Einstellungen mit Debug-Tools

## 🚀 Installation

1. Projekt in Xcode öffnen
2. macOS als Target auswählen
3. Build & Run (⌘R)

## 🎮 Bedienung

### Spezi hinzufügen
1. Plus-Button in der Toolbar klicken
2. Menge mit Slider oder Preset-Buttons wählen
3. Optional Foto via "Foto auswählen" hinzufügen
4. Ort, Stimmung und Notizen eingeben
5. "Fertig" klicken

### Premium aktivieren (Debug)
1. Zu "Einstellungen" navigieren
2. Im Debug-Bereich "Premium aktivieren" klicken
3. Kalender, Tipps, Statistiken und Minigame werden freigeschaltet

## 🎯 Roadmap

Mögliche zukünftige Features:
- [x] **Achievement System** - 15 Achievements in 4 Kategorien ✅
- [x] **Benachrichtigungen** - Tägliche Reminder, Ziel-Warnungen, Wöchentliche Reports ✅
- [x] **Erweiterte Statistiken** - Lieblingsorte, Stimmung, Zero-Analyse, Zeitverlauf ✅
- [ ] StoreKit-Integration für echte In-App-Purchases
- [ ] iCloud-Sync zwischen Geräten
- [ ] Widgets für Notification Center
- [ ] Export von Statistiken als PDF
- [ ] macOS Menu Bar App
- [ ] Shortcuts-Integration
- [ ] Apple Silicon-Optimierungen

## 🧑‍💻 Entwickelt mit

- Swift 6.0+
- SwiftUI
- SwiftData
- AppKit (NSOpenPanel, NSImage)
- Xcode 16+
- macOS 15+

## 📝 Dateien

- `Item.swift` - Alle SwiftData-Modelle (inkl. Achievement)
- `SpezitrackerApp.swift` - App Entry Point
- `ContentView.swift` - Haupt-UI mit NavigationSplitView
- `MacCalendarView.swift` - Premium: Kalender
- `TipsView.swift` - Premium: Tipps & Tricks
- `MacGameView.swift` - Premium: 4-Gewinnt
- `MacStatisticsView.swift` - Premium: Erweiterte Statistiken (NEU!)
- `MacAchievementsView.swift` - Achievement-Übersicht (NEU!)
- `MacSettingsView.swift` - Einstellungen & Premium-Upgrade
- `AchievementManager.swift` - Achievement-Logik & Prüfung (NEU!)
- `NotificationManager.swift` - Benachrichtigungs-System (NEU!)
- `AchievementBannerView.swift` - Unlock-Banner UI (NEU!)

**Hinweis:** Die App ist speziell für macOS optimiert. Für iOS/iPadOS würde eine separate Implementation mit TabView und UIKit-Komponenten benötigt.

## 📝 Lizenz

Dieses Projekt wurde zum Lernen und als Demo erstellt.

---

**Viel Erfolg beim In-Den-Griff-Kriegen deiner Spezi-Sucht! 🍋🍊** 
