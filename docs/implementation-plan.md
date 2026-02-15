# 🚀 Implementierungsplan - JSON DB Import/Export

**Stand:** 2026-02-15  
**Ziel:** Vollständiger JSON ↔ WinCC OA Database Import/Export

---

## 📋 Aktuelle Status-Übersicht

### ✅ Komplett (3 Module)
- **CommonConfig** - Metadaten (description, alias, unit, format)
- **ArchiveConfig** - Historische Archivierung (_archive, _class)
- **PvRangeConfig** - Wertebereiche (_min, _max, _incl_min, _incl_max)

### ⚠️ Teilweise (1 Modul)
- **OriginalConfig** - 5/35+ Attribute (14%)
  - ✅ value, userbit1-32, exp_inv, active
  - ❌ out_prange, userbyte1-4, alert_range, transition, etc.

### ❌ Nur Stubs (2 Module)
- **GeneralConfig** - Wertspeicherung (TODO)
- **AlertClassConfig** - Meldeklasse (TODO)

### 🚫 Fehlt komplett
- **_address** - Peripherieadresse (KRITISCH!)
- **_alert_hdl** - Meldebehandlung
- **_msg_conv** / **_cmd_conv** - Wert-Umrechnung
- **JSONImporter** - Orchestrierung (nur Skeleton)
- **TransactionManager** - Rollback (nur Skeleton)
- **Export-Funktionalität** - WinCC OA → JSON

---

## 🎯 Implementierungsplan

### Phase 1: Grundlagen stabilisieren (PRIO 1) ⏱️ 2-3 Tage

#### 1.1 TransactionManager fertigstellen
**Ziel:** Vollständiges Tracking & Rollback

**Aufgaben:**
- [ ] `beginTransaction()` - Listen initialisieren
- [ ] `trackCreatedDp()` - DPs tracken
- [ ] `trackCreatedDpType()` - Types tracken
- [ ] `rollbackTransaction()` - dpDelete() rückwärts
- [ ] `commitTransaction()` - Statistik loggen
- [ ] `getTransactionStats()` - Zahlen zurückgeben

**Tests:**
- [ ] Test: DP erstellen → tracken → rollback → DP weg
- [ ] Test: Type erstellen → tracken → rollback → Type weg
- [ ] Test: Mehrere DPs → Fehler in Mitte → alles weg

**Akzeptanzkriterien:**
- ✅ Bei Fehler werden alle erstellten DPs/Types gelöscht
- ✅ Statistik zeigt korrekte Anzahl

---

#### 1.2 JSONImporter Phase 1-3 fertigstellen
**Ziel:** JSON → dpType Erstellung funktioniert

**Aufgaben:**
- [ ] `extractNodes()` implementieren
- [ ] `extractDpTypeDefinitions()` implementieren
- [ ] Schleife über dpTypes mit:
  - [ ] `TypeManager.buildTypeStructureFromNode()`
  - [ ] `dpTypeCreate()` aufrufen
  - [ ] `trackCreatedDpType()` aufrufen
- [ ] Fehlerbehandlung mit Rollback

**Tests:**
- [ ] Test: example1-simple-hierarchy.json → dpType erstellt
- [ ] Test: Fehlerhafte JSON → Rollback funktioniert
- [ ] Test: dpType bereits vorhanden → Fehler

**Akzeptanzkriterien:**
- ✅ dpType wird korrekt aus JSON erstellt
- ✅ Bei Fehler werden Changes zurückgerollt

---

#### 1.3 JSONImporter Phase 4-5 fertigstellen
**Ziel:** Hierarchie-Erstellung & Config-Anwendung

**Aufgaben:**
- [ ] `DatapointManager.processNodeHierarchy()` implementieren
- [ ] Rekursive Node-Verarbeitung
- [ ] Config-Anwendung pro Node
- [ ] `trackCreatedDp()` Integration

**Tests:**
- [ ] Test: Einfache Hierarchie (Tiefe 2)
- [ ] Test: Komplexe Hierarchie (Tiefe 5)
- [ ] Test: Configs werden korrekt angewendet

**Akzeptanzkriterien:**
- ✅ Komplette Hierarchie wird erstellt
- ✅ Alle Configs sind gesetzt

---

### Phase 2: Production-Ready (PRIO 1) ⏱️ 3-4 Tage

#### 2.1 GeneralConfig implementieren
**Ziel:** Wertspeicherung aktivieren

**Aufgaben:**
- [ ] Research: WinCC OA _general Config Dokumentation
- [ ] `setGeneralConfig()` implementieren
  - [ ] `dpSetWait(dpe + ":_general.._type", DPCONFIG_GENERAL)`
  - [ ] Fehlerbehandlung
- [ ] Tests schreiben

