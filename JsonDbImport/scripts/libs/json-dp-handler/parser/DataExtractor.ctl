// ============================================================================
// DataExtractor.ctl - Extrahiert typsichere Strukturen aus geparsten JSON
// ============================================================================
// Layer: Parser Layer
// Beschreibung: Konvertiert dynamische JSON mappings in typsichere CTL Structs
// ============================================================================

#uses "json-dp-handler/utils/Constants"
#uses "json-dp-handler/utils/Logger"
#uses "json-dp-handler/types/ImportData"
#uses "json-dp-handler/types/NodeData"
#uses "json-dp-handler/types/DpTypeDefinition"

// ============================================================================
// PUBLIC FUNCTIONS
// ============================================================================

// ----------------------------------------------------------------------------
// extractImportData - Extrahiert alle Daten aus geparsten JSON
// ----------------------------------------------------------------------------
// Parameter:
//   parsedData: Geparste JSON-Daten (mapping)
//   &importData: Output - Extrahierte Import-Daten (ImportData struct)
// Return:
//   int: ERR_SUCCESS oder Error-Code
// ----------------------------------------------------------------------------
int extractImportData(mapping parsedData, ImportData &importData)
{
  dyn_anytype nodesArray;
  dyn_anytype typesArray;
  mapping uniqueTypes;

  logInfo("Extracting import data from parsed JSON", "DataExtractor");

  // Nodes aus JSON extrahieren
  if (!mappingHasKey(parsedData, "nodes"))
  {
    logWarning("No 'nodes' key in parsed data", "DataExtractor");
    return ERR_SCHEMA_VALIDATION;
  }

  dyn_mapping jsonNodes = parsedData["nodes"];

  // Nodes rekursiv verarbeiten und in NodeData structs konvertieren
  for (int i = 1; i <= dynlen(jsonNodes); i++)
  {
    _extractNodeRecursive(jsonNodes[i], "", nodesArray, uniqueTypes);
  }

  // dpTypes aus uniqueTypes mapping erstellen
  dyn_string typeNames = mappingKeys(uniqueTypes);

  for (int i = 1; i <= dynlen(typeNames); i++)
  {
    DpTypeDefinition typeDef;
    typeDef.typeName = typeNames[i];
    typeDef.createMasterDp = false; // TODO: Aus metadata lesen
    typeDef.masterDpName = "";

    dynAppend(typesArray, typeDef);
  }

  // ImportData struct füllen
  importData.nodes = nodesArray;
  importData.dpTypes = typesArray;
  importData.nodeCount = dynlen(nodesArray);
  importData.typeCount = dynlen(typesArray);

  logInfo("Extracted " + importData.nodeCount + " nodes, " +
          importData.typeCount + " unique types", "DataExtractor");

  return ERR_SUCCESS;
}

// ============================================================================
// PRIVATE FUNCTIONS
// ============================================================================

// ----------------------------------------------------------------------------
// _extractNodeRecursive - Rekursive Helper-Funktion für Node-Extraktion
// ----------------------------------------------------------------------------
// Parameter:
//   jsonNode: JSON node mapping
//   parentPath: Pfad des Parent-Nodes
//   &nodesArray: Output - Array von NodeData structs
//   &uniqueTypes: Output - Mapping von dpType Namen (für Deduplizierung)
// ----------------------------------------------------------------------------
void _extractNodeRecursive(mapping jsonNode, string parentPath, dyn_anytype &nodesArray, mapping &uniqueTypes)
{
  NodeData node;
  string nodeName;
  string nodeType;
  string fullPath;

  // Name und Type extrahieren
  if (!mappingHasKey(jsonNode, "name"))
  {
    logWarning("Node missing 'name' field", "DataExtractor");
    return;
  }

  nodeName = jsonNode["name"];
  fullPath = (parentPath == "") ? nodeName : (parentPath + "." + nodeName);

  // nodeType extrahieren
  if (mappingHasKey(jsonNode, "nodeType"))
  {
    nodeType = jsonNode["nodeType"];
  }
  else
  {
    nodeType = "DPEL_STRUCT"; // Default
  }

  // NodeData struct füllen
  node.dpName = fullPath;
  node.dpType = nodeType;
  node.parentDp = parentPath;
  node.isMaster = false; // TODO: Aus metadata lesen

  // Unique Types sammeln
  if (nodeType == "DPEL_STRUCT")
  {
    uniqueTypes[fullPath] = true; // Als dpType registrieren
  }

  // Children verarbeiten
  if (mappingHasKey(jsonNode, "children"))
  {
    dyn_mapping children = jsonNode["children"];
    dyn_string childNames;

    for (int i = 1; i <= dynlen(children); i++)
    {
      dynAppend(childNames, children[i]["name"]);
      _extractNodeRecursive(children[i], fullPath, nodesArray, uniqueTypes);
    }

    node.children = childNames;
  }

  // Configs verarbeiten (vorerst leer, später aus JSON configs extrahieren)
  node.configs = makeDynAnytype(); // Leeres Array für ConfigData Structs

  // Node zu Array hinzufügen
  dynAppend(nodesArray, node);
}
