// ============================================================================
// TypeCreator.ctl - Datenpunkt-Typ Erstellung
// ============================================================================
// Layer: Business Logic Layer
// Beschreibung: Verwaltung von Datenpunkt-Typen (dpType)
// WinCC OA API: dpTypeCreate(), dpTypeExists()
// ============================================================================

//#uses "CtrlPv2Admin" //TODO: Brauchen wir das hier wirklich?
#uses "json-dp-handler/utils/Constants"
#uses "json-dp-handler/utils/Logger"
#uses "json-dp-handler/config/ConfigManager"
#uses "json-dp-handler/types/DpTypeDefinition"

// ============================================================================
// PUBLIC FUNCTIONS
// ============================================================================

// ----------------------------------------------------------------------------
// createDpTypeFromDefinition - Datenpunkt-Typ aus DpTypeDefinition struct erstellen
// ----------------------------------------------------------------------------
// Parameter:
//   typeDef: DpTypeDefinition struct mit typeName, elements, elementTypes
// Return:
//   int errorCode: ERR_SUCCESS, ERR_TYPE_EXISTS oder ERR_CONFIG_FAILED
// ----------------------------------------------------------------------------
int createDpTypeFromDefinition(DpTypeDefinition typeDef)
{
  string typeName = typeDef.typeName;
  logInfo("Creating dpType from definition: " + typeName, "TypeManager");

  // Prüfen ob Type bereits existiert
  if (checkTypeExists(typeName))
  {
    logWarning("Type already exists: " + typeName, "TypeManager");
    return ERR_TYPE_EXISTS;
  }

  // DpTypeDefinition → dyn_dyn_string/dyn_dyn_int konvertieren
  dyn_dyn_string elementNames;
  dyn_dyn_int elementTypes;

  // Zeile 1: Root-Struktur (Type-Name)
  dynAppend(elementNames, makeDynString(typeName));
  dynAppend(elementTypes, makeDynInt(DPEL_STRUCT));

  // Zeilen 2-N: Elements mit korrekter Tiefe aus hierarchischen Pfaden
  // Element path "General.ProductFamily" -> Tiefe 2, also ["", "", "ProductFamily"]
  for (int i = 1; i <= dynlen(typeDef.elements); i++)
  {
    string fullPath = typeDef.elements[i];
    int elementType = typeDef.elementTypes[i];

    // Split path by '.' to get depth and element name
    dyn_string pathParts = strsplit(fullPath, ".");
    int depth = dynlen(pathParts);
    string elementName = pathParts[depth]; // Last part is the element name

    // Build elementNames array: depth empty strings + element name
    dyn_string nameArray;

    for (int d = 0; d < depth; d++)
    {
      dynAppend(nameArray, "");
    }

    dynAppend(nameArray, elementName);

    // Build elementTypes array: depth zeros + element type
    dyn_int typeArray;

    for (int d = 0; d < depth; d++)
    {
      dynAppend(typeArray, 0);
    }

    dynAppend(typeArray, elementType);

    dynAppend(elementNames, nameArray);
    dynAppend(elementTypes, typeArray);
  }

  // dpType erstellen
  logDebug("Calling dpTypeCreate for: " + typeName, "TypeManager");
  int result = dpTypeCreate(elementNames, elementTypes);

  if (result != 0)
  {
    dyn_errClass err = getLastError();
    logSevere("dpTypeCreate failed for '" + typeName + "': " + err, "TypeManager");
    return ERR_CONFIG_FAILED;
  }

  logInfo("Successfully created dpType: " + typeName, "TypeManager");
  return ERR_SUCCESS;
}

// ============================================================================
// INTERNAL FUNCTIONS - Legacy (JSON mapping based)
// ============================================================================

