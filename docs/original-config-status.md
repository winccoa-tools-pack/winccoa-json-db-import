# _original Config - Implementierungsstatus

**Referenz:** [WinCC OA Dokumentation - _original](https://www.winccoa.com/documentation/WinCCOA/latest/en_US/Notes/dpconfig_original.html)

---

## ✅ Implementiert (5 Attribute)

### 1. `value` - Original Value
- **Typ:** `anytype` (var)
- **Zugriff:** READ+WRITE
- **Beschreibung:** Der Originalwert eines Datenpunkts
- **Verwendung:** `configData["value"] = 42.5`
- **WinCC OA API:** `dpSetWait(dpe + ":_original.._value", value)`

### 2. `userbit1` bis `userbit32` - User-Defined Bits
- **Typ:** `bool` (32 Bits)
- **Zugriff:** READ+WRITE
- **Bit-Nummer:** 24-55
- **Beschreibung:** Benutzerdefinierte Bits für Qualitätsinformationen (z.B. Driver-Status)
- **Verwendung:** `configData["userbit2"] = true`
- **WinCC OA API:** `dpSetWait(dpe + ":_original.._userbit2", true)`
- **Hinweis:** Überlappen mit userbyte/userword

### 3. `exp_inv` - Explicitly Invalid
- **Typ:** `bool`
- **Zugriff:** READ+WRITE
- **Bit-Nummer:** 5
- **Beschreibung:** Wert wurde explizit vom User als ungültig markiert (PARA Modul)
- **Verwendung:** `configData["exp_inv"] = true`
- **WinCC OA API:** `dpSetWait(dpe + ":_original.._exp_inv", true)`

### 4. `active` - Config Active/Inactive
- **Typ:** `bool`
- **Zugriff:** READ+WRITE
- **Bit-Nummer:** 0
- **Beschreibung:** Die _active Config wird aktiviert oder deaktiviert
- **Verwendung:** `configData["active"] = true`
- **WinCC OA API:** `dpSetWait(dpe + ":_original.._active", true)`

---

## ❌ Nicht implementiert (schreibbare Attribute)

### User-Bit Alternative Formate (4 Attribute)

#### `userbyte1` - User Byte 1
- **Typ:** `byte` (8 bits)
- **Zugriff:** READ+WRITE
- **Bit-Nummer:** 24
- **Beschreibung:** Überschreibt userbits 1-8
- **WinCC OA API:** `dpSetWait(dpe + ":_original.._userbyte1", byteValue)`

#### `userbyte2` - User Byte 2
- **Typ:** `byte` (8 bits)
- **Zugriff:** READ+WRITE
- **Bit-Nummer:** 32
- **Beschreibung:** Überschreibt userbits 9-16
- **WinCC OA API:** `dpSetWait(dpe + ":_original.._userbyte2", byteValue)`

#### `userbyte3` - User Byte 3
- **Typ:** `byte` (8 bits)
- **Zugriff:** READ+WRITE
- **Bit-Nummer:** 40
- **Beschreibung:** Überschreibt userbits 17-24
- **WinCC OA API:** `dpSetWait(dpe + ":_original.._userbyte3", byteValue)`

#### `userbyte4` - User Byte 4
- **Typ:** `byte` (8 bits)
- **Zugriff:** READ+WRITE
- **Bit-Nummer:** 48
- **Beschreibung:** Überschreibt userbits 25-32
- **WinCC OA API:** `dpSetWait(dpe + ":_original.._userbyte4", byteValue)`

#### `userword1` - User Word 1
- **Typ:** `unsigned` (16 bits)
- **Zugriff:** READ+WRITE
- **Bit-Nummer:** 24
- **Beschreibung:** Überschreibt userbits 1-16
- **WinCC OA API:** `dpSetWait(dpe + ":_original.._userword1", wordValue)`

#### `userword2` - User Word 2
- **Typ:** `unsigned` (16 bits)
- **Zugriff:** READ+WRITE
- **Bit-Nummer:** 40
- **Beschreibung:** Überschreibt userbits 17-32
- **WinCC OA API:** `dpSetWait(dpe + ":_original.._userword2", wordValue)`

#### `userbits` - All User Bits
- **Typ:** `bit32` (32 bits)
- **Zugriff:** READ+WRITE
- **Bit-Nummer:** 24
- **Beschreibung:** Alle 32 User-Bits auf einmal setzen
- **WinCC OA API:** `dpSetWait(dpe + ":_original.._userbits", bit32Value)`

### Status Flags (12 Attribute)

#### `exp_default` - Explicitly Default
- **Typ:** `bool`
- **Zugriff:** READ+WRITE
- **Bit-Nummer:** 1
- **Beschreibung:** Default-Wert wurde explizit vom User gesetzt (PARA Modul)
- **WinCC OA API:** `dpSetWait(dpe + ":_original.._exp_default", true)`

#### `aut_default` - Automatic Default
- **Typ:** `bool`
- **Zugriff:** READ+WRITE
- **Bit-Nummer:** 2
- **Beschreibung:** Default-Wert automatisch vom System gesetzt (z.B. bei Value Range Violation)
- **WinCC OA API:** `dpSetWait(dpe + ":_original.._aut_default", true)`

#### `out_prange` - Out of PV Range
- **Typ:** `bool`
- **Zugriff:** READ+WRITE
- **Bit-Nummer:** 3
- **Beschreibung:** WinCC OA Value Range wurde verletzt (_pv_range oder _u_range)
- **WinCC OA API:** `dpSetWait(dpe + ":_original.._out_prange", true)`

#### `out_range` - Out of Range
- **Typ:** `bool`
- **Zugriff:** READ+WRITE
- **Bit-Nummer:** 4
- **Beschreibung:** PLC-Wert konnte nicht in WinCC OA DPE konvertiert werden
- **Hinweis:** Setzt automatisch auch `out_prange`
- **WinCC OA API:** `dpSetWait(dpe + ":_original.._out_range", true)`

#### `aut_inv` - Automatic Invalid
- **Typ:** `bool`
- **Zugriff:** READ+WRITE
- **Bit-Nummer:** 6
- **Beschreibung:** Ungültiger Wert von Interface Driver gesetzt
- **WinCC OA API:** `dpSetWait(dpe + ":_original.._aut_inv", true)`

#### `default_bad` - Invalid Default
- **Typ:** `bool`
- **Zugriff:** READ+WRITE
- **Bit-Nummer:** 8
- **Beschreibung:** Default-Wert ist ungültig
- **WinCC OA API:** `dpSetWait(dpe + ":_original.._default_bad", true)`

#### `from_GI` - From General Inquiry
- **Typ:** `bool`
- **Zugriff:** READ+WRITE
- **Bit-Nummer:** 9
- **Beschreibung:** Wert wurde während General Query gesetzt (Driver Start/Redundanzwechsel)
- **WinCC OA API:** `dpSetWait(dpe + ":_original.._from_GI", true)`

#### `from_SI` - From Single Inquiry
- **Typ:** `bool`
- **Zugriff:** READ+WRITE
- **Bit-Nummer:** 10
- **Beschreibung:** Wert wurde während Individual Query gesetzt (_DriverCommon.SQ)
- **WinCC OA API:** `dpSetWait(dpe + ":_original.._from_SI", true)`

#### `compr` - Compressed
- **Typ:** `bool`
- **Zugriff:** READ+WRITE
- **Bit-Nummer:** 13
- **Beschreibung:** Archivierter Wert wurde in der Datenbank komprimiert
- **Hinweis:** Nur für _offline Config, bei Query immer FALSE
- **WinCC OA API:** `dpSetWait(dpe + ":_original.._compr", true)`

#### `transition` - Transition State
- **Typ:** `bool`
- **Zugriff:** READ+WRITE
- **Bit-Nummer:** 18
- **Beschreibung:** Wert an PLC gesendet, Bestätigung noch ausstehend
- **Default:** FALSE
- **WinCC OA API:** `dpSetWait(dpe + ":_original.._transition", true)`

#### `value_changed` - Value Changed
- **Typ:** `bool`
- **Zugriff:** READ+WRITE
- **Bit-Nummer:** 20
- **Beschreibung:** Original-Wert hat sich geändert (TRUE)
- **Hinweis:** Erster Wert zählt nicht; nur für einfache Datentypen (keine bit32/dpId/blob/struct/dyn/langString)
- **WinCC OA API:** `dpSetWait(dpe + ":_original.._value_changed", true)`

#### `value_up` - Value Increasing
- **Typ:** `bool`
- **Zugriff:** READ+WRITE
- **Bit-Nummer:** 21
- **Beschreibung:** Original-Wert steigt (TRUE); auch TRUE wenn gleich
- **Hinweis:** Erster Wert zählt nicht; nur für einfache Datentypen
- **WinCC OA API:** `dpSetWait(dpe + ":_original.._value_up", true)`

#### `uncertain` - Uncertain Quality
- **Typ:** `bool`
- **Zugriff:** READ+WRITE
- **Bit-Nummer:** 22
- **Beschreibung:** Poll-on-use Peripheral Address wird aktuell nicht gepoll
- **WinCC OA API:** `dpSetWait(dpe + ":_original.._uncertain", true)`

### Spezielle Attribute (2)

#### `alert_range` - Alert Range
- **Typ:** `uint`
- **Zugriff:** READ+WRITE
- **Beschreibung:** Alert Range explizit setzen (statt aus Original Value zu evaluieren)
- **Beispiel:** `<0: Alert "Low"`, `>0: Alert "High"`, `==0: Normal`
- **Use Case:** `dpSet(x + ":_original.._value", 0, x + ":_original.._alert_range", 2)` triggert "High" Alert statt "Low"
- **WinCC OA API:** `dpSetWait(dpe + ":_original.._alert_range", rangeValue)`

#### `out_of_service` - Out of Service
- **Typ:** `bool`
- **Zugriff:** READ+WRITE
- **Beschreibung:** Driver kann setzen wenn Component außer Betrieb ist
- **Hinweis:** Wird von WinCC OA Treibern aktuell nicht verwendet
- **WinCC OA API:** `dpSetWait(dpe + ":_original.._out_of_service", true)`

#### `last_value_storage_off` - Disable Last Value Storage
- **Typ:** `bool`
- **Zugriff:** READ+WRITE
- **Bit-Nummer:** 19
- **Beschreibung:** Deaktiviert Last Value Storage in RAIMA/SQLite Datenbank
- **Hinweis:** Wert wird bei WinCC OA Start mit letztem gespeicherten Wert initialisiert (unabhängig von aktuellen Änderungen)
- **WinCC OA API:** `dpSetWait(dpe + ":_original.._last_value_storage_off", true)`

---

## 🔒 Read-Only Attribute (nicht setzbar)

Diese Attribute können nur **gelesen** werden, nicht gesetzt:

### Berechnete/Virtuelle Bits

- `_bad` - Virtual: `_invalid || _out_prange`
- `_invalid` - Virtual: `_exp_inv || _aut_inv || _stime_inv`
- `_default` - Virtual: `_exp_default || _aut_default`
- `_online_bad` - Virtual: `_default ? _default_bad : _bad`
- `_offline_bad` - Virtual berechnet aus mehreren Flags

### System-Informationen

- `_stime` - Source Time (Zeit der letzten Wertänderung)
- `_stime_inv` - Source Time invalid (Bit 17)
- `_manager` - Manager der den Wert gesetzt hat (int)
- `_user` - Eingeloggter User beim Setzen (int)
- `_type` - Config Type des DPE (0=gelöscht, 1=existiert)

### Status-Informationen

- `_status` - Bit-Pattern für alle Status Bits (bit32, Bits 0-23 intern + 24-31 User)
- `_status64` - Erweitertes Bit-Pattern (bit64, Bits 0-23 intern + 24-55 User)
- `_text` - Aktueller Alert-Text (langString)
- `_pa_quality` - Zusätzliche Qualitätsinformation (int 8 Bits, aktuell nicht verwendet)
- `_quality_code` - Quality Code (int 16 Bits, aktuell nicht verwendet)

### Archive-spezifisch (nur _offline)

- `_corr` - Correction Value (Bit 12)
- `_comp_corr` - Compression based on correction values (Bit 14)
- `_corr_add` - Additional correction value (Bit 15)
- `_comp_inv` - Compression based on invalid values (Bit 16)

---

## 📊 Test-Abdeckung

### Implementierte Tests (14)

1. ✅ `testSetOriginalValue` - Float-Wert 42.5
2. ✅ `testSetOriginalIntValue` - Integer-Wert 123
3. ✅ `testSetOriginalBoolValue` - Boolean true
4. ✅ `testSetUserBits` - Bits 2, 4, 8 (wie Doku-Beispiel)
5. ✅ `testSetExpInvalid` - Explizit invalid Flag
6. ✅ `testSetOnlyUserBits` - Nur Bits ohne Wert
7. ✅ `testSetEmptyConfig` - Leere Config
8. ✅ `testSetConfigInvalidDatapoint` - Fehlerfall
9. ✅ `testOverwriteOriginalValue` - Wert aktualisieren
10. ✅ `testSetMultipleUserBits` - 5 verschiedene Bits (1, 5, 10, 15, 32)
11. ✅ `testSetNegativeValue` - Negativer Wert -99.99
12. ✅ `testSetZeroValue` - Null-Wert 0.0
13. ✅ `testSetActiveFlag` - Active true mit Wert
14. ✅ `testSetActiveDeactivate` - Active false

---

## 🎯 Implementierungs-Prioritäten

### Hoch (für Production wichtig)

1. **`out_prange`** - Value Range Verletzungen
2. **`exp_default`** - Explizite Default-Werte
3. **`aut_inv`** - Driver-Invalids
4. **`userbyte1-4`** - Effizienter als einzelne Bits

### Mittel (nützlich für spezielle Fälle)

5. **`alert_range`** - Explizite Alert-Steuerung
6. **`transition`** - Command Acknowledgement
7. **`from_GI` / `from_SI`** - Query-Tracking
8. **`userword1-2`** - 16-Bit User-Daten

### Niedrig (selten gebraucht)

9. **`value_changed` / `value_up`** - Trend-Analysen
10. **`uncertain`** - Poll-on-use Status
11. **`last_value_storage_off`** - Performance-Optimierung
12. **`out_of_service`** - Maintenance Mode

---

## 📝 Verwendungsbeispiele

### Beispiel 1: Wert mit User-Bits (wie Dokumentation)

```ctrl
mapping configData;
configData["value"] = 12;
configData["userbit2"] = true;
configData["userbit4"] = true;
configData["userbit8"] = true;

setOriginalConfig("TestDP_1.element", configData);
```

### Beispiel 2: Explizit Invalid markieren

```ctrl
mapping configData;
configData["value"] = 0.0;
configData["exp_inv"] = true;  // Wert ist ungültig

setOriginalConfig("Sensor.measurement", configData);
```

### Beispiel 3: Config aktivieren

```ctrl
mapping configData;
configData["active"] = true;  // _original Config aktivieren
configData["value"] = 100.0;

setOriginalConfig("Motor.speed", configData);
```

---

**Stand:** 2026-02-08  
**Version:** 1.0  
**Implementiert:** 5 von 35+ Attributen (14%)
