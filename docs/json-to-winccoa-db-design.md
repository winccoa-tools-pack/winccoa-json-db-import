# JSON to WinCCOA Database Importer - Design Dokument

## Überblick
Dieses Dokument beschreibt die Architektur und Implementierung eines CTL-basierten Importers, der JSON-Strukturen in WinCCOA Datenpunkte mit Konfigurationen konvertiert.

---

## Phasen der Implementierung

### Phase 1: Basis-Datenpunkte (MVP)
- [x] JSON Schema Definition
- [ ] Datenpunkt-Typ Erstellung (dpType)
- [ ] Datenpunkt-Element Erstellung (dpCreate)
- [ ] Basis-Konfigurationen:
  - [ ] `_general` - Wertspeicherung
  - [ ] `_original` - Originalwerte

### Phase 2: Erweiterte Konfigurationen
- [ ] `_address` - Peripherieadresse
- [ ] `_pv_range` - WinCC OA Wertebereich
- [ ] `_msg_conv` - Umrechnung Roh- in Ing.-wert
- [ ] `_cmd_conv` - Umrechnung Ing.- in Rohwert

### Phase 3: Meldungen & Archive
- [ ] `_alert_class` - Meldeklasse
- [ ] `_alert_hdl` - Meldebehandlung
- [ ] `_archive` - Archiveinstellungen

### Phase 4: Erweiterte Features
- [ ] `_auth` - Berechtigungen
- [ ] `_smooth` - Glättung
- [ ] `_default` - Ersatzwertparameter
- [ ] Error Handling & Logging
- [ ] Rollback-Funktionalität

---

## JSON Schema Design

### Grundstruktur
```json
{
  "version": "1.0",
  "description": "Beschreibung des Imports",
  "metadata": {
    "createMasterDp": true
  },
  "nodes": [
    {
      "name": "System1",
      "nodeType": "DPEL_STRUCT",
      "configs": {
        "_common": {},
        "_lock": {}
      },
      "children": [
        {
          "name": "Sensor001",
          "nodeType": "DPEL_STRUCT",
          "configs": {
            "_original": {}
          },
          "children": [
            {
              "name": "Value",
              "nodeType": "DPEL_FLOAT",
              "configs": {
                "_original": {
                  "_value": 22.5
                },
                "_archive": {
                  "_type": 16,
                  "_archive": 1,
                  "_class": 1
                },
                "_pv_range": {
                  "_type": 3,
                  "_min": 0.0,
                  "_max": 100.0,
                  "_incl_min": true,
                  "_incl_max": true
                }
              }
            },
            {
              "name": "Status",
              "nodeType": "DPEL_INT",
              "configs": {
                "_original": {
                  "_value": 1
                }
              }
            }
          ]
        },
        {
          "name": "Sensor002",
          "nodeType": "DPEL_STRUCT",
          "configs": {
            "_original": {}
          },
          "children": [
            {
              "name": "Value",
              "nodeType": "DPEL_FLOAT",
              "configs": {
                "_original": {
                  "_value": 23.1
                },
                "_archive": {
                  "_type": 16,
                  "_archive": 1,
                  "_class": 1
                },
                "_pv_range": {
                  "_type": 3,
                  "_min": 0.0,
                  "_max": 100.0,
                  "_incl_min": true,
                  "_incl_max": true
                }
              }
            },
            {
              "name": "Status",
              "nodeType": "DPEL_INT",
              "configs": {
                "_original": {
                  "_value": 1
                }
              }
            }
          ]
        }
      ]
    }
  ]
}
```

**Wichtig:**
- `metadata.createMasterDp`: `true` → erstellt Master-DP `_mp_<DpTypeName>` für PowerConfigs
- `metadata.createMasterDp`: `false` → keine Master-DP Erstellung
- `nodes`: Hierarchische Baumstruktur (analog zu WinCC OA Para)
- `nodeType`: WinCC OA Elementtypen (`DPEL_STRUCT`, `DPEL_FLOAT`, `DPEL_INT`, `DPEL_BOOL`, etc.)
- `configs`: Alle Konfigurationen redundant pro Element
- `children`: Rekursive Verschachtelung für Hierarchie
- Bei `createMasterDp: true` → erste DP-Struktur definiert dpType + PowerConfigs

### Node-Types (WinCC OA Elementtypen)