**Referenz:** [WinCC OA Doku _general](https://www.winccoa.com/documentation/WinCCOA/latest/en_US/Notes/dpconfig_general.html)

**Tests:**
- [ ] Test: _general Config setzen
- [ ] Test: Wert bleibt nach Manager-Restart erhalten

**Akzeptanzkriterium:**
- ✅ Werte werden persistent gespeichert

---

#### 2.2 AddressConfig implementieren (NEU)
**Ziel:** Peripherie-Anbindung ermöglichen

**Aufgaben:**
- [ ] Datei erstellen: `configs/AddressConfig.ctl`
- [ ] Research: _address Config Aufbau
- [ ] `setAddressConfig()` implementieren
  - [ ] Driver-spezifische Adress-Formate
  - [ ] _reference, _direction, _datatype, _drv_ident
  - [ ] _mode, _poll_group
- [ ] In `ConfigManager.setConfig()` integrieren
- [ ] Tests schreiben

**Beispiel JSON:**
```json
"_address": {
  "_reference": "DB1.DBW0",
  "_direction": 2,
  "_datatype": 23,
  "_drv_ident": "S7"
}
```

**Tests:**
- [ ] Test: S7 Adresse setzen
- [ ] Test: OPC UA Adresse setzen
- [ ] Test: Modbus Adresse setzen

**Akzeptanzkriterium:**
- ✅ Peripherie-Kommunikation funktioniert

---

#### 2.3 AlertClassConfig implementieren
**Ziel:** Meldeklassen setzen

**Aufgaben:**
- [ ] `setAlertClassConfig()` implementieren
  - [ ] _class setzen
  - [ ] _type, _text, _ack_type
  - [ ] _filter, _panel
- [ ] Tests schreiben

**Tests:**
- [ ] Test: Meldeklasse setzen
- [ ] Test: Alert wird ausgelöst

**Akzeptanzkriterium:**
- ✅ Alarme erscheinen im AES

---

### Phase 3: Erweiterte Configs (PRIO 2) ⏱️ 2-3 Tage

#### 3.1 OriginalConfig erweitern
**Ziel:** Wichtigste fehlende Attribute

**Aufgaben:**
- [ ] `out_prange` implementieren
- [ ] `exp_default` implementieren
- [ ] `aut_inv` implementieren
- [ ] `userbyte1-4` implementieren (effizienter als Bits)
- [ ] `alert_range` implementieren
- [ ] Tests erweitern

**Priorisierung:**
1. ⭐ `out_prange` - Value Range Violations
2. ⭐ `exp_default` - Default-Werte
3. ⭐ `userbyte1-4` - Effizienz
4. `alert_range` - Spezialfälle
5. `aut_inv` - Driver-Integration

**Tests:**
- [ ] Test: out_prange bei Bereichsverletzung
- [ ] Test: userbyte setzt 8 Bits auf einmal

**Akzeptanzkriterium:**
- ✅ 15/35+ Attribute (43%)

---

#### 3.2 MsgConvConfig & CmdConvConfig (NEU)
**Ziel:** Wert-Umrechnung Roh ↔ Engineering

**Aufgaben:**
- [ ] `configs/MsgConvConfig.ctl` erstellen
- [ ] `configs/CmdConvConfig.ctl` erstellen
- [ ] Research: Transformation Types
- [ ] Linear, Polynomial, Lookup-Table
- [ ] Integration in ConfigManager
- [ ] Tests

**Beispiel JSON:**
```json
"_msg_conv": {
  "_type": 1,
  "_a": 0.1,
  "_b": -273.15
}
```

**Tests:**
- [ ] Test: Lineare Umrechnung
- [ ] Test: Polynom
- [ ] Test: Lookup-Tabelle

---

#### 3.3 AlertHdlConfig (NEU)
**Ziel:** Meldebehandlung

**Aufgaben:**
- [ ] `configs/AlertHdlConfig.ctl` erstellen
- [ ] _type, _text1-64
- [ ] _class, _orig_hdl

**Tests:**
- [ ] Test: Grenzwert-Alarm
- [ ] Test: Digitaler Alarm

---

### Phase 4: Testing & Stabilität (PRIO 2) ⏱️ 2-3 Tage

#### 4.1 Integration Tests
**Aufgaben:**
- [ ] End-to-End Test: JSON → PARA sichtbar
- [ ] Test: Große JSON-Dateien (1000+ DPs)
- [ ] Test: Verschachtelte Hierarchien (Tiefe 10)
- [ ] Performance-Tests
- [ ] Rollback-Szenarien

**Metriken:**
- Import-Zeit: < 1s für 100 DPs
- Speicher-Verbrauch: < 100 MB
- Rollback-Zeit: < 2s

---

#### 4.2 Error Handling
**Aufgaben:**
- [ ] Alle Error Codes dokumentieren
- [ ] Aussagekräftige Fehlermeldungen
- [ ] Error Recovery Strategien
- [ ] Logging verbessern

---

#### 4.3 Dokumentation
**Aufgaben:**
- [ ] Benutzer-Handbuch schreiben
- [ ] JSON-Schema Referenz
- [ ] API-Dokumentation
- [ ] Beispiele erweitern

---

### Phase 5: Export-Funktionalität (PRIO 3) ⏱️ 4-5 Tage

#### 5.1 JSONExporter Grundgerüst
**Ziel:** WinCC OA DB → JSON

**Aufgaben:**
- [ ] `libs/json-importer/JSONExporter.ctl` erstellen
- [ ] `exportJSON(dpNames, outputFile)` Hauptfunktion
- [ ] dpType → JSON-Schema
- [ ] Configs → JSON-Struktur
- [ ] Hierarchie → JSON-Tree

**Architektur:**
```
WinCC OA DB
    ↓
[dpGet] → Configs lesen
    ↓
[ConfigReader] → Mapping erstellen
    ↓
[JSONBuilder] → JSON-Struktur bauen
    ↓
[jsonEncode] → String
    ↓
[writeFile] → JSON-Datei
```

---

#### 5.2 Config Reader Modules
**Aufgaben:**
- [ ] `readOriginalConfig()` - _original lesen
- [ ] `readArchiveConfig()` - _archive lesen
- [ ] `readPvRangeConfig()` - _pv_range lesen
- [ ] `readCommonMetadata()` - description/alias lesen
- [ ] Alle anderen Configs

**Tests:**
- [ ] Test: Export → Re-Import → identisch

---

#### 5.3 Roundtrip Tests
**Aufgaben:**
- [ ] Test: Import → Export → Import → identisch
- [ ] Test: Komplexe Hierarchie Roundtrip
- [ ] Test: Alle Configs Roundtrip

**Akzeptanzkriterium:**
- ✅ Import(Export(DB)) == DB

---

### Phase 6: Advanced Features (PRIO 4) ⏱️ 2-3 Tage

#### 6.1 Update-Strategie
**Ziel:** Partielle Updates statt komplett neu

**Aufgaben:**
- [ ] Diff-Algorithmus: Alt vs. Neu
- [ ] Nur geänderte Configs updaten
- [ ] Merge-Strategie
- [ ] Conflict Resolution

---

#### 6.2 Weitere Configs
**Aufgaben:**
- [ ] `_auth` - Berechtigungen
- [ ] `_smooth` - Glättung
- [ ] `_default` - Ersatzwertparameter
- [ ] `_lock` - Ordner-Sperre

---

#### 6.3 Performance-Optimierung
**Aufgaben:**
- [ ] Batch-dpSetWait() statt einzeln
- [ ] Parallel Processing
- [ ] Caching
- [ ] Memory Management

---

## 📊 Meilensteine & Zeitplan

| Phase | Beschreibung | Dauer | Fortschritt |
|-------|------------|-------|-------------|
| **Phase 1** | Grundlagen stabilisieren | 2-3 Tage | 🟡 30% |
| **Phase 2** | Production-Ready | 3-4 Tage | 🔴 10% |
| **Phase 3** | Erweiterte Configs | 2-3 Tage | 🔴 5% |
| **Phase 4** | Testing & Stabilität | 2-3 Tage | 🔴 0% |
| **Phase 5** | Export-Funktionalität | 4-5 Tage | 🔴 0% |
| **Phase 6** | Advanced Features | 2-3 Tage | 🔴 0% |

**Gesamt:** 15-20 Arbeitstage (3-4 Wochen)

---

## 🎯 Nächste konkrete Schritte (Top 5)

1. **TransactionManager fertigstellen** (1-2 Stunden)
   - Kritisch für Rollback-Funktionalität
   
2. **JSONImporter Phase 1-3** (4-6 Stunden)
   - dpType Erstellung muss funktionieren
   
3. **test_full_import.ctl testen** (30 Min)
   - Baseline für weitere Tests
   
4. **GeneralConfig implementieren** (2-3 Stunden)
   - Wichtig für Wertspeicherung
   
5. **AddressConfig implementieren** (4-6 Stunden)
   - Kritisch für Peripherie-Anbindung

---

## 🔧 Quick Start für Entwicklung

### Test ausführen:
```ctrl
// In WinCC OA Console oder CTRL Script ausführen
main()
{
  #uses "scripts/test_full_import.ctl"
}
```

### Neues Config-Modul hinzufügen:
1. `configs/NewConfig.ctl` erstellen
2. `setNewConfig(dpe, configData)` implementieren
3. In `ConfigManager.setConfig()` Case hinzufügen
4. Tests schreiben in `tests/json-importer/test_NewConfig.ctl`

### Debug-Modus aktivieren:
```ctrl
// in logger.ctl
const int LOG_LEVEL = LOG_DEBUG;  // statt LOG_INFO
```

---

## 📚 Wichtige Ressourcen

### WinCC OA Dokumentation:
- [_original Config](https://www.winccoa.com/documentation/WinCCOA/latest/en_US/Notes/dpconfig_original.html)
- [_archive Config](https://www.winccoa.com/documentation/WinCCOA/latest/en_US/Notes/dpconfig_archive.html)
- [_pv_range Config](https://www.winccoa.com/documentation/WinCCOA/latest/en_US/Notes/dpconfig_pv_range.html)
- [_address Config](https://www.winccoa.com/documentation/WinCCOA/latest/en_US/Notes/dpconfig_address.html)

### Projektdokumentation:
- `docs/architecture.md` - Systemarchitektur
- `docs/json-to-winccoa-db-design.md` - Design-Dokument
- `docs/original-config-status.md` - OriginalConfig Details

---

**Autor:** AI Assistant  
**Letzte Aktualisierung:** 2026-02-15
