# 🔄 Rebranding: "App vibecoding test" → "Spezitracker"

## Durchgeführte Änderungen

Alle Dateien wurden von den alten Bezeichnungen befreit und mit dem neuen Namen **"Spezitracker"** versehen.

### ✅ Aktualisierte Dateien

#### Haupt-App-Dateien
- ✅ `App_vibecoding_testApp.swift` → Struct jetzt: `SpezitrackerApp`
- ✅ `ContentView.swift` - Header aktualisiert
- ✅ `Item.swift` - Header aktualisiert

#### View-Dateien
- ✅ `MacCalendarView.swift` - Header aktualisiert
- ✅ `MacGameView.swift` - Header aktualisiert
- ✅ `MacReelsView.swift` - Header aktualisiert
- ✅ `MacSettingsView.swift` - Header aktualisiert
- ✅ `TipsView.swift` - Header aktualisiert
- ✅ `MobileContentView.swift` - Header aktualisiert
- ✅ `ReelsView.swift` - Header aktualisiert

#### Neue Feature-Dateien
- ✅ `AchievementManager.swift` - Header aktualisiert
- ✅ `AchievementBannerView.swift` - Header aktualisiert
- ✅ `NotificationManager.swift` - Header aktualisiert
- ✅ `MacStatisticsView.swift` - Header aktualisiert

#### Test-Dateien
- ✅ `App_vibecoding_testTests.swift` → `SpezitrackerTests`
- ✅ `App_vibecoding_testUITests.swift` → `SpezitrackerUITests`
- ✅ `App_vibecoding_testUITestsLaunchTests.swift` → `SpezitrackerUITestsLaunchTests`

#### Dokumentation
- ✅ `README.md` - Titel und Dateinamen aktualisiert
- ✅ `NEW_FEATURES.md` - Erwähnung aktualisiert

---

## 🔧 Nächste Schritte in Xcode

Da ich nur den Code aktualisieren konnte, musst du in Xcode noch folgende Schritte manuell durchführen:

### 1. Projekt umbenennen
1. Selektiere das Projekt im Project Navigator
2. Klicke auf den Projektnamen oben
3. Drücke Enter und benenne es um zu: **Spezitracker**
4. Xcode fragt ob du alle Referenzen aktualisieren willst → **Rename**

### 2. Target umbenennen
1. Gehe zu den Project Settings
2. Wähle das Target "App vibecoding test"
3. Drücke Enter und benenne es um zu: **Spezitracker**

### 3. Bundle Identifier anpassen
1. Gehe zu Target → Signing & Capabilities
2. Ändere Bundle Identifier zu: `com.yourname.Spezitracker`

### 4. Scheme umbenennen
1. Product → Scheme → Manage Schemes
2. Wähle "App vibecoding test" aus
3. Benenne es um zu: **Spezitracker**

### 5. Dateinamen umbenennen
In Xcode kannst du folgende Dateien direkt umbenennen (Right-Click → Rename):
- `App_vibecoding_testApp.swift` → `SpezitrackerApp.swift`
- `App_vibecoding_testTests.swift` → `SpezitrackerTests.swift`
- `App_vibecoding_testUITests.swift` → `SpezitrackerUITests.swift`
- `App_vibecoding_testUITestsLaunchTests.swift` → `SpezitrackerUITestsLaunchTests.swift`

### 6. Test-Targets umbenennen
1. Project Settings → Targets
2. Benenne um:
   - "App vibecoding testTests" → "SpezitrackerTests"
   - "App vibecoding testUITests" → "SpezitrackerUITests"

### 7. Datenbank zurücksetzen (Optional)
Falls die App bereits auf deinem Mac installiert war:
1. Lösche die App aus dem Applications-Ordner
2. Lösche Application Support Daten:
   ```
   ~/Library/Application Support/App vibecoding test/
   ```
3. Build & Run neu in Xcode

---

## ✅ Was bereits erledigt ist

- ✅ Alle Datei-Header von "App vibecoding test" auf "Spezitracker" geändert
- ✅ App-Struct Name geändert (`SpezitrackerApp`)
- ✅ Test-Struct Namen geändert
- ✅ README mit neuem Namen aktualisiert
- ✅ Dokumentation aktualisiert
- ✅ Keine "vibecoding" oder "test" Referenzen mehr im Code

---

## 📦 Zusammenfassung

**Vorher:**
- Projekt: "App vibecoding test"
- App-Struct: `App_vibecoding_testApp`
- Bundle ID: vermutlich `com.yourname.App-vibecoding-test`

**Nachher:**
- Projekt: "Spezitracker"
- App-Struct: `SpezitrackerApp`
- Bundle ID: `com.yourname.Spezitracker`

---

**🎉 Deine App heißt jetzt offiziell "Spezitracker"!**