**Mögliche Werte für `nodeType`:**
- `DPEL_STRUCT` - Struktur (Ordner, Datenpunkte, Unter-Strukturen)
- `DPEL_FLOAT` - Gleitkommazahl
- `DPEL_INT` - Integer
- `DPEL_BOOL` - Boolean
- `DPEL_STRING` - String
- `DPEL_TIME` - Zeitstempel
- `DPEL_UINT` - Unsigned Integer
- `DPEL_BIT32` - 32-Bit Bitfeld

### Config-spezifische Schemas

#### _common (Ordner-Metadaten)
```json
{
  "_common": {}
}
```

#### _lock (Ordner-Sperre)
```json
{
  "_lock": {}
}
```

#### _original (Originalwerte)
```json
{
  "_original": {
    "_value": 100.0
  }
}
```
oder nur:
```json
{
  "_original": {}
}
```

#### _pv_range (Wertebereich)
```json
{
  "_pv_range": {
    "_type": 3,
    "_min": 0.0,
    "_max": 100.0,
    "_incl_min": true,
    "_incl_max": true
  }
}
```

#### _alert_class (Meldeklasse)
```json
{
  "_alert_class": {
    "_type": 5,
    "_class": 1,
    "_prior": 80
  }
}
```

#### _archive (Archiveinstellungen)
```json
{
  "_archive": {
    "_type": 16,
    "_archive": 1,
    "_class": 1
  }
}
```

---

## Architektur

### Schichtenmodell

```
┌─────────────────────────────────────┐
│   JSON Input Layer                  │
│   - File Reader                     │
│   - JSON Parser                     │
│   - Schema Validator                │
└──────────────┬──────────────────────┘
               │
┌──────────────▼──────────────────────┐
│   Business Logic Layer              │
│   - Type Manager                    │
│   - Datapoint Manager               │
│   - Config Manager                  │
│   - Transaction Manager             │
└──────────────┬──────────────────────┘
               │
┌──────────────▼──────────────────────┐
│   WinCCOA API Layer                 │
│   - dpTypeCreate()                  │
│   - dpCreate()                      │
│   - dpSet() / dpSetWait()           │
│   - dpGet()                         │
└─────────────────────────────────────┘
```

### Komponenten-Übersicht

#### 1. **JSONImporter.ctl** (Hauptdatei)
- Entry Point
- Orchestrierung des Import-Prozesses
- Error Handling auf höchster Ebene

#### 2. **JSONParser.ctl**
- Lesen und Parsen von JSON-Dateien
- JSON zu CTL-Datenstrukturen Konvertierung
- Schema-Validierung

#### 3. **TypeManager.ctl**
- Prüfung ob Typ bereits existiert
- Erstellung neuer Datenpunkt-Typen
- Type-Definitionen verwalten

#### 4. **DatapointManager.ctl**
- Datenpunkt-Erstellung
- Datenpunkt-Existenz-Prüfung
- Hierarchie-Management

#### 5. **ConfigManager.ctl**
- Config-Erstellung für DPEs
- Config-spezifische Validierung
- Mapping JSON → WinCCOA Config-Attribute

#### 6. **TransactionManager.ctl**
- Batch-Operationen
- Rollback bei Fehlern
- State-Tracking

#### 7. **Logger.ctl**
- Einheitliches Logging
- Error/Warning/Info Messages
- Log-File Output

---

## WinCCOA Konzepte & Typen-Hierarchie

### Übersicht der Komponenten

#### 1. **Datenpunkt-Typ (dpType)**
- Template/Blaupause für Datenpunkte
- Definiert Struktur und Element-Typen
- Wird mit `dpTypeCreate()` erstellt
- Beispiel: `ExampleDP_Trend`, `Motor`, `Valve`

#### 2. **Master-Datenpunkt (_mp_)**
- Spezieller Datenpunkt: `_mp_<nameOfDPT>`
- Container für **PowerConfigs** (vererbbare Konfigurationen)
- Wird automatisch beim ersten Datenpunkt des Typs angelegt
- Configs am Master-DP werden an alle Instanzen vererbt
- **Nur erstellen wenn PowerConfigs definiert sind!**

#### 3. **Ordner**
- Strukturierungselement ohne eigenen Typ
- Reine Hierarchie-Organisation
- Beispiel: `System1.Subsystem1.Motors.`

#### 4. **Datenpunkt (DP)**
- Instanz eines Datenpunkt-Typs
- Beispiel: `System1.Motor_001` vom Typ `Motor`
- Erstellt mit `dpCreate()`

