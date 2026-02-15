// $License: NOLICENSE
/** Unit Tests for the library: scripts/libs/json-dp-handler/parser/DataExtractor.ctl

  @file test_Unit_DataExtractor.ctl
  @test Unit tests for DataExtractor - extractImportData() mit Mock-Daten
  @copyright $copyright
  @author Richard
 */

//-----------------------------------------------------------------------------
// Libraries used (#uses)
#uses "json-dp-handler/parser/DataExtractor"
#uses "json-dp-handler/utils/Constants"
#uses "json-dp-handler/types/ImportData"
#uses "json-dp-handler/types/InstanceData"
#uses "json-dp-handler/types/DpTypeDefinition"
#uses "classes/oaTest/OaTest"

//-----------------------------------------------------------------------------
/** Unit Tests für DataExtractor.ctl - Nur Mock-Daten (keine File I/O)

  Neues Schema: 1 JSON = 1 dpType + N instances
*/
class TstUnitDataExtractor : OaTest
{
  //---------------------------------------------------------------------------
  /**
    @test Unit - extractImportData - dpType ohne Instances
   */
  public int testUnit_ExtractImportData_DpTypeOnly_ExtractsDpTypeDefinition()
  {
    mapping parsedData;
    ImportData importData;

    // Test-Daten: dpType ohne instances
    parsedData["version"] = "1.0";

    mapping dpType;
    dpType["name"] = "TestType";
    dpType["createMasterDp"] = false;

    // Flat elements (non-DPEL_STRUCT) - keine children
    dyn_mapping elements;
    dynAppend(elements, makeMapping("name", "Value", "type", "DPEL_FLOAT"));
    dynAppend(elements, makeMapping("name", "Status", "type", "DPEL_INT"));
    dpType["elements"] = elements;

    parsedData["dpType"] = dpType;

    // Funktion testen
    int rc = extractImportData(parsedData, importData);

    // Assertions
    this.assertEqual(rc, ERR_SUCCESS, "extractImportData sollte ERR_SUCCESS zurückgeben");
    this.assertEqual(importData.dpType.typeName, "TestType", "dpType Name sollte TestType sein");
    this.assertEqual(dynlen(importData.dpType.elements), 2, "Sollte 2 Elemente haben");
    this.assertEqual(importData.dpType.elements[1], "Value", "Erstes Element sollte Value sein");
    this.assertEqual(importData.dpType.elements[2], "Status", "Zweites Element sollte Status sein");
    this.assertEqual(importData.instanceCount, 0, "Sollte 0 Instances haben");

    return 0;
  }

  //---------------------------------------------------------------------------
  /**
    @test Unit - extractImportData - dpType mit Instances
   */
  public int testUnit_ExtractImportData_DpTypeWithInstances_ExtractsBoth()
  {
    mapping parsedData;
    ImportData importData;

    // Test-Daten: dpType + 2 instances
    parsedData["version"] = "1.0";

    mapping dpType;
    dpType["name"] = "Motor";
    dpType["createMasterDp"] = true;

    dyn_mapping elements;
    dynAppend(elements, makeMapping("name", "Speed", "type", "DPEL_FLOAT"));
    dynAppend(elements, makeMapping("name", "Running", "type", "DPEL_BOOL"));
    dpType["elements"] = elements;

    parsedData["dpType"] = dpType;

    // Instances
    dyn_mapping instances;
    dynAppend(instances, makeMapping("name", "Motor001"));
    dynAppend(instances, makeMapping("name", "Motor002"));
    parsedData["instances"] = instances;

    // Funktion testen
    int rc = extractImportData(parsedData, importData);

    // Assertions
    this.assertEqual(rc, ERR_SUCCESS, "extractImportData sollte ERR_SUCCESS zurückgeben");
    this.assertEqual(importData.dpType.typeName, "Motor", "dpType Name sollte Motor sein");
    this.assertEqual(importData.dpType.createMasterDp, true, "createMasterDp sollte true sein");
    this.assertEqual(importData.dpType.masterDpName, "_mp_Motor", "masterDpName sollte _mp_Motor sein (auto-generated)");
    this.assertEqual(importData.instanceCount, 2, "Sollte 2 Instances haben");

    InstanceData inst1 = importData.instances[1];
    InstanceData inst2 = importData.instances[2];

    this.assertEqual(inst1.name, "Motor001", "Erste Instance sollte Motor001 sein");
    this.assertEqual(inst2.name, "Motor002", "Zweite Instance sollte Motor002 sein");

    return 0;
  }

  //---------------------------------------------------------------------------
  /**
    @test Unit - extractImportData - dpType fehlt (Schema-Fehler)
   */
  public int testUnit_ExtractImportData_MissingDpType_ReturnsSchemaError()
  {
    mapping parsedData;
    ImportData importData;

    // Test-Daten ohne dpType
    parsedData["version"] = "1.0";
    parsedData["instances"] = makeDynMapping();

    // Funktion testen
    int rc = extractImportData(parsedData, importData);

    // Assertions
    this.assertEqual(rc, ERR_SCHEMA_VALIDATION, "Sollte ERR_SCHEMA_VALIDATION zurückgeben");

    return 0;
  }

