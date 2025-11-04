# System Monitor Widget pro macOS

Widget pro macOS zobrazující využití systémových prostředků (CPU, RAM, disk) přímo na ploše.

## Funkce

- 📊 **CPU Monitoring** - Sledování využití procesoru v reálném čase
- 💾 **RAM Monitoring** - Zobrazení využití operační paměti
- 💿 **Disk Monitoring** - Kontrola využití diskového prostoru
- 🎨 **Tři velikosti widgetu** - Malý, střední a velký
- ⚡ **Automatická aktualizace** - Každých 5 sekund

## Jak nastavit projekt v Xcode

### 1. Vytvoření projektu

1. Otevři **Xcode**
2. Vyber **File** → **New** → **Project**
3. Vyber **macOS** → **App**
4. Pojmenuj projekt: `SystemMonitor`
5. Bundle Identifier: `com.yourname.SystemMonitor`
6. Vyber **SwiftUI** a **Swift**

### 2. Přidání Widget Extension

1. V Xcode: **File** → **New** → **Target**
2. Vyber **macOS** → **Widget Extension**
3. Pojmenuj: `SystemMonitorWidget`
4. **Odškrtni** "Include Configuration Intent"
5. Klikni **Finish**

### 3. Přidání souborů

Nahraď nebo přidej tyto soubory do projektu:

**Do hlavního app targetu:**
- `SystemMonitorApp.swift`
- `ContentView.swift`
- `SystemMonitor.swift` ⚠️ **Musí být sdílený s widgetem!**

**Do widget extension targetu:**
- `SystemMonitorWidget.swift`
- `SystemMonitorWidgetBundle.swift`
- `SystemMonitor.swift` ⚠️ **Sdílený soubor!**

### 4. Konfigurace Target Membership

⚠️ **Důležité:** Soubor `SystemMonitor.swift` musí být přidán do obou targetů:

1. Vyber `SystemMonitor.swift` v Project Navigatoru
2. V pravém panelu (File Inspector) najdi **Target Membership**
3. Zaškrtni **obě checkboxy**:
   - ✅ SystemMonitor (hlavní app)
   - ✅ SystemMonitorWidgetExtension

### 5. Spuštění

1. Vyber jako target **SystemMonitor** (hlavní app)
2. Stiskni **Cmd+R** pro spuštění
3. Pro widget:
   - Vyber target **SystemMonitorWidgetExtension**
   - Stiskni **Cmd+R**
   - Xcode otevře widget galerii kde můžeš widget přidat

## Velikosti widgetu

### Small (Malý)
- Kompaktní zobrazení
- Ikony + procenta
- Ideální pro rychlý přehled

### Medium (Střední)
- Detailnější zobrazení
- Popisky + kruhové grafy
- Doporučená velikost

### Large (Velký)
- Plné detaily
- Progress bary
- Časové razítko poslední aktualizace

## Přizpůsobení

### Změna intervalu aktualizace

V souboru `SystemMonitorWidget.swift`, funkce `getTimeline`:

```swift
// Změň hodnotu 5 na požadovaný počet sekund
let nextUpdate = Calendar.current.date(byAdding: .second, value: 5, to: Date())!
```

### Změna barev

V definicích view můžeš změnit barvy:

```swift
// CPU - modrá
StatRow(icon: "cpu", value: entry.cpuUsage, color: .blue)

// RAM - zelená
StatRow(icon: "memorychip", value: entry.ramUsage, color: .green)

// Disk - oranžová
StatRow(icon: "internaldrive", value: entry.diskUsage, color: .orange)
```

## Systémové požadavky

- macOS 14.0+ (Sonoma nebo novější)
- Xcode 15.0+
- Swift 5.9+

## Poznámky

- Widget se aktualizuje každých 5 sekund
- CPU usage měří využití aktuálního procesu
- RAM usage ukazuje celkové využití systémové paměti
- Disk usage měří hlavní disk (obvykle systémový disk)

## Možná rozšíření

- 🌡️ Teplota CPU (vyžaduje další framework)
- 🌐 Síťové připojení (download/upload rychlost)
- 🔋 Stav baterie (pro MacBooky)
- 📈 Grafy historie využití
- ⚙️ Konfigurace intervalu aktualizace
- 🎨 Volba barevných témat

## Řešení problémů

### Widget se nezobrazuje
1. Zkontroluj, že je widget extension správně nakonfigurovaná
2. Ujisti se, že `SystemMonitor.swift` je ve správných targetech
3. Zkus rebuild projektu (Product → Clean Build Folder)

### Nefunguje monitoring
1. Zkontroluj, že app má potřebná oprávnění
2. Ujisti se, že jsou všechny soubory správně nalinkované

### Build errors
1. Zkontroluj verzi macOS SDK
2. Ujisti se, že deployment target je nastaven správně (macOS 14.0+)
