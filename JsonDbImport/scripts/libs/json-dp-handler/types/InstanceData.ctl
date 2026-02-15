// ============================================================================
// InstanceData.ctl - Strukturdefinition für Datenpunkt-Instanzen
// ============================================================================
// Layer: Types Layer
// Beschreibung: Definiert Struktur für Datenpunkt-Instanzen
// ============================================================================

// ----------------------------------------------------------------------------
// InstanceData - Repräsentiert eine Datenpunkt-Instanz
// ----------------------------------------------------------------------------
// Beschreibung:
//   Eine Instanz ist ein konkreter Datenpunkt vom definierten dpType.
//   Jede Instanz kann element-spezifische Konfigurationen haben.
//
// Beispiel:
//   name: "Motor001"
//   description: "Production line motor 1"
//   configs: mapping mit Element-Namen als Keys und Config-Mappings als Values
//     {
//       "Speed": { "_original": { "_value": 1500.0 } },
//       "Status": { "_original": { "_value": 1 } }
//     }
// ----------------------------------------------------------------------------
struct InstanceData
{
  string name;                          // Name der Instanz (z.B. "Motor001")
  string description;                   // Optional: Beschreibung
  mapping configs;                      // Element-Konfigurationen
  // Key: Element-Name (z.B. "Speed")
  // Value: Config-Mapping (z.B. {"_original": {...}})
};
