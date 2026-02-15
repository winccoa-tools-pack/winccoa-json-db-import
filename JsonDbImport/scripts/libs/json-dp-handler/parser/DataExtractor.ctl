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
  mapping uniqueTypes; // typeName → jsonNode mapping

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
    string typeName = typeNames[i];
    mapping jsonNode = uniqueTypes[typeName]; // JSON node für diesen Type

    DpTypeDefinition typeDef;
    int rc = _buildTypeDefinition(jsonNode, typeName, typeDef);

    if (rc == ERR_SUCCESS)
    {
      dynAppend(typesArray, typeDef);
    }
    else
    {
      logWarning("Failed to build type definition for: " + typeName, "DataExtractor");
    }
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

  // Unique Types sammeln (speichere jsonNode für Type-Struktur-Extraktion)
  if (nodeType == "DPEL_STRUCT")
  {
    uniqueTypes[fullPath] = jsonNode; // Speichere komplettes JSON node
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

// ----------------------------------------------------------------------------
// _buildTypeDefinition - Baut DpTypeDefinition aus JSON node
// ----------------------------------------------------------------------------
// Parameter:
//   jsonNode: JSON node mapping (DPEL_STRUCT mit children)
//   typeName: Name des dpTypes (fullPath)
//   &typeDef: Output - DpTypeDefinition struct
// Return:
//   int: ERR_SUCCESS oder Error-Code
// ----------------------------------------------------------------------------
int _buildTypeDefinition(mapping jsonNode, string typeName, DpTypeDefinition &typeDef)
{
  logDebug("Building type definition for: " + typeName, "DataExtractor");

  typeDef.typeName = typeName;
  typeDef.createMasterDp = false; // TODO: Aus metadata lesen
  typeDef.masterDpName = "";
  typeDef.elements = makeDynString();
  typeDef.elementTypes = makeDynInt();

  // Wenn keine children, ist es ein leerer Type
  if (!mappingHasKey(jsonNode, "children"))
  {
    logDebug("Type has no children: " + typeName, "DataExtractor");
    return ERR_SUCCESS;
  }

  dyn_mapping children = jsonNode["children"];

  // Elements und Types aus children extrahieren
  for (int i = 1; i <= dynlen(children); i++)
  {
    mapping child = children[i];

    if (!mappingHasKey(child, "name") || !mappingHasKey(child, "nodeType"))
    {
      logWarning("Child missing 'name' or 'nodeType' in type: " + typeName, "DataExtractor");
      continue;
    }

    string childName = child["name"];
    string childNodeType = child["nodeType"];

    // Element zur Definition hinzufügen
    dynAppend(typeDef.elements, childName);

    // NodeType String → dpElementType int konvertieren
    int elementType = _mapNodeTypeToElementType(childNodeType);
    dynAppend(typeDef.elementTypes, elementType);
  }

  logDebug("Built type '" + typeName + "' with " + dynlen(typeDef.elements) + " elements", "DataExtractor");
  return ERR_SUCCESS;
}

// ----------------------------------------------------------------------------
// _mapNodeTypeToElementType - Konvertiert nodeType String zu dpElementType int
// ----------------------------------------------------------------------------
// Parameter:
//   nodeType: nodeType String (z.B. "DPEL_INT", "DPEL_FLOAT")
// Return:
//   int: dpElementType constant oder DPEL_STRUCT als Default
// ----------------------------------------------------------------------------
int _mapNodeTypeToElementType(string nodeType)
{
  // Mapping von String zu WinCC OA dpElementType Constants
  if (nodeType == "DPEL_INT")         return DPEL_INT;

  if (nodeType == "DPEL_FLOAT")       return DPEL_FLOAT;

  if (nodeType == "DPEL_BOOL")        return DPEL_BOOL;

  if (nodeType == "DPEL_STRING")      return DPEL_STRING;

  if (nodeType == "DPEL_STRUCT")      return DPEL_STRUCT;

  if (nodeType == "DPEL_UINT")        return DPEL_UINT;

  if (nodeType == "DPEL_CHAR")        return DPEL_CHAR;

  if (nodeType == "DPEL_LONG")        return DPEL_LONG;

  if (nodeType == "DPEL_ULONG")       return DPEL_ULONG;

  if (nodeType == "DPEL_BIT32")       return DPEL_BIT32;

  if (nodeType == "DPEL_BIT64")       return DPEL_BIT64;

  if (nodeType == "DPEL_BLOB")        return DPEL_BLOB;

  if (nodeType == "DPEL_DYN_INT")     return DPEL_DYN_INT;

  if (nodeType == "DPEL_DYN_FLOAT")   return DPEL_DYN_FLOAT;

  if (nodeType == "DPEL_DYN_BOOL")    return DPEL_DYN_BOOL;

  if (nodeType == "DPEL_DYN_STRING")  return DPEL_DYN_STRING;

  logWarning("Unknown nodeType: " + nodeType + ", using DPEL_STRUCT", "DataExtractor");
  return DPEL_STRUCT;
}
