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

  jsonFile = "data/import/example4-complex-hierarchy.json";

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

  logInfo("Extracted dpType '" + importData.dpType.typeName + "' with " +
          importData.instanceCount + " instances", "JSONImporter");

  // -------------------------------------------------------------------------
  // Phase 3: dpType erstellen
  // -------------------------------------------------------------------------
  logInfo("Phase 3: Creating dpType '" + importData.dpType.typeName + "'", "JSONImporter");

  result = createDpTypeFromDefinition(importData.dpType);

  if (result != ERR_SUCCESS && result != ERR_TYPE_EXISTS)
  {
    logWarning("Failed to create dpType '" + importData.dpType.typeName + "'", "JSONImporter");
    return result;
  }

  if (result == ERR_TYPE_EXISTS)
  {
    logWarning("dpType '" + importData.dpType.typeName + "' already exists", "JSONImporter");
  }
  else
  {
    logInfo("dpType '" + importData.dpType.typeName + "' created successfully", "JSONImporter");
  }

  // -------------------------------------------------------------------------
  // Phase 4: Master DP erstellen (falls gewünscht)
  // -------------------------------------------------------------------------
  if (importData.dpType.createMasterDp)
  {
    logInfo("Phase 4: Creating Master DP for '" + importData.dpType.typeName + "'", "JSONImporter");

    result = createMasterDatapoint(importData.dpType.typeName);

    if (result != ERR_SUCCESS && result != ERR_DP_EXISTS)
    {
      logWarning("Failed to create Master DP for '" + importData.dpType.typeName + "'", "JSONImporter");
      return result;
    }

    if (result == ERR_DP_EXISTS)
    {
      logWarning("Master DP '" + importData.dpType.masterDpName + "' already exists", "JSONImporter");
    }
    else
    {
      logInfo("Master DP '" + importData.dpType.masterDpName + "' created successfully", "JSONImporter");
    }

    // -----------------------------------------------------------------------
    // Phase 4.5: DefaultConfigs auf Master DP anwenden
    // -----------------------------------------------------------------------
    logInfo("Phase 4.5: Applying defaultConfigs to Master DP", "JSONImporter");

    result = applyDefaultConfigsToMasterDp(importData.dpType.typeName, parsedData);

    if (result != ERR_SUCCESS)
    {
      logWarning("Failed to apply defaultConfigs to Master DP", "JSONImporter");
      // Wir brechen nicht ab, da dies nicht kritisch ist
    }
    else
    {
      logInfo("DefaultConfigs applied successfully to Master DP", "JSONImporter");
    }
  }
  else
  {
    logInfo("Phase 4: Skipping Master DP creation (createMasterDp = false)", "JSONImporter");
  }

  // -------------------------------------------------------------------------
  // Phase 5: Instances erstellen
  // -------------------------------------------------------------------------
  logInfo("Phase 5: Creating " + importData.instanceCount + " instances", "JSONImporter");

  // TODO: Implement instance creation
  // for (int i = 1; i <= importData.instanceCount; i++)
  // {
  //   InstanceData instance = importData.instances[i];
  //   result = createInstance(importData.dpType.typeName, instance);
  // }

  // -------------------------------------------------------------------------
  // Phase 6: Abschluss
  // -------------------------------------------------------------------------
  logInfo("Import completed successfully", "JSONImporter");

  return ERR_SUCCESS;
}