// ----------------------------------------------------------------------------
// buildTypeStructureFromNode - dpType-Struktur aus JSON Node aufbauen
// ----------------------------------------------------------------------------
// Parameter:
//   node: JSON Node mapping (mit children)
//   elementNames: Output - Element-Namen für dpTypeCreate() (dyn_dyn_string)
//   elementTypes: Output - Element-Typen für dpTypeCreate() (dyn_dyn_int)
// Return:
//   int errorCode: ERR_SUCCESS oder ERR_CONFIG_FAILED
// ----------------------------------------------------------------------------
// buildTypeStructureFromNode - Type-Struktur aus JSON Node aufbauen (Entry Point)
// ----------------------------------------------------------------------------
// Parameter:
//   node: JSON Node mit nodeType="DPEL_STRUCT" und children
//   elementNames: OUT-Parameter mit dyn_dyn_string für dpTypeCreate
//   elementTypes: OUT-Parameter mit dyn_dyn_int für dpTypeCreate
// Return:
//   int errorCode: ERR_SUCCESS oder ERR_CONFIG_FAILED
// ----------------------------------------------------------------------------
int buildTypeStructureFromNode(mapping node, dyn_dyn_string &elementNames, dyn_dyn_int &elementTypes)
{
  logDebug("Building type structure from node: " + node["name"], "TypeManager");

  elementNames = makeDynString();
  elementTypes = makeDynInt();

  if (!mappingHasKey(node, "children"))
  {
    logWarning("Node has no children array", "TypeManager");
    return ERR_CONFIG_FAILED;
  }

  anytype childrenValue = node["children"];

  if (!isDynVar(childrenValue))
  {
    logWarning("Node children is not a dynamic array", "TypeManager");
    return ERR_CONFIG_FAILED;
  }

  dyn_mapping children = childrenValue;

  // Erste Zeile: Root-Struktur mit dem Type-Namen
  dynAppend(elementNames, makeDynString(node["name"]));
  dynAppend(elementTypes, makeDynInt(DPEL_STRUCT));

  // Rekursiv alle Children verarbeiten
  int rc = processChildrenRecursive(children, 1, elementNames, elementTypes);

  if (rc != ERR_SUCCESS)
    return rc;

  logInfo("Built type structure with " + (dynlen(elementNames) - 1) + " elements", "TypeManager");
  return ERR_SUCCESS;
}

// ----------------------------------------------------------------------------
// processChildrenRecursive - Rekursive Verarbeitung von Children
// ----------------------------------------------------------------------------
// Parameter:
//   children: Array von Child-Nodes
//   depth: Verschachtelungstiefe (1 = direkte Children des Root)
//   elementNames: IN/OUT-Parameter mit dyn_dyn_string
//   elementTypes: IN/OUT-Parameter mit dyn_dyn_int
// Return:
//   int errorCode: ERR_SUCCESS oder ERR_CONFIG_FAILED
// ----------------------------------------------------------------------------
int processChildrenRecursive(dyn_mapping children, int depth, dyn_dyn_string &elementNames, dyn_dyn_int &elementTypes)
{
  for (int i = 1; i <= dynlen(children); i++)
  {
    mapping child = children[i];

    if (!mappingHasKey(child, "name") || !mappingHasKey(child, "nodeType"))
    {
      logWarning("Child missing 'name' or 'nodeType'", "TypeManager");
      continue;
    }

    string childName = child["name"];
    string childNodeType = child["nodeType"];

    int childType = mapElementType(childNodeType);

    if (childType == -1)
    {
      logSevere("Invalid element type for '" + childName + "': " + childNodeType, "TypeManager");
      return ERR_CONFIG_FAILED;
    }

    // Namen-Array mit passender Tiefe vorbereiten
    // Depth 1: ["", "Name"]
    // Depth 2: ["", "", "Name"]
    // Depth 3: ["", "", "", "Name"]
    dyn_string nameRow;
    dyn_int typeRow;

    for (int d = 0; d < depth; d++)
    {
      dynAppend(nameRow, "");
      dynAppend(typeRow, 0);
    }

    dynAppend(nameRow, childName);
    dynAppend(typeRow, childType);

    dynAppend(elementNames, nameRow);
    dynAppend(elementTypes, typeRow);

    logDebug("Added element at depth " + depth + ": " + childName + " (type: " + childType + ")", "TypeManager");

    // Wenn Child ein DPEL_STRUCT ist und eigene children hat, rekursiv verarbeiten
    if (childType == DPEL_STRUCT && mappingHasKey(child, "children"))
    {
      anytype subChildrenValue = child["children"];

      if (isDynVar(subChildrenValue))
      {
        dyn_mapping subChildren = subChildrenValue;
        int rc = processChildrenRecursive(subChildren, depth + 1, elementNames, elementTypes);

        if (rc != ERR_SUCCESS)
          return rc;
      }
    }
  }

  return ERR_SUCCESS;
}

