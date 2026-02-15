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

  // dpType prüfen (REQUIRED)
  if (!mappingHasKey(parsedData, "dpType"))
  {
    logWarning("Missing 'dpType' field");
    return ERR_SCHEMA_VALIDATION;
  }

  mapping dpType = parsedData["dpType"];

  // dpType.name prüfen
  if (!mappingHasKey(dpType, "name"))
  {
    logWarning("Missing 'dpType.name' field");
    return ERR_SCHEMA_VALIDATION;
  }

  string typeName = dpType["name"];

  if (typeName == "")
  {
    logWarning("'dpType.name' cannot be empty");
    return ERR_SCHEMA_VALIDATION;
  }

  // dpType.createMasterDp prüfen
  if (!mappingHasKey(dpType, "createMasterDp"))
  {
    logWarning("Missing 'dpType.createMasterDp' field");
    return ERR_SCHEMA_VALIDATION;
  }

  // dpType.elements prüfen
  if (!mappingHasKey(dpType, "elements"))
  {
    logWarning("Missing 'dpType.elements' field");
    return ERR_SCHEMA_VALIDATION;
  }

  anytype elementsValue = dpType["elements"];

  if (!isDynVar(elementsValue))
  {
    logWarning("'dpType.elements' is not a dynamic array");
    return ERR_SCHEMA_VALIDATION;
  }

  dyn_mapping elements = dpType["elements"];

  if (dynlen(elements) == 0)
  {
    logWarning("'dpType.elements' must contain at least one element");
    return ERR_SCHEMA_VALIDATION;
  }

  // Jedes Element validieren (recursively)
  for (int i = 1; i <= dynlen(elements); i++)
  {
    mapping element = elements[i];
    int rc = _validateElementRecursive(element, "dpType.elements[" + i + "]");

    if (rc != ERR_SUCCESS)
    {
      return rc;
    }
  }

  // instances prüfen (OPTIONAL)
  if (mappingHasKey(parsedData, "instances"))
  {
    anytype instancesValue = parsedData["instances"];

    if (!isDynVar(instancesValue))
    {
      logWarning("'instances' is not a dynamic array");
      return ERR_SCHEMA_VALIDATION;
    }

    dyn_mapping instances = parsedData["instances"];

    // Jede Instance validieren
    for (int i = 1; i <= dynlen(instances); i++)
    {
      mapping instance = instances[i];

      if (!mappingHasKey(instance, "name"))
      {
        logWarning("Instance " + i + " missing 'name' field");
        return ERR_SCHEMA_VALIDATION;
      }
    }
  }

  logDebug("Schema validation passed");
  return ERR_SUCCESS;
}
// ----------------------------------------------------------------------------
/**
 * @brief Validates a single element recursively (including children)
 * @param element Element mapping to validate
 * @param path Context path for error messages
 * @return ERR_SUCCESS oder ERR_SCHEMA_VALIDATION
 */
int _validateElementRecursive(mapping element, string path)
{
  // Check required fields: name and type
  if (!mappingHasKey(element, "name"))
  {
    logWarning(path + " missing 'name' field");
    return ERR_SCHEMA_VALIDATION;
  }

  if (!mappingHasKey(element, "type"))
  {
    logWarning(path + " missing 'type' field");
    return ERR_SCHEMA_VALIDATION;
  }

  string elementType = element["type"];
  bool hasChildren = mappingHasKey(element, "children");

  // VALIDATION RULE: DPEL_STRUCT MUST have children
  if (elementType == "DPEL_STRUCT")
  {
    if (!hasChildren)
    {
      logWarning(path + " (" + elementType + ") must have 'children' array");
      return ERR_SCHEMA_VALIDATION;
    }

    dyn_mapping children = element["children"];

    if (dynlen(children) == 0)
    {
      logWarning(path + " (" + elementType + ") 'children' must not be empty");
      return ERR_SCHEMA_VALIDATION;
    }

    // Recursively validate all children
    for (int i = 1; i <= dynlen(children); i++)
    {
      mapping child = children[i];
      string childPath = path + ".children[" + i + "]";
      int rc = _validateElementRecursive(child, childPath);

      if (rc != ERR_SUCCESS)
      {
        return rc;
      }
    }
  }
  // VALIDATION RULE: Non-DPEL_STRUCT MUST NOT have children
  else
  {
    if (hasChildren)
    {
      logWarning(path + " (" + elementType + ") must not have 'children' (only DPEL_STRUCT can have children)");
      return ERR_SCHEMA_VALIDATION;
    }
  }

  return ERR_SUCCESS;
}