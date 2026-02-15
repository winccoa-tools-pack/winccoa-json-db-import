# JSON DB Importer - Architektur

## 📐 Systemarchitektur (Layer-Modell)

```
┌─────────────────────────────────────────────────────────────────────┐
│                         USER INTERFACE                              │
│                    (Scripts / PARA Panel)                           │
└────────────────────────────────┬────────────────────────────────────┘
                                 │
                                 ▼
┌─────────────────────────────────────────────────────────────────────┐
│                    ORCHESTRATION LAYER                              │
│  ┌──────────────────────────────────────────────────────────────┐  │
│  │             JSONImporter.ctl (Main Entry Point)              │  │
│  │  • Koordiniert alle Phasen des Imports                       │  │
│  │  • Transaction Management (begin/commit/rollback)            │  │
│  │  • Error Handling & Logging                                  │  │
│  └──────────────────────────────────────────────────────────────┘  │
└────────────────────────────────┬────────────────────────────────────┘
                                 │
                ┌────────────────┼────────────────┐
                ▼                ▼                ▼
┌───────────────────────────────────────────────────────────────────────┐
│                      BUSINESS LOGIC LAYER                             │
│  ┌─────────────────┐  ┌─────────────────┐  ┌──────────────────────┐ │
│  │  TypeManager    │  │ DatapointMgr    │  │  ConfigManager       │ │
│  │  (Template)     │  │  (Instances)    │  │  (Configs)           │ │
│  │  • dpType       │  │  • dpCreate()   │  │  • Dispatcher für    │ │
│  │    erstellen    │  │    Ordner       │  │    alle Configs      │ │
│  │  • Master DP    │  │  • dpCreate()   │  │  • setConfig()       │ │
│  │  • PowerConfigs │  │    Datenpunkte  │  │  • checkExists()     │ │
│  │  (einmalig)     │  │  • Hierarchie   │  │  • Routing          │ │
│  └─────────────────┘  └─────────────────┘  └──────────────────────┘ │
│                                                       │               │
│  ┌─────────────────────────────────────────────────────────────────┐ │
│  │          TransactionManager (Tracking & Rollback)               │ │
│  │  • Track created dpTypes                                        │ │
│  │  • Track created DPs                                            │ │
│  │  • Rollback on error (dpDelete, dpTypeDelete)                   │ │
│  └─────────────────────────────────────────────────────────────────┘ │
└──────────────────────────────────┬────────────────────────────────────┘
                                   │
                ┌──────────────────┴─────────────────────┐
                ▼                                        ▼
┌─────────────────────────────────────┐  ┌────────────────────────────────┐
│    CONFIG MODULES (Specialized)     │  │    JSON INPUT LAYER            │
│  ┌──────────────────────────────┐   │  │  ┌──────────────────────────┐ │
│  │  OriginalConfig.ctl          │   │  │  │  JSONParser.ctl          │ │
│  │  • _original.._value         │   │  │  │  • readJSONFile()        │ │
│  │  • userbits, exp_inv         │   │  │  │  • parseJSON()           │ │
│  └──────────────────────────────┘   │  │  │  • validateSchema()      │ │
│  ┌──────────────────────────────┐   │  │  │  • extractNodes()        │ │
│  │  CommonConfig.ctl            │   │  │  └──────────────────────────┘ │
│  │  • description, alias        │   │  └────────────────────────────────┘
│  │  • unit, format              │   │
│  └──────────────────────────────┘   │  ┌────────────────────────────────┐
│  ┌──────────────────────────────┐   │  │    CONSTANTS & LOGGER          │
│  │  PvRangeConfig.ctl           │   │  │  ┌──────────────────────────┐ │
│  │  • _min, _max                │   │  │  │  Constants.ctl           │ │
│  │  • _incl_min, _incl_max      │   │  │  │  • Error Codes           │ │
│  └──────────────────────────────┘   │  │  │  • Element Types         │ │
│  ┌──────────────────────────────┐   │  │  │  • Config Types          │ │
│  │  ArchiveConfig.ctl           │   │  │  └──────────────────────────┘ │
│  │  • _archive, _class          │   │  │  ┌──────────────────────────┐ │
│  └──────────────────────────────┘   │  │  │  logger.ctl              │ │
│  ┌──────────────────────────────┐   │  │  │  • logDebug/Info/Warn    │ │
│  │  GeneralConfig.ctl (TODO)    │   │  │  │  • logSevere/Error       │ │
│  └──────────────────────────────┘   │  │  └──────────────────────────┘ │
│  ┌──────────────────────────────┐   │  └────────────────────────────────┘
│  │  AlertClassConfig.ctl (TODO) │   │
│  └──────────────────────────────┘   │
└─────────────────────────────────────┘
                  │
                  ▼
┌─────────────────────────────────────────────────────────────────────┐
│                     WinCC OA API LAYER                              │
│  • dpTypeCreate(), dpCreate(), dpSetWait()                          │
│  • dpSetDescription(), dpSetAlias(), dpSetUnit()                    │
│  • dpExists(), dpGet(), dpDelete()                                  │
└─────────────────────────────────────────────────────────────────────┘
                  │
                  ▼
┌─────────────────────────────────────────────────────────────────────┐
│                   WinCC OA DATABASE                                 │
│  • RAIMA / SQLite / PostgreSQL                                      │
│  • dpTypes, Datapoints, Configs                                     │
└─────────────────────────────────────────────────────────────────────┘
```