// ----------------------------------------------------------------------------
// checkTypeExists - Prüfen ob dpType bereits existiert
// ----------------------------------------------------------------------------
// Parameter:
//   typeName: Name des dpTypes
// Return:
//   bool: true wenn existiert, false wenn nicht
// ----------------------------------------------------------------------------
bool checkTypeExists(string typeName)
{
  logDebug("Checking if type exists: " + typeName, "TypeManager");

  // dpTypes() gibt dyn_string zurück mit matching types
  // Suche mit Wildcard-Pattern
  dyn_string types = dpTypes("*");

  // Suche nach exakter Übereinstimmung (case-sensitive)
  bool exists = false;

  for (int i = 1; i <= dynlen(types); i++)
  {
    if (types[i] == typeName)
    {
      exists = true;
      break;
    }
  }

  logDebug("Type '" + typeName + "' exists: " + exists + " (searched in " + dynlen(types) + " types)", "TypeManager");
  return exists;
}

// ----------------------------------------------------------------------------
// createDpType - Datenpunkt-Typ erstellen
// ----------------------------------------------------------------------------
// Parameter:
//   typeDefinition: Mapping mit Type-Definition aus JSON Node
//     - name: Type-Name
//     - children: Array von Element-Definitionen
// Return:
//   int errorCode: ERR_SUCCESS, ERR_TYPE_EXISTS oder ERR_CONFIG_FAILED
// ----------------------------------------------------------------------------
int createDpType(mapping typeDefinition)
{
  string typeName = typeDefinition["name"];
  logInfo("Creating dpType: " + typeName, "TypeManager");

  // Prüfen ob Type bereits existiert
  if (checkTypeExists(typeName))
  {
    logWarning("Type already exists: " + typeName, "TypeManager");
    return ERR_TYPE_EXISTS;
  }

  // Type-Struktur aus Node aufbauen
  dyn_dyn_string elementNames;
  dyn_dyn_int elementTypes;

  int rc = buildTypeStructureFromNode(typeDefinition, elementNames, elementTypes);

  if (rc != ERR_SUCCESS)
  {
    logSevere("Failed to build type structure for: " + typeName, "TypeManager");
    return rc;
  }

  // dpType erstellen
  logDebug("Calling dpTypeCreate for: " + typeName, "TypeManager");
  int result = dpTypeCreate(elementNames, elementTypes);

  if (result != 0)
  {
    dyn_errClass err = getLastError();
    logSevere("dpTypeCreate failed for '" + typeName + "': " + err, "TypeManager");
    return ERR_CONFIG_FAILED;
  }

  logInfo("Successfully created dpType: " + typeName, "TypeManager");
  return ERR_SUCCESS;
}

// ----------------------------------------------------------------------------
// createDpTypeFromStructure - Datenpunkt-Typ direkt erstellen (mit vorgefertigter Struktur)
// ----------------------------------------------------------------------------
// Parameter:
//   typeName: Name des Types
//   elementNames: Vorgefertigte dyn_dyn_string Struktur
//   elementTypes: Vorgefertigte dyn_dyn_int Struktur
// Return:
//   int errorCode: ERR_SUCCESS, ERR_TYPE_EXISTS oder ERR_CONFIG_FAILED
// ----------------------------------------------------------------------------
int createDpTypeFromStructure(string typeName, dyn_dyn_string elementNames, dyn_dyn_int elementTypes)
{
  logInfo("Creating dpType (direct): " + typeName, "TypeManager");

  // Prüfen ob Type bereits existiert
  if (checkTypeExists(typeName))
  {
    logWarning("Type already exists: " + typeName, "TypeManager");
    return ERR_TYPE_EXISTS;
  }

  // dpType erstellen
  logDebug("Calling dpTypeCreate for: " + typeName, "TypeManager");
  int result = dpTypeCreate(elementNames, elementTypes);

  if (result != 0)
  {
    dyn_errClass err = getLastError();
    logSevere("dpTypeCreate failed for '" + typeName + "': " + err, "TypeManager");
    return ERR_CONFIG_FAILED;
  }

  logInfo("Successfully created dpType: " + typeName, "TypeManager");
  return ERR_SUCCESS;
}

