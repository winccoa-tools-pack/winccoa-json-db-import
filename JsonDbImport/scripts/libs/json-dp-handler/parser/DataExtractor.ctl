// ============================================================================
// DataExtractor.ctl - Data Extraction Layer
// ============================================================================
// Layer: Parser Layer (Data Extraction)
// Beschreibung: Extrahiert typsichere Strukturen aus JSON mapping
//               Konvertiert JSON → ImportData/DpTypeDefinition/InstanceData
// ============================================================================

#uses "json-dp-handler/utils/Constants"
#uses "json-dp-handler/utils/Logger"
#uses "json-dp-handler/types/ImportData"
#uses "json-dp-handler/types/InstanceData"
#uses "json-dp-handler/types/DpTypeDefinition"

// ============================================================================
// PUBLIC FUNCTIONS
// ============================================================================

// ----------------------------------------------------------------------------
// extractImportData - Extrahiert alle Daten aus JSON mapping
// ----------------------------------------------------------------------------
// Parameter:
//   parsedData: Validiertes JSON mapping (nach parseJSON und validateJSONSchema)
//   &importData: Output - ImportData struct mit dpType + instances
// Return:
//   int: ERR_SUCCESS oder Error-Code
// ----------------------------------------------------------------------------
int extractImportData(mapping parsedData, ImportData &importData)
{
  logInfo("Extracting import data from JSON", "DataExtractor");

  // dpType extrahieren
  if (!mappingHasKey(parsedData, "dpType"))
  {
    logWarning("Missing 'dpType' in JSON", "DataExtractor");
    return ERR_SCHEMA_VALIDATION;
  }

  mapping dpTypeMapping = parsedData["dpType"];
  DpTypeDefinition typeDef;

  int rc = _buildTypeDefinition(dpTypeMapping, typeDef);

  if (rc != ERR_SUCCESS)
  {
    logWarning("Failed to build dpType definition", "DataExtractor");
    return rc;
  }

  importData.dpType = typeDef;

  // Instances extrahieren (optional)
  importData.instances = makeDynAnytype();
  importData.instanceCount = 0;

  if (mappingHasKey(parsedData, "instances"))
  {
    dyn_mapping instancesArray = parsedData["instances"];

    for (int i = 1; i <= dynlen(instancesArray); i++)
    {
      mapping instanceMapping = instancesArray[i];
      InstanceData instance;

      rc = _buildInstanceData(instanceMapping, instance);

      if (rc == ERR_SUCCESS)
      {
        dynAppend(importData.instances, instance);
        importData.instanceCount++;
      }
      else
      {
        logWarning("Failed to build instance " + i, "DataExtractor");
      }
    }
  }

  logInfo("Extracted dpType '" + typeDef.typeName + "' with " +
          importData.instanceCount + " instances", "DataExtractor");

  return ERR_SUCCESS;
}

// ============================================================================
// PRIVATE FUNCTIONS
// ============================================================================

// ----------------------------------------------------------------------------
// _buildTypeDefinition - Baut DpTypeDefinition aus JSON dpType mapping
// ----------------------------------------------------------------------------
// Parameter:
//   dpTypeMapping: JSON dpType object
//   &typeDef: Output - DpTypeDefinition struct
// Return:
//   int: ERR_SUCCESS oder Error-Code
// ----------------------------------------------------------------------------
int _buildTypeDefinition(mapping dpTypeMapping, DpTypeDefinition &typeDef)
{
  // Name extrahieren (REQUIRED)
  if (!mappingHasKey(dpTypeMapping, "name"))
  {
    logWarning("Missing 'name' in dpType", "DataExtractor");
    return ERR_SCHEMA_VALIDATION;
  }

  typeDef.typeName = dpTypeMapping["name"];

  // createMasterDp extrahieren (REQUIRED)
  if (!mappingHasKey(dpTypeMapping, "createMasterDp"))
  {
    logWarning("Missing 'createMasterDp' in dpType", "DataExtractor");
    return ERR_SCHEMA_VALIDATION;
  }

  typeDef.createMasterDp = dpTypeMapping["createMasterDp"];

  // masterDpName auto-generate as _mp_<typeName>
  typeDef.masterDpName = "_mp_" + typeDef.typeName;

  // Description not used (set in _common config instead)
  typeDef.description = "";

  // Elements extrahieren (REQUIRED)
  if (!mappingHasKey(dpTypeMapping, "elements"))
  {
    logWarning("Missing 'elements' in dpType", "DataExtractor");
    return ERR_SCHEMA_VALIDATION;
  }

  dyn_mapping elements = dpTypeMapping["elements"];

  typeDef.elements = makeDynString();
  typeDef.elementTypes = makeDynInt();

  // Recursively extract all elements (hierarchical structure with children)
  for (int i = 1; i <= dynlen(elements); i++)
  {
    mapping element = elements[i];
    _extractElementsRecursive(element, "", typeDef.elements, typeDef.elementTypes);
  }

  logDebug("Built dpType: " + typeDef.typeName + " with " +
           dynlen(typeDef.elements) + " elements", "DataExtractor");

  return ERR_SUCCESS;
}

