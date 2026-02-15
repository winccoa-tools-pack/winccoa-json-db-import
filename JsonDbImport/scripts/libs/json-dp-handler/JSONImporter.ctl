// ============================================================================
// JSONImporter.ctl - Haupteinstiegspunkt für JSON Import
// ============================================================================
// Layer: Orchestration Layer
// Beschreibung: Koordiniert alle Layer und führt den Import durch
// ============================================================================

#uses "json-dp-handler/utils/Constants"
#uses "json-dp-handler/utils/Logger"
#uses "json-dp-handler/parser/JSONParser"
#uses "json-dp-handler/parser/DataExtractor"
#uses "json-dp-handler/dptype/TypeCreator"
#uses "json-dp-handler/instance/DpInstanceCreator"
#uses "json-dp-handler/config/ConfigManager"
#uses "json-dp-handler/types/ImportData"
#uses "json-dp-handler/types/NodeData"
#uses "json-dp-handler/types/DpTypeDefinition"

// ============================================================================
// MAIN FUNCTION
// ============================================================================

void main()
{
  string jsonFile;
  int result;

  jsonFile = "data/import/example1-simple-hierarchy.json";

  logInfo("Starting JSON import from: " + jsonFile, "JSONImporter");

  result = importJSON(jsonFile);

  if (result == ERR_SUCCESS)
  {
    DebugN("Import successful!");
  }
  else
  {
    DebugN("Import failed with error code: " + result);
  }
}

// ----------------------------------------------------------------------------
// importJSON - Hauptfunktion für JSON Import
// ----------------------------------------------------------------------------
// Parameter:
//   filePath: Pfad zur JSON-Datei (absolut oder relativ)
// Return:
//   int: ERR_SUCCESS oder Error-Code bei Fehler
// ----------------------------------------------------------------------------
int importJSON(string filePath)
{
  int result;
  string jsonContent;
  anytype parsedData;
  ImportData importData;

  logInfo("=== JSON Import Started ===", "JSONImporter");

  // -------------------------------------------------------------------------
  // Phase 1: JSON einlesen und parsen
  // -------------------------------------------------------------------------
  logInfo("Phase 1: Reading and parsing JSON file", "JSONImporter");

  result = readJSONFile(filePath, jsonContent);

  if (result != ERR_SUCCESS)
  {
    logWarning("Failed to read JSON file: " + filePath, "JSONImporter");
    return result;
  }

  result = parseJSON(jsonContent, parsedData);

  if (result != ERR_SUCCESS)
  {
    logWarning("Failed to parse JSON", "JSONImporter");
    return result;
  }

  result = validateJSONSchema(parsedData);

  if (result != ERR_SUCCESS)
  {
    logWarning("Schema validation failed", "JSONImporter");
    return result;
  }

  logInfo("JSON parsed and validated successfully", "JSONImporter");

  // -------------------------------------------------------------------------
  // Phase 2: Daten aus JSON extrahieren
  // -------------------------------------------------------------------------
  logInfo("Phase 2: Extracting data from JSON", "JSONImporter");

  result = extractImportData(parsedData, importData);

  if (result != ERR_SUCCESS)
  {
    logWarning("Failed to extract import data", "JSONImporter");
    return result;
  }

  logInfo("Extracted " + importData.nodeCount + " nodes and " +
          importData.typeCount + " dpType definitions", "JSONImporter");

  // -------------------------------------------------------------------------
  // Phase 3: dpTypes erstellen
  // -------------------------------------------------------------------------
  logInfo("Phase 3: Creating dpTypes", "JSONImporter");

  result = createAllDpTypes(importData.dpTypes);

  if (result != ERR_SUCCESS)
  {
    logWarning("Failed to create dpTypes", "JSONImporter");
    return result;
  }

  // -------------------------------------------------------------------------
  // Phase 4: Master DPs erstellen
  // -------------------------------------------------------------------------
  logInfo("Phase 4: Creating Master DPs", "JSONImporter");

  //result = createAllMasterDps(importData.dpTypes);

  if (result != ERR_SUCCESS)
  {
    logWarning("Failed to create Master DPs", "JSONImporter");
    return result;
  }

  // -------------------------------------------------------------------------
  // Phase 5: Node-Hierarchie erstellen
  // -------------------------------------------------------------------------
  logInfo("Phase 5: Creating node hierarchy", "JSONImporter");

  //result = createNodeHierarchy(importData.nodes);

  if (result != ERR_SUCCESS)
  {
    logWarning("Failed to create node hierarchy", "JSONImporter");
    return result;
  }

  // -------------------------------------------------------------------------
  // Phase 6: Abschluss
  // -------------------------------------------------------------------------
  logInfo("Import completed successfully", "JSONImporter");

  return ERR_SUCCESS;
}

// ============================================================================
// HELPER FUNCTIONS - dpType Management
// ============================================================================

// ----------------------------------------------------------------------------
// createAllDpTypes - Erstelle alle dpTypes aus ImportData
// ----------------------------------------------------------------------------
// Parameter:
//   dpTypes: dyn_anytype mit DpTypeDefinition Objekten
// Return:
//   int: ERR_SUCCESS oder Error-Code
// ----------------------------------------------------------------------------
int createAllDpTypes(dyn_anytype dpTypes)
{
  int totalCount = dynlen(dpTypes);
  int createdCount = 0;
  int existsCount = 0;
  int failedCount = 0;

  logInfo("Creating " + totalCount + " dpTypes...", "JSONImporter");

  for (int i = 1; i <= totalCount; i++)
  {
    DpTypeDefinition typeDef = dpTypes[i];
    int result = createDpTypeFromDefinition(typeDef);

    if (result == ERR_SUCCESS)
    {
      createdCount++;
      logInfo("Created dpType: " + typeDef.typeName, "JSONImporter");
    }
    else if (result == ERR_TYPE_EXISTS)
    {
      existsCount++;
      logWarning("dpType already exists: " + typeDef.typeName, "JSONImporter");
    }
    else
    {
      failedCount++;
      logWarning("Failed to create dpType: " + typeDef.typeName +
                 " - Error: " + result, "JSONImporter");
      return result; // Critical error - abort
    }
  }

  logInfo("dpType creation complete: " + createdCount + " created, " +
          existsCount + " already existed, " +
          failedCount + " failed", "JSONImporter");

  return ERR_SUCCESS;
}