#### 5. **PowerConfig**
- Konfigurationen am Master-Datenpunkt
- Werden an alle DP-Instanzen dieses Typs vererbt
- Spart Konfigurationsaufwand bei vielen gleichartigen DPs
- Beispiele: `_archive`, `_pv_range`, `_alert_class`

#### 6. **Element-Configs**
- Konfigurationen direkt am Datenpunkt-Element (DPE)
- Individuelle Configs pro DP-Instanz
- Überschreiben PowerConfigs falls gesetzt
- Beispiele: `_general`, `_original`, `_address`

### Entscheidungslogik

```
metadata.createMasterDp == true?
├─ JA → Erste DPEL_STRUCT Node definiert dpType + Master-DP
│   │
│   ├─ 1. dpType aus Struktur ableiten (rekursiv über children)
│   ├─ 2. Master-DP "_mp_<NodeName>" erstellen
│   ├─ 3. Configs der ersten Node → PowerConfigs am Master-DP setzen
│   ├─ 4. Erste Node als regulären DP erstellen (erbt PowerConfigs)
│   └─ 5. Weitere Nodes (gleiche Struktur) → DPs erstellen (erben PowerConfigs)
│
└─ NEIN → Jede DPEL_STRUCT Node ist individueller dpType ohne PowerConfigs
    │
    ├─ Für jede Top-Level Node:
    │   ├─ 1. dpType aus Struktur ableiten
    │   ├─ 2. DP mit diesem Typ erstellen
    │   └─ 3. Configs direkt am DP setzen (keine PowerConfigs)
    │
    └─ DPEL_STRUCT Nodes = Ordner (nur _common, _lock)
```

**Beispiel:**
- `createMasterDp: true` → `TempSensor001`, `TempSensor002`, `TempSensor003` teilen sich dpType `TempSensorDP` + Master-DP `_mp_TempSensorDP`
- `createMasterDp: false` → Jeder Motor ist eigener dpType: `Motor001DP`, `Motor002DP`, `Motor003DP`

### Hierarchie-Beispiel (mit PowerConfigs)

**JSON Input:**
```json
{
  "metadata": { "createMasterDp": true },
  "nodes": [
    {
      "name": "System1",
      "nodeType": "DPEL_STRUCT",
      "children": [
        {
          "name": "TempSensor001",
          "nodeType": "DPEL_STRUCT",
          "children": [
            {
              "name": "Value",
              "nodeType": "DPEL_FLOAT",
              "configs": {
                "_original": { "_value": 22.5 },
                "_archive": { "_type": 16, "_archive": 1, "_class": 1 },
                "_pv_range": { "_type": 3, "_min": -40.0, "_max": 150.0 }
              }
            }
          ]
        },
        {
          "name": "TempSensor002",
          "nodeType": "DPEL_STRUCT",
          "children": [
            {
              "name": "Value",
              "nodeType": "DPEL_FLOAT",
              "configs": {
                "_original": { "_value": 21.8 },
                "_archive": { "_type": 16, "_archive": 1, "_class": 1 },
                "_pv_range": { "_type": 3, "_min": -40.0, "_max": 150.0 }
              }
            }
          ]
        }
      ]
    }
  ]
}
```

**WinCC OA Ergebnis:**

```
TempSensorDP (Datenpunkt-Typ)
└─ Value: float

_mp_TempSensorDP (Master-Datenpunkt)
└─ Value
    ├─ _archive (PowerConfig von TempSensor001)
    └─ _pv_range (PowerConfig von TempSensor001)

System1.TempSensor001 (Datenpunkt-Instanz)
└─ Value
    ├─ [_archive] (geerbt von _mp_TempSensorDP)
    ├─ [_pv_range] (geerbt von _mp_TempSensorDP)
    └─ _original: 22.5 (individuell)

System1.TempSensor002 (Datenpunkt-Instanz)
└─ Value
    ├─ [_archive] (geerbt von _mp_TempSensorDP)
    ├─ [_pv_range] (geerbt von _mp_TempSensorDP)
    └─ _original: 21.8 (individuell)
```

**Hinweis:** `_archive` und `_pv_range` sind redundant in JSON bei allen Sensoren, aber werden in WinCC OA nur einmal am Master-DP gespeichert.

---

## Datentypen & Mapping

### WinCCOA → JSON Type Mapping

| WinCCOA Type | JSON Type | CTL Type | Beschreibung |
|--------------|-----------|----------|--------------|
| bool         | boolean   | bool     | Boolean      |
| int          | number    | int      | Integer      |
| uint         | number    | uint     | Unsigned Int |
| float        | number    | float    | Float        |
| string       | string    | string   | String       |
| time         | string    | time     | Timestamp    |
| blob         | string    | blob     | Binary Data  |
| bit32        | number    | bit32    | Bit Pattern  |