---

## 🔄 Import Ablauf (Workflow)

### Phase 1: Initialisierung
```
User → importJSON(filePath)
  ↓
Transaction starten (beginTransaction)
  ↓
Logging initialisieren
```

### Phase 2: JSON Input Layer
```
readJSONFile(filePath)
  ↓
parseJSON(jsonContent) → mapping
  ↓
validateSchema(parsedData)
  ↓
extractNodes(parsedData) → dyn_mapping nodes
```

### Phase 3: Type Processing
```
extractDpTypeDefinitions(nodes)
  ↓
Für jeden dpType:
  ├─ TypeManager.buildTypeStructureFromNode()
  ├─ TypeManager.createDpType()
  ├─ (Optional) TypeManager.createMasterDP()
  └─ trackCreatedDpType()
```

### Phase 4: Datapoint Creation
```
DatapointManager.processNodeHierarchy(nodes)
  ↓
Rekursiv für jeden Node:
  ├─ Folder? → createFolder()
  ├─ Datapoint? → createDatapoint(typeName)
  └─ trackCreatedDp()
```

### Phase 5: Configuration
```
ConfigManager.applyConfigs(dpe, configs)
  ↓
Für jede Config in configs:
  ├─ _original → OriginalConfig.setOriginalConfig()
  ├─ _common → CommonConfig.setCommonConfig()
  ├─ _pv_range → PvRangeConfig.setPvRangeConfig()
  ├─ _archive → ArchiveConfig.setArchiveConfig()
  ├─ _general → GeneralConfig.setGeneralConfig()
  └─ _alert_class → AlertClassConfig.setAlertClassConfig()
```

### Phase 6: Abschluss
```
commitTransaction()
  ↓
getTransactionStats() → Log Erfolg
  ↓
return ERR_SUCCESS
```

### Bei Fehler in Phase 2-5:
```
rollbackTransaction()
  ↓
Rückwärts löschen:
  ├─ Alle erstellten DPs (dpDelete)
  └─ Alle erstellten Types (dpTypeDelete)
  ↓
return ERROR_CODE
```

---

## 📊 Datenfluss

```
JSON File
   ↓
[readJSONFile] → string jsonContent
   ↓
[parseJSON] → mapping parsedData
   ↓
[validateSchema] → validated mapping
   ↓
[extractNodes] → dyn_mapping nodes
   ↓
           ┌─────────────┴────────────┐
           ▼                          ▼
   [extractDpTypes]          [processNodeHierarchy]
           │                          │
           ▼                          ▼
   [createDpType]            [createFolder/DP]
           │                          │
           └─────────┬────────────────┘
                     ▼
            [applyConfigs]
                     │
                     ▼
            WinCC OA Database
```