// ----------------------------------------------------------------------------
// createMasterDatapoint - Master-Datenpunkt erstellen (_mp_<type>)
// ----------------------------------------------------------------------------
// Parameter:
//   typeName: Name des Types (ohne _mp_ Prefix)
// Return:
//   int errorCode: ERR_SUCCESS, ERR_DP_EXISTS oder ERR_CONFIG_FAILED
// ----------------------------------------------------------------------------
int createMasterDatapoint(string typeName)
{
  string masterDpName = MASTER_DP_PREFIX + typeName;
  logInfo("Creating master datapoint: " + masterDpName, "TypeManager");

  // Prüfen ob Master-DP bereits existiert
  if (dpExists(masterDpName))
  {
    logWarning("Master datapoint already exists: " + masterDpName, "TypeManager");
    return ERR_DP_EXISTS;
  }

  // WICHTIG: Prüfen ob Type existiert BEVOR dpCreate() aufgerufen wird
  if (!checkTypeExists(typeName))
  {
    logSevere("Type does not exist: " + typeName, "TypeManager");
    return ERR_CONFIG_FAILED;
  }

  // Master-DP erstellen
  logDebug("Calling dpCreate for: " + masterDpName + " with type: " + typeName, "TypeManager");
  int result = dpCreate(masterDpName, typeName);

  if (result != 0)
  {
    dyn_errClass err = getLastError();
    logSevere("dpCreate failed for '" + masterDpName + "' (type: " + typeName + "): " + err, "TypeManager");
    return ERR_CONFIG_FAILED;
  }

  logInfo("Successfully created master datapoint: " + masterDpName, "TypeManager");
  return ERR_SUCCESS;
}

// ----------------------------------------------------------------------------
// applyConfigs - Configs auf Master-DP Elemente anwenden
// ----------------------------------------------------------------------------
// Parameter:
//   typeName: Name des Types
//   node: JSON Node mit children die configs haben
// Return:
//   int errorCode: ERR_SUCCESS oder ERR_CONFIG_FAILED
// ----------------------------------------------------------------------------
int applyConfigs(string typeName, mapping node)
{
  string masterDpName = MASTER_DP_PREFIX + typeName;
  logInfo("Applying configs to master DP: " + masterDpName, "TypeManager");

  if (!mappingHasKey(node, "children"))
  {
    logDebug("Node has no children - no configs to apply", "TypeManager");
    return ERR_SUCCESS;
  }

  anytype childrenValue = node["children"];

  if (!isDynVar(childrenValue))
  {
    logWarning("Node children is not a dynamic array", "TypeManager");
    return ERR_CONFIG_FAILED;
  }

  dyn_mapping children = childrenValue;
  int errorCount = 0;
  int configCount = 0;

  // Sequenziell über alle Children iterieren
  for (int i = 1; i <= dynlen(children); i++)
  {
    mapping child = children[i];

    if (!mappingHasKey(child, "name"))
      continue;

    string childName = child["name"];
    string dpe = masterDpName + "." + childName;

    // Prüfen ob DPE existiert
    if (!dpExists(dpe))
    {
      logWarning("DPE does not exist: " + dpe, "TypeManager");
      continue;
    }

    // Configs anwenden falls vorhanden
    if (mappingHasKey(child, "configs"))
    {
      mapping configs = child["configs"];
      dyn_string configNames = mappingKeys(configs);

      logDebug("Applying " + dynlen(configNames) + " config(s) to: " + dpe, "TypeManager");

      for (int j = 1; j <= dynlen(configNames); j++)
      {
        string configName = configNames[j];
        mapping configData = configs[configName];

        int rc = setConfig(dpe, configName, configData);

        if (rc != ERR_SUCCESS)
        {
          logWarning("Failed to set config '" + configName + "' on '" + dpe + "'", "TypeManager");
          errorCount++;
        }
        else
        {
          configCount++;
          logDebug("✓ Applied config '" + configName + "' to: " + dpe, "TypeManager");
        }
      }
    }
  }

  if (errorCount > 0)
  {
    logWarning("Applied " + configCount + " configs with " + errorCount + " error(s)", "TypeManager");
    return ERR_CONFIG_FAILED;
  }

  logInfo("Successfully applied " + configCount + " configs to: " + masterDpName, "TypeManager");
  return ERR_SUCCESS;
}

