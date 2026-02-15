// ============================================================================
// JSONParser.ctl - JSON Input Layer
// ============================================================================
// Layer: JSON Input Layer
// Komponenten: File Reader, JSON Parser, Schema Validator
// Beschreibung: Lesen, Parsen und Validieren von JSON-Dateien
// ============================================================================

#uses "json-dp-handler/utils/Constants"
#uses "json-dp-handler/utils/Logger"

// ----------------------------------------------------------------------------
/**
 * @brief Liest eine JSON-Datei ein
 * @param filePath Absoluter Pfad zur JSON-Datei
 * @param jsonContent Output - Dateiinhalt als String
 * @return ERR_SUCCESS oder ERR_FILE_NOT_FOUND
 */
int readJSONFile(string filePath, string &jsonContent)
{
  logDebug("readJSONFile", filePath);

  jsonContent = "";

  if (!isfile(filePath))
  {
    logWarning("File not found:", filePath);
    return ERR_FILE_NOT_FOUND;
  }

  file f = fopen(filePath, "r");

  if (ferror(f) != 0)
  {
    logWarning("Cannot open file:", filePath);
    return ERR_FILE_NOT_FOUND;
  }

  string line;

  while (feof(f) == 0)
  {
    fgets(line, 10000, f);
    jsonContent += line;
  }

  fclose(f);

  logDebug("File read successfully, size:", jsonContent.length());
  return ERR_SUCCESS;
}

// ----------------------------------------------------------------------------
/**
 * @brief Parsed JSON-String zu mapping
 * @param jsonContent JSON-String
 * @param parsedData Output - parsed mapping
 * @return ERR_SUCCESS oder ERR_INVALID_JSON
 */
int parseJSON(string jsonContent, mapping &parsedData)
{
  dyn_errClass err;

  logDebug("parseJSON", "length:", jsonContent.length());

  parsedData.clear();

  // Clear previous errors
  getLastError();

  parsedData = jsonDecode(jsonContent);

  // Error-Check ZUERST - jsonDecode setzt getLastError() bei Fehler
  err = getLastError();

  if (dynlen(err) > 0)
  {
    logWarning("JSON decode failed: " + err);
    return ERR_INVALID_JSON;
  }

  // Null-Check als Fallback
  if (isNull(parsedData))
  {
    logWarning("JSON decode returned null");
    return ERR_INVALID_JSON;
  }

  logDebug("JSON parsed successfully, keys:" + mappingKeys(parsedData));
  return ERR_SUCCESS;
}

// ----------------------------------------------------------------------------
/**
 * @brief Validiert JSON-Schema
 * @param parsedData Geparstes JSON mapping
 * @return ERR_SUCCESS oder ERR_SCHEMA_VALIDATION
 */
int validateJSONSchema(mapping parsedData)
{
  logDebug("validateJSONSchema");

  // Version prüfen
  if (!mappingHasKey(parsedData, "version"))
  {
    logWarning("Missing 'version' field");
    return ERR_SCHEMA_VALIDATION;
  }

  // Metadata prüfen
  if (!mappingHasKey(parsedData, "metadata"))
  {
    logWarning("Missing 'metadata' field");
    return ERR_SCHEMA_VALIDATION;
  }

  // Nodes prüfen
  if (!mappingHasKey(parsedData, "nodes"))
  {
    logWarning("Missing 'nodes' field");
    return ERR_SCHEMA_VALIDATION;
  }

  // nodes kann dyn_mapping oder dyn_anytype sein (nach jsonDecode)
  anytype nodesValue = parsedData["nodes"];

  if (!isDynVar(nodesValue))
  {
    logWarning("'nodes' is not a dynamic array");
    return ERR_SCHEMA_VALIDATION;
  }

  logDebug("Schema validation passed");
  return ERR_SUCCESS;
}

// ----------------------------------------------------------------------------
/**
 * @brief Extrahiert Nodes rekursiv aus JSON
 * @param parsedData Vollständiges JSON mapping
 * @param nodes Output - Liste aller Nodes (flach)
 * @param parentPath Rekursiver Pfad (für interne Nutzung)
 * @return Anzahl extrahierter Nodes
 */
int extractNodes(mapping parsedData, dyn_mapping &nodes, string parentPath = "")
{
  logDebug("extractNodes", "parentPath:", parentPath);

  nodes.clear();

  if (!mappingHasKey(parsedData, "nodes"))
  {
    return 0;
  }

  dyn_mapping rootNodes = parsedData["nodes"];

  for (int i = 1; i <= dynlen(rootNodes); i++)
  {
    mapping node = rootNodes[i];
    _extractNodesRecursive(node, nodes, parentPath);
  }

  logDebug("Extracted nodes:", dynlen(nodes));
  return dynlen(nodes);
}

// ----------------------------------------------------------------------------
/**
 * @brief Rekursive Helper-Funktion für extractNodes
 * @param node Aktueller Node
 * @param nodes Output - Liste aller Nodes
 * @param parentPath Pfad des Parent-Nodes
 */
void _extractNodesRecursive(mapping node, dyn_mapping &nodes, string parentPath = "")
{
  if (!mappingHasKey(node, "name") || !mappingHasKey(node, "nodeType"))
  {
    logWarning("Node missing 'name' or 'nodeType'");
    return;
  }

  string nodeName = node["name"];
  string fullPath = (parentPath == "") ? nodeName : (parentPath + "." + nodeName);

  // Node zu Liste hinzufügen
  mapping nodeWithPath = node;
  nodeWithPath["_fullPath"] = fullPath;
  dynAppend(nodes, nodeWithPath);

  // Rekursiv children verarbeiten
  if (mappingHasKey(node, "children") && isA(node["children"], DYN_MAPPING_VAR))
  {
    dyn_mapping children = node["children"];

    for (int i = 1; i <= dynlen(children); i++)
    {
      _extractNodesRecursive(children[i], nodes, fullPath);
    }
  }
}

// ----------------------------------------------------------------------------
/**
 * @brief Extrahiert dpType-Definitionen aus Nodes
 * @param nodes Liste aller Nodes
 * @param dpTypes Output - Mapping von Type-Name -> Type-Definition
 * @return Anzahl gefundener Types
 */
int extractDpTypeDefinitions(dyn_mapping nodes, mapping &dpTypes)
{
  logDebug("extractDpTypeDefinitions", dynlen(nodes), "nodes");

  dpTypes.clear();

  // TODO: Implementierung wenn Master-DP Logik benötigt wird
  // Für jetzt: Jede DPEL_STRUCT Node definiert eigenen dpType

  return mappinglen(dpTypes);
}

