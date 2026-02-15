// ============================================================================
// DpInstanceCreator.ctl - Datenpunkt-Instanz Erstellung
// ============================================================================
// Layer: Business Logic Layer
// Beschreibung: Erstellt Datenpunkt-Instanzen
// WinCC OA API: dpCreate(), dpExists()
// ============================================================================

#uses "CtrlPv2Admin"
#uses "json-dp-handler/utils/Constants"
#uses "json-dp-handler/utils/Logger"
#uses "json-dp-handler/dptype/TypeCreator"

// ----------------------------------------------------------------------------
// createNode - Node erstellen (Folder oder Datapoint)
// ----------------------------------------------------------------------------
// Parameter:
//   node: Mapping mit Node-Definition aus JSON
//   parentPath: Pfad des Eltern-Elements (für Hierarchie)
// Return:
//   int errorCode: ERR_SUCCESS, ERR_DP_EXISTS oder ERR_CONFIG_FAILED
// ----------------------------------------------------------------------------
string buildNodePath(string parentPath, string nodeName)
{
  if (parentPath == "")
  {
    return nodeName;
  }

  return parentPath + "." + nodeName;
}

// ----------------------------------------------------------------------------
// createNodeFromDefinition - Node aus JSON-Definition erstellen
// ----------------------------------------------------------------------------
// Parameter:
//   node: Mapping mit Node-Definition (name, nodeType, children, configs)
//   parentPath: Pfad des Parent-Nodes
//   typeName: Name des dpTypes (falls bereits erstellt)
// Return:
//   int errorCode
// ----------------------------------------------------------------------------
int createNodeFromDefinition(mapping node, string parentPath = "", string typeName = "")
{
  if (!mappingHasKey(node, "name") || !mappingHasKey(node, "nodeType"))
  {
    logWarning("Node missing 'name' or 'nodeType'", "DatapointManager");
    return ERR_CONFIG_FAILED;
  }

  string nodeType = node["nodeType"];
  string nodeName = node["name"];
  string fullPath = buildNodePath(parentPath, nodeName);

  logDebug("Creating node: " + fullPath + " (type: " + nodeType + ")", "DatapointManager");

  // Struktur-Nodes werden als Folder oder DP erstellt
  if (nodeType == "DPEL_STRUCT")
  {
    // Falls ein typeName übergeben wurde, ist es ein DP
    if (typeName != "")
    {
      return createDatapoint(fullPath, typeName);
    }
    else
    {
      // Sonst ist es ein Folder
      mapping configs;

      if (mappingHasKey(node, "configs"))
      {
        configs = node["configs"];
      }

      return createFolder(fullPath, configs);
    }
  }

  // Andere Typen sind Elemente - werden nicht einzeln erstellt
  logDebug("Element node (skipping): " + fullPath, "DatapointManager");
  return ERR_SUCCESS;
}

// ----------------------------------------------------------------------------
// createFolder - Ordner erstellen
// ----------------------------------------------------------------------------
// Parameter:
//   folderPath: Vollständiger Pfad des Ordners
//   configs: Mapping mit Configs (_common, _lock)
// Return:
//   int errorCode: ERR_SUCCESS, ERR_DP_EXISTS oder ERR_CONFIG_FAILED
// ----------------------------------------------------------------------------
int createFolder(string folderPath, mapping configs)
{
  logInfo("Creating folder: " + folderPath, "DatapointManager");

  // Prüfen ob bereits existiert
  if (dpExists(folderPath))
  {
    logWarning("Folder already exists: " + folderPath, "DatapointManager");
    return ERR_SUCCESS; // Kein Fehler - ist OK wenn Ordner schon da ist
  }

  // Folder-Type sicherstellen (leerer Struct)
  string folderTypeName = "_FolderStructure";

  if (!checkTypeExists(folderTypeName))
  {
    dyn_dyn_string elementNames;
    dyn_dyn_int elementTypes;

    // Root struct
    dyn_string row1;
    dyn_int types1;
    dynAppend(row1, folderTypeName);
    dynAppend(types1, DPEL_STRUCT);
    dynAppend(elementNames, row1);
    dynAppend(elementTypes, types1);

    int rc = dpTypeCreate(elementNames, elementTypes);

    if (rc != 0)
    {
      logWarning("Could not create folder type, using folder path only", "DatapointManager");
      // Folders sind implizit - kein echter Fehler
      return ERR_SUCCESS;
    }
  }

  // Ordner als DP erstellen
  int result = dpCreate(folderPath, folderTypeName);

  if (result != 0)
  {
    dyn_errClass err = getLastError();
    logSevere("dpCreate failed for folder '" + folderPath + "': " + err, "DatapointManager");
    return ERR_CONFIG_FAILED;
  }

  // TODO: Configs setzen wenn ConfigManager fertig ist
  // if (mappingHasKey(configs, "_common")) { ... }
  // if (mappingHasKey(configs, "_lock")) { ... }

  logInfo("Successfully created folder: " + folderPath, "DatapointManager");
  return ERR_SUCCESS;
}