  //---------------------------------------------------------------------------
  /**
    @test Unit - extractImportData - dpType.name fehlt
   */
  public int testUnit_ExtractImportData_MissingDpTypeName_ReturnsSchemaError()
  {
    mapping parsedData;
    ImportData importData;

    // Test-Daten: dpType ohne name
    parsedData["version"] = "1.0";

    mapping dpType;
    dpType["createMasterDp"] = false;
    dpType["elements"] = makeDynMapping();

    parsedData["dpType"] = dpType;

    // Funktion testen
    int rc = extractImportData(parsedData, importData);

    // Assertions
    this.assertEqual(rc, ERR_SCHEMA_VALIDATION, "Sollte ERR_SCHEMA_VALIDATION zurückgeben");

    return 0;
  }

  //---------------------------------------------------------------------------
  /**
    @test Unit - extractImportData - Element Types korrekt gemappt
   */
  public int testUnit_ExtractImportData_ElementTypes_MapsCorrectly()
  {
    mapping parsedData;
    ImportData importData;

    // Test-Daten: dpType mit verschiedenen Element-Typen
    parsedData["version"] = "1.0";

    mapping dpType;
    dpType["name"] = "ComplexType";
    dpType["createMasterDp"] = false;

    dyn_mapping elements;
    dynAppend(elements, makeMapping("name", "IntVal", "type", "DPEL_INT"));
    dynAppend(elements, makeMapping("name", "FloatVal", "type", "DPEL_FLOAT"));
    dynAppend(elements, makeMapping("name", "BoolVal", "type", "DPEL_BOOL"));
    dynAppend(elements, makeMapping("name", "StringVal", "type", "DPEL_STRING"));
    dpType["elements"] = elements;

    parsedData["dpType"] = dpType;

    // Funktion testen
    int rc = extractImportData(parsedData, importData);

    // Assertions
    this.assertEqual(rc, ERR_SUCCESS, "extractImportData sollte ERR_SUCCESS zurückgeben");
    this.assertEqual(dynlen(importData.dpType.elementTypes), 4, "Sollte 4 Element-Types haben");
    this.assertEqual(importData.dpType.elementTypes[1], DPEL_INT, "Erster Type sollte DPEL_INT sein");
    this.assertEqual(importData.dpType.elementTypes[2], DPEL_FLOAT, "Zweiter Type sollte DPEL_FLOAT sein");
    this.assertEqual(importData.dpType.elementTypes[3], DPEL_BOOL, "Dritter Type sollte DPEL_BOOL sein");
    this.assertEqual(importData.dpType.elementTypes[4], DPEL_STRING, "Vierter Type sollte DPEL_STRING sein");

    return 0;
  }

  //---------------------------------------------------------------------------
  /**
    @test Unit - extractImportData - Instance mit Configs
   */
  public int testUnit_ExtractImportData_InstanceWithConfigs_ExtractsConfigs()
  {
    mapping parsedData;
    ImportData importData;

    // Test-Daten: dpType + instance mit configs (delta pattern)
    parsedData["version"] = "1.0";

    mapping dpType;
    dpType["name"] = "Sensor";
    dpType["createMasterDp"] = false;
    dpType["elements"] = makeDynMapping(
                           makeMapping("name", "Value", "type", "DPEL_FLOAT")
                         );

    parsedData["dpType"] = dpType;

    // Instance mit delta configs (only differences from master DP)
    mapping configs;
    configs["Value._archive"] = makeMapping("_archive", makeMapping("_type", 1));

    dyn_mapping instances;
    dynAppend(instances, makeMapping("name", "Sensor001", "configs", configs));
    parsedData["instances"] = instances;

    // Funktion testen
    int rc = extractImportData(parsedData, importData);

    // Assertions
    this.assertEqual(rc, ERR_SUCCESS, "extractImportData sollte ERR_SUCCESS zurückgeben");
    this.assertEqual(importData.instanceCount, 1, "Sollte 1 Instance haben");

    InstanceData inst = importData.instances[1];
    this.assertEqual(inst.name, "Sensor001", "Instance Name sollte Sensor001 sein");
    this.assertTrue(mappingHasKey(inst.configs, "Value._archive"), "configs sollte Value._archive key haben");

    return 0;
  }