// ----------------------------------------------------------------------------
// mapElementType - JSON Element-Type zu WinCC OA Konstante mappen
// ----------------------------------------------------------------------------
// Parameter:
//   jsonType: Type-String aus JSON ("DPEL_FLOAT", "DPEL_INT", etc.)
// Return:
//   int: WinCC OA Type-Konstante (DPEL_FLOAT, DPEL_INT, etc.)
//        oder -1 bei unbekanntem Type
// ----------------------------------------------------------------------------
int mapElementType(string jsonType)
{
  logDebug("Mapping element type: " + jsonType, "TypeManager");

  // JSON verwendet direkt die WinCC OA Konstanten-Namen
  if (jsonType == "DPEL_FLOAT")  return DPEL_FLOAT;   // 22

  if (jsonType == "DPEL_INT")    return DPEL_INT;     // 21

  if (jsonType == "DPEL_BOOL")   return DPEL_BOOL;    // 23

  if (jsonType == "DPEL_STRING") return DPEL_STRING;  // 25

  if (jsonType == "DPEL_TIME")   return DPEL_TIME;    // 26

  if (jsonType == "DPEL_UINT")   return DPEL_UINT;    // 20

  if (jsonType == "DPEL_CHAR")   return DPEL_CHAR;    // 19

  if (jsonType == "DPEL_BIT32")  return DPEL_BIT32;   // 24

  if (jsonType == "DPEL_BIT64")  return DPEL_BIT64;   // 50

  if (jsonType == "DPEL_LONG")   return DPEL_LONG;    // 54

  if (jsonType == "DPEL_ULONG")  return DPEL_ULONG;   // 58

  if (jsonType == "DPEL_DPID")   return DPEL_DPID;    // 27

  if (jsonType == "DPEL_BLOB")   return DPEL_BLOB;    // 46

  if (jsonType == "DPEL_STRUCT") return DPEL_STRUCT;  // 1

  // Dynamic types
  if (jsonType == "DPEL_DYN_FLOAT")  return DPEL_DYN_FLOAT;  // 6

  if (jsonType == "DPEL_DYN_INT")    return DPEL_DYN_INT;    // 5

  if (jsonType == "DPEL_DYN_BOOL")   return DPEL_DYN_BOOL;   // 7

  if (jsonType == "DPEL_DYN_STRING") return DPEL_DYN_STRING; // 9

  if (jsonType == "DPEL_DYN_TIME")   return DPEL_DYN_TIME;   // 10

  if (jsonType == "DPEL_DYN_UINT")   return DPEL_DYN_UINT;   // 4

  if (jsonType == "DPEL_DYN_CHAR")   return DPEL_DYN_CHAR;   // 3

  if (jsonType == "DPEL_DYN_BIT32")  return DPEL_DYN_BIT32;  // 8

  if (jsonType == "DPEL_DYN_BIT64")  return DPEL_DYN_BIT64;  // 51

  if (jsonType == "DPEL_DYN_LONG")   return DPEL_DYN_LONG;   // 55

  if (jsonType == "DPEL_DYN_ULONG")  return DPEL_DYN_ULONG;  // 59

  if (jsonType == "DPEL_DYN_DPID")   return DPEL_DYN_DPID;   // 29

  if (jsonType == "DPEL_DYN_BLOB")   return DPEL_DYN_BLOB;   // 48

  logSevere("Unknown element type: " + jsonType, "TypeManager");
  return -1;
}

