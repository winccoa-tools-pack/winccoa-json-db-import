// ============================================================================
// ImportData.ctl - Strukturdefinitionen für Import-Prozess
// ============================================================================
// Layer: Types Layer
// Beschreibung: Definiert Strukturen für den Import-Prozess
// ============================================================================

#uses "json-dp-handler/types/NodeData"
#uses "json-dp-handler/types/DpTypeDefinition"

// ----------------------------------------------------------------------------
// ImportData - Alle extrahierten Daten aus JSON
// ----------------------------------------------------------------------------
// Hinweis: CTL unterstützt keine dyn_StructName, daher anytype verwenden
// nodes und dpTypes sind dyn_anytype Arrays die NodeData/DpTypeDefinition
// Structs enthalten
// ----------------------------------------------------------------------------
struct ImportData
{
  anytype nodes;                         // dyn_anytype mit NodeData Structs
  anytype dpTypes;                       // dyn_anytype mit DpTypeDefinition Structs
  int nodeCount;                         // Anzahl Nodes
  int typeCount;                         // Anzahl dpTypes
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
