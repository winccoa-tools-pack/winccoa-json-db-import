// ============================================================================
// ImportData.ctl - Strukturdefinitionen für Import-Prozess
// ============================================================================
// Layer: Types Layer
// Beschreibung: Definiert Strukturen für den Import-Prozess
// ============================================================================

#uses "json-dp-handler/types/InstanceData"
#uses "json-dp-handler/types/DpTypeDefinition"

// ----------------------------------------------------------------------------
// ImportData - Alle extrahierten Daten aus JSON
// ----------------------------------------------------------------------------
// Beschreibung:
//   Neue Schema-Struktur: 1 JSON = 1 dpType + N Instanzen
//   - dpType: Definition der Struktur (Name, Elemente, Master-DP)
//   - instances: Array von Instanzen (konkrete Datenpunkte)
//
// Hinweis: CTL unterstützt keine dyn_StructName, daher anytype für instances
// ----------------------------------------------------------------------------
struct ImportData
{
  DpTypeDefinition dpType;              // Der dpType (Struktur-Definition)
  dyn_anytype instances;                // Array mit InstanceData Structs
  int instanceCount;                    // Anzahl Instanzen
};

// ----------------------------------------------------------------------------
// ValidationResult - Ergebnis der JSON-Validierung
// ----------------------------------------------------------------------------
struct ValidationResult
{
  bool isValid;                          // Ist JSON gültig?
  dyn_string errors;                     // Validierungs-Fehler
  dyn_string warnings;                   // Validierungs-Warnungen
};