// ----------------------------------------------------------------------------
// applyDefaultConfigsToMasterDp - DefaultConfigs auf Master DP anwenden
// ----------------------------------------------------------------------------
// Parameter:
//   typeName: Name des dpTypes
//   parsedData: Komplettes JSON mapping mit dpType.elements inkl. defaultConfigs
// Return:
//   int errorCode: ERR_SUCCESS oder ERR_CONFIG_FAILED
// ----------------------------------------------------------------------------
int applyDefaultConfigsToMasterDp(string typeName, mapping parsedData)
{
  string masterDpName = MASTER_DP_PREFIX + typeName;
  logInfo("Applying defaultConfigs to master DP: " + masterDpName, "TypeManager");

  // Prüfen ob Master DP existiert
  if (!dpExists(masterDpName))
  {
    logWarning("Master DP does not exist: " + masterDpName, "TypeManager");
    return ERR_CONFIG_FAILED;
  }

  // dpType.elements aus parsedData holen
  if (!mappingHasKey(parsedData, "dpType") || !mappingHasKey(parsedData["dpType"], "elements"))
  {
    logWarning("No dpType.elements found in parsedData", "TypeManager");
    return ERR_CONFIG_FAILED;
  }

  dyn_mapping elements = parsedData["dpType"]["elements"];
  int configCount = 0;
  int errorCount = 0;

  // Rekursiv über alle Elements (inkl. children) iterieren
  for (int i = 1; i <= dynlen(elements); i++)
  {
    int rc = applyDefaultConfigsRecursive(masterDpName, elements[i], "", configCount, errorCount);

    if (rc != ERR_SUCCESS && rc != ERR_NO_CONFIGS)
    {
      logWarning("Failed to apply configs for element: " + elements[i]["name"], "TypeManager");
    }
  }

  if (errorCount > 0)
  {
    logWarning("Applied " + configCount + " configs with " + errorCount + " error(s)", "TypeManager");
    return ERR_CONFIG_FAILED;
  }

  logInfo("Successfully applied " + configCount + " defaultConfigs to: " + masterDpName, "TypeManager");
  return ERR_SUCCESS;
}

// ----------------------------------------------------------------------------
// applyDefaultConfigsRecursive - Rekursiv defaultConfigs anwenden
// ----------------------------------------------------------------------------
// Parameter:
//   masterDpName: Name des Master DP
//   element: JSON element mapping
//   parentPath: Pfad zum Parent (z.B. "General" oder "ValueMappings.Voltage")
//   configCount: Referenz zum Config-Zähler (wird inkrementiert)
//   errorCount: Referenz zum Error-Zähler (wird inkrementiert)
// Return:
//   int errorCode: ERR_SUCCESS, ERR_NO_CONFIGS oder ERR_CONFIG_FAILED
// ----------------------------------------------------------------------------
int applyDefaultConfigsRecursive(string masterDpName, mapping element, string parentPath,
                                 int &configCount, int &errorCount)
{
  if (!mappingHasKey(element, "name"))
  {
    logWarning("Element has no name", "TypeManager");
    return ERR_CONFIG_FAILED;
  }

  string elementName = element["name"];
  string fullPath = (parentPath == "") ? elementName : parentPath + "." + elementName;
  string dpe = masterDpName + "." + fullPath;

  logDebug("Processing element: " + fullPath, "TypeManager");

  // DefaultConfigs anwenden falls vorhanden
  if (mappingHasKey(element, "defaultConfigs"))
  {
    mapping defaultConfigs = element["defaultConfigs"];
    dyn_string configNames = mappingKeys(defaultConfigs);

    logDebug("Applying " + dynlen(configNames) + " defaultConfig(s) to: " + dpe, "TypeManager");

    for (int i = 1; i <= dynlen(configNames); i++)
    {
      string configName = configNames[i];
      mapping configData = defaultConfigs[configName];

      int rc = setConfig(dpe, configName, configData);

      if (rc != ERR_SUCCESS)
      {
        logWarning("Failed to set config '" + configName + "' on '" + dpe + "'", "TypeManager");
        errorCount++;
      }
      else
      {
        configCount++;
        logDebug("✓ Applied defaultConfig '" + configName + "' to: " + dpe, "TypeManager");
      }
    }
  }

  // Rekursiv children verarbeiten
  if (mappingHasKey(element, "children"))
  {
    dyn_mapping children = element["children"];

    for (int i = 1; i <= dynlen(children); i++)
    {
      int rc = applyDefaultConfigsRecursive(masterDpName, children[i], fullPath, configCount, errorCount);
      // Fehler werden gesammelt, aber wir brechen nicht ab
    }
  }

  return ERR_SUCCESS;
}