// ----------------------------------------------------------------------------
// createDatapoint - Datenpunkt erstellen
// ----------------------------------------------------------------------------
// Parameter:
//   dpPath: Vollständiger Pfad des Datenpunkts
//   dpType: Type-Name oder Type-Definition
//   configs: Mapping mit Configs
//   elements: Array mit Element-Definitionen (für _original values)
// Return:
//   int errorCode: ERR_SUCCESS, ERR_DP_EXISTS oder ERR_CONFIG_FAILED
// ----------------------------------------------------------------------------
int createDatapoint(string dpPath, string typeName)
{
  logInfo("Creating datapoint: " + dpPath + " (type: " + typeName + ")", "DatapointManager");

  // Prüfen ob bereits existiert
  if (dpExists(dpPath))
  {
    logWarning("Datapoint already exists: " + dpPath, "DatapointManager");
    return ERR_DP_EXISTS;
  }

  // Prüfen ob Type existiert
  if (!checkTypeExists(typeName))
  {
    logSevere("Type does not exist: " + typeName, "DatapointManager");
    return ERR_CONFIG_FAILED;
  }

  // Datenpunkt erstellen
  int result = dpCreate(dpPath, typeName);

  if (result != 0)
  {
    dyn_errClass err = getLastError();
    logSevere("dpCreate failed for '" + dpPath + "': " + err, "DatapointManager");
    return ERR_CONFIG_FAILED;
  }

  logInfo("Successfully created datapoint: " + dpPath, "DatapointManager");
  return ERR_SUCCESS;
}

// ----------------------------------------------------------------------------
// setElementValues - Werte für alle Elemente setzen
// ----------------------------------------------------------------------------
// Parameter:
//   dpPath: Pfad zum Datenpunkt
//   elements: Array mit Element-Nodes (inkl. configs._original._value)
// Return:
//   int errorCode: ERR_SUCCESS oder ERR_CONFIG_FAILED
// ----------------------------------------------------------------------------
int setElementValue(string dpePath, anytype value)
{
  logDebug("Setting value for: " + dpePath, "DatapointManager");

  // Prüfen ob DPE existiert
  if (!dpExists(dpePath))
  {
    logWarning("DPE does not exist: " + dpePath, "DatapointManager");
    return ERR_CONFIG_FAILED;
  }

  // Wert setzen
  int result = dpSetWait(dpePath, value);

  if (result != 0)
  {
    dyn_errClass err = getLastError();
    logSevere("dpSetWait failed for '" + dpePath + "': " + err, "DatapointManager");
    return ERR_CONFIG_FAILED;
  }

  logDebug("Successfully set value for: " + dpePath, "DatapointManager");
  return ERR_SUCCESS;
}

// ----------------------------------------------------------------------------
// processNodeHierarchy - Rekursive Verarbeitung von Node-Hierarchie
// ----------------------------------------------------------------------------
// Parameter:
//   nodes: Array von Nodes (mit children)
//   parentPath: Aktueller Parent-Pfad
// Return:
//   int: Anzahl erstellter Nodes
// ----------------------------------------------------------------------------
int processNodeHierarchy(dyn_mapping nodes, string parentPath = "")
{
  logDebug("Processing node hierarchy, parent: " + parentPath, "DatapointManager");

  int count = 0;

  for (int i = 1; i <= dynlen(nodes); i++)
  {
    mapping node = nodes[i];

    if (!mappingHasKey(node, "name"))
    {
      logWarning("Node missing 'name', skipping", "DatapointManager");
      continue;
    }

    string nodeName = node["name"];
    string fullPath = buildNodePath(parentPath, nodeName);

    // Node erstellen
    int rc = createNodeFromDefinition(node, parentPath, "");

    if (rc == ERR_SUCCESS)
    {
      count++;
    }

    // Rekursiv children verarbeiten
    if (mappingHasKey(node, "children") && isA(node["children"], DYN_MAPPING_VAR))
    {
      dyn_mapping children = node["children"];
      int childCount = processNodeHierarchy(children, fullPath);
      count += childCount;
    }
  }

  logInfo("Processed " + count + " nodes", "DatapointManager");
  return count;
}
