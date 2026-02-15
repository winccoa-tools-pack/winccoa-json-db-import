// ============================================================================
// NodeData.ctl - Strukturdefinitionen für Node/Datapoint Hierarchie
// ============================================================================
// Layer: Types Layer
// Beschreibung: Definiert Strukturen für Node-Daten aus JSON
// ============================================================================

// ----------------------------------------------------------------------------
// Config Type Konstanten
// ----------------------------------------------------------------------------
const int CONFIG_TYPE_UNKNOWN = 0;
const int CONFIG_TYPE_ORIGINAL = 1;
const int CONFIG_TYPE_COMMON = 2;
const int CONFIG_TYPE_ARCHIVE = 3;
const int CONFIG_TYPE_PVRANGE = 4;
const int CONFIG_TYPE_GENERAL = 5;
const int CONFIG_TYPE_ALERTCLASS = 6;

// ----------------------------------------------------------------------------
// ConfigData - Tagged Union für Konfigurationsdaten
// ----------------------------------------------------------------------------
struct ConfigData
{
  int configType;               // CONFIG_TYPE_ARCHIVE, CONFIG_TYPE_PVRANGE, etc.
  anytype data;                 // Konkrete Konfig-Struktur (ArchiveConfigStruct, etc.)
};

// ----------------------------------------------------------------------------
// NodeData - Repräsentiert einen Node (Datapoint) aus JSON
// ----------------------------------------------------------------------------
struct NodeData
{
  string dpName;                // Name des Datapoints (voller Pfad)
  string dpType;                // dpType-Name (z.B. "ExampleType")
  string parentDp;              // Parent-DP (leer = root)
  bool isMaster;                // Ist dies ein Master-DP?
  dyn_string children;          // Child-DP Namen
  dyn_anytype configs;          // Array mit ConfigData Structs (Tagged Union Pattern)
};


void logNodeData(NodeData node)
{
  DebugN("Hello from logNodeData! Node: " + node.dpName + ", Type: " + node.dpType);
}