  //---------------------------------------------------------------------------
  /**
    @test Unit - extractImportData - Hierarchische Struktur mit children
   */
  public int testUnit_ExtractImportData_HierarchicalStructure_FlattensCorrectly()
  {
    mapping parsedData;
    ImportData importData;

    // Test-Daten: Hierarchische Struktur mit children
    parsedData["version"] = "1.0";

    mapping dpType;
    dpType["name"] = "TestType";
    dpType["createMasterDp"] = true;

    // DPEL_STRUCT mit children
    mapping structElem = makeMapping("name", "General", "type", "DPEL_STRUCT");
    structElem["children"] = makeDynMapping(
                               makeMapping("name", "ProductFamily", "type", "DPEL_STRING"),
                               makeMapping("name", "SwitchgearType", "type", "DPEL_STRING")
                             );

    dpType["elements"] = makeDynMapping(structElem);
    parsedData["dpType"] = dpType;

    // Funktion testen
    int rc = extractImportData(parsedData, importData);

    // Assertions
    this.assertEqual(rc, ERR_SUCCESS, "extractImportData sollte ERR_SUCCESS zurückgeben");
    this.assertEqual(importData.dpType.masterDpName, "_mp_TestType", "masterDpName sollte auto-generated sein");

    // Should have 3 flattened elements: General, General.ProductFamily, General.SwitchgearType
    this.assertEqual(dynlen(importData.dpType.elements), 3, "Sollte 3 flattened elements haben");
    this.assertEqual(importData.dpType.elements[1], "General", "Erstes Element sollte General sein");
    this.assertEqual(importData.dpType.elements[2], "General.ProductFamily", "Zweites Element sollte General.ProductFamily sein");
    this.assertEqual(importData.dpType.elements[3], "General.SwitchgearType", "Drittes Element sollte General.SwitchgearType sein");

    // Check types
    this.assertEqual(importData.dpType.elementTypes[1], DPEL_STRUCT, "General sollte DPEL_STRUCT sein");
    this.assertEqual(importData.dpType.elementTypes[2], DPEL_STRING, "General.ProductFamily sollte DPEL_STRING sein");
    this.assertEqual(importData.dpType.elementTypes[3], DPEL_STRING, "General.SwitchgearType sollte DPEL_STRING sein");

    return 0;
  }

  //---------------------------------------------------------------------------
  /**
    @test Unit - extractImportData - Nested DPEL_STRUCT (3 Ebenen)
   */
  public int testUnit_ExtractImportData_NestedStructure_FlattensCorrectly()
  {
    mapping parsedData;
    ImportData importData;

    // Test-Daten: 3-level nested structure
    parsedData["version"] = "1.0";

    mapping dpType;
    dpType["name"] = "ComplexType";
    dpType["createMasterDp"] = false;

    // Level 3: DPEL_STRUCT with DPEL_FLOAT children
    mapping level3 = makeMapping("name", "Voltage", "type", "DPEL_STRUCT");
    level3["children"] = makeDynMapping(
                           makeMapping("name", "L1", "type", "DPEL_FLOAT"),
                           makeMapping("name", "L2", "type", "DPEL_FLOAT")
                         );

    // Level 2: DPEL_STRUCT with DPEL_STRUCT child
    mapping level2 = makeMapping("name", "ValueMappings", "type", "DPEL_STRUCT");
    level2["children"] = makeDynMapping(level3);

    dpType["elements"] = makeDynMapping(level2);
    parsedData["dpType"] = dpType;

    // Funktion testen
    int rc = extractImportData(parsedData, importData);

    // Assertions
    this.assertEqual(rc, ERR_SUCCESS, "extractImportData sollte ERR_SUCCESS zurückgeben");

    // Should have 4 flattened elements: ValueMappings, ValueMappings.Voltage, ValueMappings.Voltage.L1, ValueMappings.Voltage.L2
    this.assertEqual(dynlen(importData.dpType.elements), 4, "Sollte 4 flattened elements haben");
    this.assertEqual(importData.dpType.elements[1], "ValueMappings", "Element 1 sollte ValueMappings sein");
    this.assertEqual(importData.dpType.elements[2], "ValueMappings.Voltage", "Element 2 sollte ValueMappings.Voltage sein");
    this.assertEqual(importData.dpType.elements[3], "ValueMappings.Voltage.L1", "Element 3 sollte ValueMappings.Voltage.L1 sein");
    this.assertEqual(importData.dpType.elements[4], "ValueMappings.Voltage.L2", "Element 4 sollte ValueMappings.Voltage.L2 sein");

    // Check types
    this.assertEqual(importData.dpType.elementTypes[1], DPEL_STRUCT, "ValueMappings sollte DPEL_STRUCT sein");
    this.assertEqual(importData.dpType.elementTypes[2], DPEL_STRUCT, "ValueMappings.Voltage sollte DPEL_STRUCT sein");
    this.assertEqual(importData.dpType.elementTypes[3], DPEL_FLOAT, "ValueMappings.Voltage.L1 sollte DPEL_FLOAT sein");
    this.assertEqual(importData.dpType.elementTypes[4], DPEL_FLOAT, "ValueMappings.Voltage.L2 sollte DPEL_FLOAT sein");

    return 0;
  }

  //---------------------------------------------------------------------------
  /**
    @brief Setup vor JEDEM Testfall
   */
  public int beforeTc(const string &testCaseId)
  {
    log("beforeTc", testCaseId);
    return 0;
  }

  //---------------------------------------------------------------------------
  /**
    @brief Cleanup nach JEDEM Testfall
   */
  public int afterTc(const string &testCaseId)
  {
    log("afterTc", testCaseId);
    return 0;
  }

};

//-----------------------------------------------------------------------------
void main(...)
{
  va_list list;
  int count = va_start(list);
  TstUnitDataExtractor test;
  test.cla.readArguments(list, count);
  va_end(list);

  test.startAll();
}
