// ============================================================================
// DpTypeDefinition.ctl - Strukturdefinitionen für dpType Handling
// ============================================================================
// Layer: Types Layer
// Beschreibung: Definiert Strukturen für dpType-Definitionen aus JSON
// ============================================================================

// ----------------------------------------------------------------------------
// DpTypeDefinition - Vollständige dpType-Definition
// ----------------------------------------------------------------------------
struct DpTypeDefinition
{
  string typeName;              // Name des dpTypes (z.B. "ExampleType")
  string description;           // Description (not used - set via _common config in instances)
  dyn_string elements;          // Element-Namen (z.B. ["value", "status"])
  dyn_int elementTypes;         // Element-Typen (DPEL_INT, DPEL_FLOAT, etc.)
  bool createMasterDp;          // Soll Master-DP erstellt werden?
  string masterDpName;          // Name des Master-DP (auto-generated as _mp_<typeName>)
  anytype masterConfigs;        // Master-DP Konfigurationen (als mapping oder struct)
};

// ----------------------------------------------------------------------------
// DpElementDefinition - Definition eines einzelnen dpType-Elements
// ----------------------------------------------------------------------------
struct DpElementDefinition
{
  string elementName;           // Name des Elements
  int elementType;              // DPEL_INT, DPEL_FLOAT, DPEL_STRING, etc.
  int arraySize;                // 0 = kein Array, >0 = Array-Größe
};