### Config Konstanten (für Phase 1)

```ctl
// Basis-Configs
const int DPCONFIG_NONE = 0;
const int DPCONFIG_GENERAL = 1;
const int DPCONFIG_ORIGINAL = 2;

// Erweiterte Configs (Phase 2+)
const int DPCONFIG_PV_RANGE = 3;
const int DPCONFIG_ADDRESS = 4;
const int DPCONFIG_ALERT_CLASS = 5;
// ... weitere
```

---

## Dateistruktur

```
scripts/
└── libs/
    └── json-importer/
        ├── JSONImporter.ctl       # Haupteinstiegspunkt
        ├── JSONParser.ctl         # JSON Parsing
        ├── TypeManager.ctl        # Typ-Management
        ├── DatapointManager.ctl   # DP-Management
        ├── ConfigManager.ctl      # Config-Management
        ├── TransactionManager.ctl # Transaction Handling
        ├── Logger.ctl             # Logging Utilities
        └── Constants.ctl          # Gemeinsame Konstanten

docs/
└── json-to-winccoa-db-design.md  # Dieses Dokument

data/
└── import/
    └── example-import.json       # Beispiel JSON
```

---

## Implementierungs-Reihenfolge

1. **Constants.ctl** - Alle Konstanten definieren
2. **Logger.ctl** - Logging-Framework
3. **JSONParser.ctl** - JSON-Parsing (Phase 1: einfache Struktur)
4. **TypeManager.ctl** - Typ-Erstellung
5. **DatapointManager.ctl** - DP-Erstellung
6. **ConfigManager.ctl** - Config `_general` und `_original`
7. **TransactionManager.ctl** - Basis Transaction Handling
8. **JSONImporter.ctl** - Orchestrierung & Main-Funktion
9. **Testing** - Unit Tests mit Beispiel-Daten
10. Iterativ erweitern (Phase 2, 3, 4)

---

## Error Handling Strategie

### Validierung
- JSON Schema Check vor Verarbeitung
- Typ-Existenz prüfen vor Create
- DP-Existenz prüfen vor Create
- Config-Kompatibilität prüfen

### Fehlerbehandlung
```ctl
// Beispiel Error Handling Pattern
int result;
dyn_errClass err;

result = dpSetWait(dpe + ":_general.._type", DPCONFIG_GENERAL);
err = getLastError();

if (dynlen(err) > 0) {
  logError("Failed to set config: " + err);
  rollbackTransaction();
  return FALSE;
}
```

### Transaktionen
- Alle Änderungen in Transaction tracken
- Bei Fehler: Rollback aller erstellten DPs/Configs
- Success/Failure Report am Ende

---

## Besonderheiten WinCCOA Configs

### Wichtige Regeln (aus Dokumentation)

1. **Config-Typ setzen**: `_type` Attribut muss IMMER gesetzt werden
2. **Keine Überschreibung**: Existierende Configs werden bei erneutem Set GELÖSCHT und NICHT neu gesetzt!
3. **Löschen**: `_type = DPCONFIG_NONE` (0) löscht die Config
4. **Neutralsprachig**: Nur `_original..._value` verwenden, NICHT `original...wert`
5. **Prüfung**: `dpGet(DPE + ":_config.._type", type)` um Existenz zu prüfen

### Update-Strategie
```ctl
// Bei Update: Erst prüfen, dann löschen, dann neu erstellen
if (configExists) {
  dpSetWait(dpe + ":_config.._type", DPCONFIG_NONE); // Delete
  wait(0, 100); // Kurze Pause
}
dpSetWait(dpe + ":_config.._type", DPCONFIG_XYZ, ...); // Create new
```

---

## Nächste Schritte

1. Review dieses Design-Dokuments
2. Erstellen der Beispiel-JSON Datei
3. Implementierung Phase 1 starten
4. Unit Tests definieren
5. Dokumentation der API

---

## Offene Fragen

- [ ] Soll es eine GUI geben oder nur CLI?
- [ ] Batch-Import mehrerer JSON-Dateien?
- [ ] Export-Funktionalität (WinCCOA → JSON)?
- [ ] Wie soll mit existierenden DPs umgegangen werden? (Skip, Update, Error)
- [ ] Logging in File oder nur DebugN()?