// ----------------------------------------------------------------------------
// _buildInstanceData - Baut InstanceData aus JSON instance mapping
// ----------------------------------------------------------------------------
// Parameter:
//   instanceMapping: JSON instance object
//   &instance: Output - InstanceData struct
// Return:
//   int: ERR_SUCCESS oder Error-Code
// ----------------------------------------------------------------------------
int _buildInstanceData(mapping instanceMapping, InstanceData &instance)
{
  // Name extrahieren (REQUIRED)
  if (!mappingHasKey(instanceMapping, "name"))
  {
    logWarning("Missing 'name' in instance", "DataExtractor");
    return ERR_SCHEMA_VALIDATION;
  }

  instance.name = instanceMapping["name"];

  // Description not used (set in _common config instead)
  instance.description = "";

  // Configs extrahieren (OPTIONAL)
  if (mappingHasKey(instanceMapping, "configs"))
  {
    instance.configs = instanceMapping["configs"];
  }
  else
  {
    instance.configs.clear();
  }

  logDebug("Built instance: " + instance.name, "DataExtractor");

  return ERR_SUCCESS;
}

// ----------------------------------------------------------------------------
// _extractElementsRecursive - Recursively extracts elements from hierarchical structure
// ----------------------------------------------------------------------------
// Parameter:
//   element: JSON element mapping
//   parentPath: Parent path prefix (e.g. "ValueMappings.Voltage")
//   elements: Output - flattened element names array (e.g. "ValueMappings.Voltage.L1")
//   elementTypes: Output - corresponding element types array
// Return:
//   void
// ----------------------------------------------------------------------------
void _extractElementsRecursive(mapping element, string parentPath,
                               dyn_string &elements, dyn_int &elementTypes)
{
  if (!mappingHasKey(element, "name") || !mappingHasKey(element, "type"))
  {
    logWarning("Element missing name or type", "DataExtractor");
    return;
  }

  string elementName = element["name"];
  string elementTypeStr = element["type"];
  int elementType = _mapNodeTypeToElementType(elementTypeStr);

  if (elementType == 0)
  {
    logWarning("Unknown element type: " + elementTypeStr, "DataExtractor");
    return;
  }

  // Build full path (e.g. "ValueMappings.Voltage.L1")
  string fullPath = (parentPath == "") ? elementName : parentPath + "." + elementName;

  // Add this element to output arrays
  dynAppend(elements, fullPath);
  dynAppend(elementTypes, elementType);

  // If DPEL_STRUCT, recursively process children
  if (elementType == DPEL_STRUCT && mappingHasKey(element, "children"))
  {
    dyn_mapping children = element["children"];

    for (int i = 1; i <= dynlen(children); i++)
    {
      mapping child = children[i];
      _extractElementsRecursive(child, fullPath, elements, elementTypes);
    }
  }
}

// ----------------------------------------------------------------------------
// _mapNodeTypeToElementType - Konvertiert nodeType String zu dpElementType int
// ----------------------------------------------------------------------------
// Parameter:
//   nodeType: nodeType String (z.B. "DPEL_INT", "DPEL_FLOAT")
// Return:
//   int: dpElementType constant oder 0 bei unbekanntem Type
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

  logWarning("Unknown nodeType: " + nodeType, "DataExtractor");
  return 0;
}
