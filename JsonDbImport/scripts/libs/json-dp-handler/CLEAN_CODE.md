# Clean Code Rules - JSON DP Handler

## Naming Conventions

- **Funktionen**: camelCase, Verben (`createDpType`, `parseJSON`)
- **Private Funktionen**: `_camelCase` mit führendem Underscore (`_extractNodesRecursive`)
- **Variablen**: camelCase, Substantive (`jsonContent`, `nodeCount`)
- **Konstanten**: UPPER_SNAKE_CASE (`ERR_SUCCESS`, `LOG_LEVEL`)
- **Parameter**: camelCase, aussagekräftig (`filePath` statt `path`)

## Funktion Design

- **Single Responsibility**: Eine Funktion = eine Aufgabe
- **Return Codes**: Immer `int` Error-Codes zurückgeben
- **Output Parameter**: Mit `&` kennzeichnen in Kommentaren
- **Max 3-4 Parameter**: Bei mehr → Struct verwenden

## Error Handling

- **Früh returnen**: Bei Fehler sofort `return ERR_CODE`
- **Immer loggen**: Fehler mit `logWarning()` oder `logSevere()`
- **Keine Silent Failures**: Jeder Fehler muss geloggt werden
- **Error Codes propagieren**: Caller-Funktion entscheidet

## Kommentare

- **Header**: Jede Datei mit Zweck und Layer
- **Funktions-Header**: Parameter, Return-Werte dokumentieren
- **Keine Code-Kommentare**: Code muss selbsterklärend sein
- **TODOs**: Mit Beschreibung was fehlt

## Code Structure

- **Max 50 Zeilen pro Funktion**: Bei mehr → aufteilen
- **Keine Verschachtelung > 3 Ebenen**: Early return verwenden
- **Konstanten statt Magic Numbers**: `DPCONFIG_ARCHIVE` statt `16`
- **Keine Code-Duplikation**: Helper-Funktionen extrahieren

## Structs und Types

- **Structs statt Mappings**: Definierte Strukturen in `types/` verwenden
- **Type-Datei pro Modul**: Z.B. `types/DpTypeDefinition.ctl`
- **anytype mit Enum**: Für variable Strukturen Tag-Pattern verwenden
  ```ctrl
  struct ComplexData {
    int structType;  // Enum: TYPE_ARCHIVE = 1, TYPE_PVRANGE = 2, ...
    anytype data;    // ArchiveConfigStruct oder PvRangeConfigStruct
  };
  ```
- **Keine anonymen Mappings**: Immer benanntes Struct
- **Mapping nur für einfache Configs**: Key-Value nur wenn wirklich dynamisch

## WinCC OA Specific

- **dpCreate vor dpSet**: Erst Struktur, dann Configs
- **dpExists vor dpCreate**: Prüfen ob vorhanden
- **dpSetWait verwenden**: Synchrone Operationen für Configs
- **Fehler von dpXXX prüfen**: Immer Return-Code checken

## Module Organization

- **Eine Verantwortung pro File**: TypeCreator nur für Types
- **Klare Dependencies**: Nur importieren was gebraucht wird
- **Keine zirkulären Imports**: Layer-Architektur einhalten

## Ordnerstruktur

- **types/**: Struct-Definitionen (NodeData, DpTypeDefinition, ImportData)
- **dptype/**: dpType-Erstellung (TypeCreator)
- **master/**: Master DP-Erstellung mit PowerConfigs
- **instance/**: DP-Instanz-Erstellung (DpInstanceCreator)
- **config/**: Konfigurations-Manager (*Config.ctl)
- **parser/**: JSON-Parsing und Validierung (JSONParser)
- **utils/**: Hilfsfunktionen (Logger, Constants)

## Testing

- **Jede Funktion testbar**: Keine Seiteneffekte
- **Test-Namen beschreibend**: `test_CreateDpType_Success`
- **Setup/Teardown**: DPs nach Test löschen
- **Keine externen Dependencies**: Mocks für dpCreate etc.

## Performance

- **Batch-Operations**: `dpSetWait()` mit Arrays
- **Früh abbrechen**: Bei Fehlern nicht weitermachen
- **Keine unnötigen Schleifen**: Direkt zugreifen wenn möglich

## Development Workflow

- **Syntax Check nach jedem Edit**: Nach jeder Änderung einer `.ctl` Datei MUSS `ctl_syntax_check` Tool ausgeführt werden
- **Keine Commits ohne Syntax Check**: Alle Dateien müssen syntaktisch korrekt sein
- **Syntax-Fehler sofort beheben**: Keine weiteren Edits bis Fehler behoben sind
- **Tool verwenden**: VS Code Tool `ctl_syntax_check` für sofortiges Feedback

## Verboten

- ❌ Globale Variablen (außer Konstanten)
- ❌ Magic Numbers ohne Konstante
- ❌ Leere catch-Blöcke
- ❌ Code auskommentieren (löschen!)
- ❌ Mehr als 3 Parameter ohne Struct
- ❌ Mappings für strukturierte Daten (Struct verwenden!)

---

## Beispiel: Struct Pattern

**Falsch (Mapping):**
```ctrl
mapping config;
config["type"] = "archive";
config["smoothType"] = 1;
config["deadband"] = 0.5;
// Maintainer weiß nicht welche Keys existieren!
```

**Richtig (Struct):**
```ctrl
// types/ArchiveConfig.ctl
struct ArchiveConfigStruct {
  int smoothType;
  float deadband;
  float deadbandPercent;
  int timeInterval;
};

// Verwendung
ArchiveConfigStruct config;
config.smoothType = SMOOTH_TYPE_LINEAR;
config.deadband = 0.5;
// IDE zeigt alle Felder, typsicher!
```

**Tagged Union Pattern:**
```ctrl
// types/ConfigTypes.ctl
const int CONFIG_TYPE_ARCHIVE = 1;
const int CONFIG_TYPE_PVRANGE = 2;

struct ConfigData {
  int configType;
  anytype data;  // ArchiveConfigStruct oder PvRangeConfigStruct
};
```