---

## 🔑 TypeManager vs. DatapointManager - Der Unterschied

### Analogie: Klasse vs. Objekt (OOP)

```
TypeManager = Klassen-Definition (einmalig)
  ↓
  Erstellt dpType als Vorlage/Template
  Beispiel: "Motor" mit { Speed, Status, Running }

DatapointManager = Objekt-Instanzen (mehrfach)
  ↓
  Erstellt konkrete Datenpunkte vom Typ
  Beispiel: Motor001, Motor002, Motor003 (alle vom Typ "Motor")
```

### Wann wird was verwendet?

#### **Szenario 1: createMasterDp = true** (mit PowerConfigs)
```json
{
  "metadata": { "createMasterDp": true },
  "nodes": [
    { "name": "Sensor", "nodeType": "DPEL_STRUCT",
      "children": [
        { "name": "Value", "nodeType": "DPEL_FLOAT" }
      ]
    }
  ]
}
```

**TypeManager:**
- Erstellt dpType "Sensor" (einmalig)
- Erstellt Master-DP "_mp_Sensor" für Configs

**DatapointManager:**
- Erstellt Ordner-Struktur
- Erstellt DPs: Sensor001, Sensor002, ... vom Typ "Sensor"

---

#### **Szenario 2: createMasterDp = false** (nur Ordner/Inline)
```json
{
  "metadata": { "createMasterDp": false },
  "nodes": [
    { "name": "System1", "nodeType": "DPEL_STRUCT",
      "children": [
        { "name": "Motor001", "nodeType": "DPEL_STRUCT",
          "children": [
            { "name": "Speed", "nodeType": "DPEL_FLOAT" }
          ]
        }
      ]
    }
  ]
}
```

**TypeManager:**
- Wird NICHT verwendet!

**DatapointManager:**
- Erstellt alles als Ordner-Hierarchie
- System1 → Ordner
- System1.Motor001 → Ordner mit Sub-Elementen
- System1.Motor001.Speed → Element

---

### WinCC OA API Calls im Vergleich

| Manager | API Call | Was wird erstellt? | Wie oft? |
|---------|----------|-------------------|----------|
| **TypeManager** | `dpTypeCreate("Motor", ...)` | Template/Schema | 1x pro Typ |
| **TypeManager** | `dpCreate("_mp_Motor", "Motor")` | Master-DP | 1x pro Typ |
| **DatapointManager** | `dpCreate("System1", "_FwFsaTree")` | Ordner | Mehrfach |
| **DatapointManager** | `dpCreate("Motor001", "Motor")` | DP-Instanz | Mehrfach |

---

## 🧩 Modul-Verantwortlichkeiten

| Modul | Verantwortung | Abhängigkeiten |
|-------|--------------|----------------|
| **JSONImporter** | Orchestrierung, Transaction | Alle Module |
| **JSONParser** | JSON lesen/parsen/validieren | Constants, Logger |
| **TypeManager** | dpType erstellen (Template, einmalig) | Constants, Logger, ConfigManager |
| **DatapointManager** | DPs/Ordner erstellen (Instanzen, mehrfach) | Constants, Logger, TypeManager |
| **ConfigManager** | Config-Routing | Alle Config-Module |
| **TransactionManager** | Tracking, Rollback | Logger |
| **OriginalConfig** | _original Config setzen | CtrlPv2Admin |
| **CommonConfig** | description/alias/unit setzen | CtrlPv2Admin |
| **PvRangeConfig** | _pv_range Config setzen | CtrlPv2Admin |
| **ArchiveConfig** | _archive Config setzen | CtrlPv2Admin |
| **GeneralConfig** | _general Config (TODO) | CtrlPv2Admin |
| **AlertClassConfig** | _alert_class (TODO) | CtrlPv2Admin |
| **Logger** | Zentrale Logging | - |
| **Constants** | Error Codes, Enums | - |

