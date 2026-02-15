// Test script for hierarchical element structure
#uses "json-dp-handler/parser/JSONParser"
#uses "json-dp-handler/parser/DataExtractor"
#uses "json-dp-handler/utils/Logger"

main()
{
  string filePath = getPath(SCRIPTS_REL_PATH, "../data/import/example4-switchgear-complex.json");

  DebugN("Testing hierarchical structure with:", filePath);

  // Read JSON
  string jsonContent;
  int rc = readJSONFile(filePath, jsonContent);

  if (rc != ERR_SUCCESS)
  {
    DebugN("ERROR: Failed to read file:", rc);
    return;
  }

  DebugN("✓ File read successfully");

  // Parse JSON
  mapping parsedData;
  rc = parseJSON(jsonContent, parsedData);

  if (rc != ERR_SUCCESS)
  {
    DebugN("ERROR: Failed to parse JSON:", rc);
    return;
  }

  DebugN("✓ JSON parsed successfully");

  // Validate schema (includes children validation)
  rc = validateJSONSchema(parsedData);

  if (rc != ERR_SUCCESS)
  {
    DebugN("ERROR: Schema validation failed:", rc);
    return;
  }

  DebugN("✓ Schema validation passed (including children structure)");

  // Extract data (recursive element extraction)
  ImportData importData;
  rc = extractImportData(parsedData, importData);

  if (rc != ERR_SUCCESS)
  {
    DebugN("ERROR: Data extraction failed:", rc);
    return;
  }

  DebugN("✓ Data extracted successfully");
  DebugN("");
  DebugN("=== EXTRACTED DATA ===");
  DebugN("dpType Name:", importData.dpType.typeName);
  DebugN("Create Master DP:", importData.dpType.createMasterDp);
  DebugN("Master DP Name:", importData.dpType.masterDpName);
  DebugN("Element Count:", dynlen(importData.dpType.elements));
  DebugN("");
  DebugN("=== ELEMENTS (Flattened Hierarchy) ===");

  for (int i = 1; i <= dynlen(importData.dpType.elements); i++)
  {
    DebugN(i + ": " + importData.dpType.elements[i] + " -> " + importData.dpType.elementTypes[i]);
  }

  DebugN("");
  DebugN("=== INSTANCES ===");
  DebugN("Instance Count:", importData.instanceCount);

  for (int i = 1; i <= importData.instanceCount; i++)
  {
    InstanceData inst = importData.instances[i];
    DebugN("");
    DebugN("Instance " + i + ": " + inst.name);

    if (mappinglen(inst.configs) > 0)
    {
      DebugN("  Configs:");
      dyn_string configKeys = mappingKeys(inst.configs);

      for (int j = 1; j <= dynlen(configKeys); j++)
      {
        string key = configKeys[j];
        mapping configMap = inst.configs[key];
        DebugN("    " + key + ": " + configMap);
      }
    }
    else
    {
      DebugN("  No configs (uses master DP defaults)");
    }
  }

  DebugN("");
  DebugN("=== TEST COMPLETED SUCCESSFULLY ===");
}