---

## 🎯 Wichtige Design-Prinzipien

### 1. **Separation of Concerns**
- Jede Schicht hat genau definierte Verantwortlichkeiten
- Keine Vermischung von JSON-Parsing und DB-Operationen

### 2. **Transaction Safety**
- Alle Änderungen werden getrackt
- Bei Fehler: Automatischer Rollback
- Atomare Operation (alles oder nichts)

### 3. **Single Responsibility**
- Jedes Config-Modul behandelt nur 1 Config-Typ
- ConfigManager = reiner Dispatcher

### 4. **Dependency Injection**
- Module kennen nur ihre direkten Abhängigkeiten
- Keine zirkulären Abhängigkeiten

### 5. **Error Handling Strategy**
- Jede Funktion gibt Error Code zurück
- Fehler werden geloggt UND propagiert
- Caller entscheidet über Abbruch/Fortsetzung

---

## 🚀 Erweiterungsstrategien

### Neue Config hinzufügen:
1. Erstelle `configs/NewConfig.ctl`
2. Implementiere `setNewConfig(dpe, configData)`
3. Füge zu `ConfigManager.setConfig()` Case hinzu
4. Schreibe Tests in `tests/json-importer/test_NewConfig.ctl`

### Neue Business Logic:
1. Erstelle neues Modul in `libs/json-importer/`
2. Import in `JSONImporter.ctl` hinzufügen
3. In passende Phase integrieren

### Export-Funktionalität (Zukunft):
1. Neues Modul `JSONExporter.ctl`
2. Spiegelt Import-Architektur (umgekehrt)
3. Liest WinCC OA DB → generiert JSON

---

## 📁 Dateistruktur

```
JsonDbImport/
├── scripts/
│   ├── libs/
│   │   └── json-importer/
│   │       ├── JSONImporter.ctl        (Orchestrator)
│   │       ├── JSONParser.ctl          (Input Layer)
│   │       ├── TypeManager.ctl         (Business Logic)
│   │       ├── DatapointManager.ctl    (Business Logic)
│   │       ├── ConfigManager.ctl       (Dispatcher)
│   │       ├── TransactionManager.ctl  (Support)
│   │       ├── logger.ctl              (Support)
│   │       ├── Constants.ctl           (Support)
│   │       └── configs/
│   │           ├── OriginalConfig.ctl
│   │           ├── CommonConfig.ctl
│   │           ├── PvRangeConfig.ctl
│   │           ├── ArchiveConfig.ctl
│   │           ├── GeneralConfig.ctl   (TODO)
│   │           └── AlertClassConfig.ctl (TODO)
│   ├── tests/
│   │   ├── json-importer/
│   │   │   ├── test_Integration.ctl
│   │   │   ├── test_TypeManager.ctl
│   │   │   ├── test_DatapointManager.ctl
│   │   │   ├── test_ConfigManager.ctl
│   │   │   ├── test_OriginalConfig.ctl
│   │   │   ├── test_CommonConfig.ctl
│   │   │   └── test_TransactionManager.ctl
│   │   ├── test_JSONParser.ctl
│   │   └── template.ctl
│   ├── demo_create_type_from_json.ctl  (Demo Script)
│   └── check_type_exists.ctl           (Utility)
├── data/
│   └── import/
│       ├── example1-simple-hierarchy.json
│       ├── example2-with-powerconfigs.json
│       └── test/
│           ├── valid-simple.json
│           ├── valid-nested-depth3.json
│           ├── invalid-syntax.json
│           ├── invalid-schema-missing-version.json
│           └── invalid-schema-missing-nodes.json
└── docs/
    ├── json-to-winccoa-db-design.md
    ├── original-config-status.md
    └── architecture.md (dieses Dokument)
```

---

**Stand:** 2026-02-15  
**Version:** 1.1
