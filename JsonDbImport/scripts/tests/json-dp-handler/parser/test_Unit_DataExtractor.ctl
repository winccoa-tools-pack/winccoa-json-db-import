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
#uses "json-dp-handler/types/NodeData"
#uses "json-dp-handler/types/DpTypeDefinition"
#uses "classes/oaTest/OaTest"

//-----------------------------------------------------------------------------
/** Unit Tests für DataExtractor.ctl - Nur Mock-Daten (keine File I/O)
*/
class TstUnitDataExtractor : OaTest
{
  //---------------------------------------------------------------------------
  /**
    @test Unit - extractImportData - Einfache Node-Hierarchie extrahieren
   */
  public int testUnit_ExtractImportData_SimpleHierarchy_ExtractsBothNodes()
  {
    mapping parsedData;
    ImportData importData;

    // Test-Daten: Einfache Hierarchie mit 2 Nodes
    parsedData["version"] = "1.0";
    parsedData["metadata"] = makeMapping("createMasterDp", false);

    dyn_mapping nodes;

    // Root Node
    mapping rootNode;
    rootNode["name"] = "RootNode";
    rootNode["nodeType"] = "DPEL_STRUCT";
    rootNode["children"] = makeDynMapping();

    // Child Node
    mapping childNode;
    childNode["name"] = "ChildNode";
    childNode["nodeType"] = "DPEL_INT";

    dynAppend(rootNode["children"], childNode);
    dynAppend(nodes, rootNode);

    parsedData["nodes"] = nodes;

    // Funktion testen
    int rc = extractImportData(parsedData, importData);

    // Assertions
    this.assertEqual(rc, ERR_SUCCESS, "extractImportData sollte ERR_SUCCESS zurückgeben");
    this.assertEqual(importData.nodeCount, 2, "Sollte 2 Nodes extrahiert haben");
    this.assertTrue(importData.typeCount >= 1, "Sollte mindestens 1 Type haben");
    this.assertTrue(dynlen(importData.nodes) == 2, "nodes Array sollte 2 Einträge haben");

    return 0;
  }

  //---------------------------------------------------------------------------
  /**
    @test Unit - extractImportData - Keine Nodes vorhanden
   */
  public int testUnit_ExtractImportData_NoNodes_ReturnsSchemaError()
  {
    mapping parsedData;
    ImportData importData;

    // Test-Daten ohne nodes key
    parsedData["version"] = "1.0";
    parsedData["metadata"] = makeMapping("createMasterDp", false);

    // Funktion testen
    int rc = extractImportData(parsedData, importData);

    // Assertions
    this.assertEqual(rc, ERR_SCHEMA_VALIDATION, "Sollte ERR_SCHEMA_VALIDATION zurückgeben");

    return 0;
  }

  //---------------------------------------------------------------------------
  /**
    @test Unit - extractImportData - Leere Nodes Array
   */
  public int testUnit_ExtractImportData_EmptyNodes_ReturnsZeroCounts()
  {
    mapping parsedData;
    ImportData importData;

    // Test-Daten mit leerem nodes array
    parsedData["version"] = "1.0";
    parsedData["metadata"] = makeMapping("createMasterDp", false);
    parsedData["nodes"] = makeDynMapping();

    // Funktion testen
    int rc = extractImportData(parsedData, importData);

    // Assertions
    this.assertEqual(rc, ERR_SUCCESS, "Sollte ERR_SUCCESS zurückgeben");
    this.assertEqual(importData.nodeCount, 0, "Sollte 0 Nodes haben");
    this.assertEqual(importData.typeCount, 0, "Sollte 0 Types haben");

    return 0;
  }

  //---------------------------------------------------------------------------
  /**
    @test Unit - extractImportData - Verschachtelte Hierarchie (3 Ebenen)
   */
  public int testUnit_ExtractImportData_NestedHierarchy_BuildsCorrectPaths()
  {
    mapping parsedData;
    ImportData importData;

    // Test-Daten: 3-stufige Hierarchie
    parsedData["version"] = "1.0";
    parsedData["metadata"] = makeMapping("createMasterDp", false);

    dyn_mapping nodes;

    // Level 1: Root
    mapping level1;
    level1["name"] = "Level1";
    level1["nodeType"] = "DPEL_STRUCT";

    // Level 2: Child
    mapping level2;
    level2["name"] = "Level2";
    level2["nodeType"] = "DPEL_STRUCT";

    // Level 3: Grandchild
    mapping level3;
    level3["name"] = "Level3";
    level3["nodeType"] = "DPEL_INT";

    // Hierarchie aufbauen
    dyn_mapping level2Children;
    dynAppend(level2Children, level3);
    level2["children"] = level2Children;

    dyn_mapping level1Children;
    dynAppend(level1Children, level2);
    level1["children"] = level1Children;

    dynAppend(nodes, level1);
    parsedData["nodes"] = nodes;

    // Funktion testen
    int rc = extractImportData(parsedData, importData);

    // Assertions
    this.assertEqual(rc, ERR_SUCCESS, "extractImportData sollte ERR_SUCCESS zurückgeben");
    this.assertEqual(importData.nodeCount, 3, "Sollte 3 Nodes extrahiert haben");
    this.assertTrue(dynlen(importData.nodes) == 3, "nodes Array sollte 3 Einträge haben");

    return 0;
  }

  //---------------------------------------------------------------------------
  /**
    @test Unit - extractImportData - Multiple Root Nodes
   */
  public int testUnit_ExtractImportData_MultipleRoots_ExtractsBothRoots()
  {
    mapping parsedData;
    ImportData importData;

    // Test-Daten: 2 Root Nodes
    parsedData["version"] = "1.0";
    parsedData["metadata"] = makeMapping("createMasterDp", false);

    dyn_mapping nodes;

    // Root 1
    mapping root1;
    root1["name"] = "Root1";
    root1["nodeType"] = "DPEL_STRUCT";
    root1["children"] = makeDynMapping();

    // Root 2
    mapping root2;
    root2["name"] = "Root2";
    root2["nodeType"] = "DPEL_STRUCT";
    root2["children"] = makeDynMapping();

    dynAppend(nodes, root1);
    dynAppend(nodes, root2);

    parsedData["nodes"] = nodes;

    // Funktion testen
    int rc = extractImportData(parsedData, importData);

    // Assertions
    this.assertEqual(rc, ERR_SUCCESS, "extractImportData sollte ERR_SUCCESS zurückgeben");
    this.assertEqual(importData.nodeCount, 2, "Sollte 2 Nodes extrahiert haben");
    this.assertEqual(importData.typeCount, 2, "Sollte 2 Types haben (beide DPEL_STRUCT)");

    return 0;
  }

  //---------------------------------------------------------------------------
  /**
    @test Unit - extractImportData - Node ohne Name
   */
  public int testUnit_ExtractImportData_NodeMissingName_SkipsInvalidNode()
  {
    mapping parsedData;
    ImportData importData;

    // Test-Daten: Node ohne "name" field
    parsedData["version"] = "1.0";
    parsedData["metadata"] = makeMapping("createMasterDp", false);

    dyn_mapping nodes;

    mapping badNode;
    badNode["nodeType"] = "DPEL_INT";
    // name fehlt!

    dynAppend(nodes, badNode);
    parsedData["nodes"] = nodes;

    // Funktion testen
    int rc = extractImportData(parsedData, importData);

    // Assertions - sollte erfolgreich sein, aber 0 nodes haben
    this.assertEqual(rc, ERR_SUCCESS, "Sollte ERR_SUCCESS zurückgeben");
    this.assertEqual(importData.nodeCount, 0, "Sollte 0 Nodes haben (fehlerhafter Node wird übersprungen)");

    return 0;
  }

  //---------------------------------------------------------------------------
  /**
    @test Unit - extractImportData - Unique Types Sammlung
   */
  public int testUnit_ExtractImportData_UniqueTypes_CollectsOnlyStructTypes()
  {
    mapping parsedData;
    ImportData importData;

    // Test-Daten: Mehrere Nodes mit DPEL_STRUCT (sollten als unique types gesammelt werden)
    parsedData["version"] = "1.0";
    parsedData["metadata"] = makeMapping("createMasterDp", false);

    dyn_mapping nodes;

    // Root mit DPEL_STRUCT
    mapping root;
    root["name"] = "MyStruct";
    root["nodeType"] = "DPEL_STRUCT";

    // Child 1 mit DPEL_INT (sollte nicht als Type gezählt werden)
    mapping child1;
    child1["name"] = "Value1";
    child1["nodeType"] = "DPEL_INT";

    // Child 2 mit DPEL_STRUCT (sollte als Type gezählt werden)
    mapping child2;
    child2["name"] = "SubStruct";
    child2["nodeType"] = "DPEL_STRUCT";
    child2["children"] = makeDynMapping();

    dyn_mapping rootChildren;
    dynAppend(rootChildren, child1);
    dynAppend(rootChildren, child2);
    root["children"] = rootChildren;

    dynAppend(nodes, root);
    parsedData["nodes"] = nodes;

    // Funktion testen
    int rc = extractImportData(parsedData, importData);

    // Assertions
    this.assertEqual(rc, ERR_SUCCESS, "extractImportData sollte ERR_SUCCESS zurückgeben");
    this.assertEqual(importData.nodeCount, 3, "Sollte 3 Nodes haben");
    this.assertEqual(importData.typeCount, 2, "Sollte 2 DPEL_STRUCT Types haben");

    return 0;
  }

  //---------------------------------------------------------------------------
  /**
    @test Unit - extractImportData - DpTypeDefinition mit elements/types
   */
  public int testUnit_ExtractImportData_TypeWithChildren_FillsElementsAndTypes()
  {
    mapping parsedData;
    ImportData importData;

    // Test-Daten: DPEL_STRUCT mit children
    parsedData["version"] = "1.0";
    parsedData["metadata"] = makeMapping("createMasterDp", false);

    dyn_mapping nodes;

    mapping motorNode;
    motorNode["name"] = "Motor";
    motorNode["nodeType"] = "DPEL_STRUCT";

    // Children: Speed (FLOAT), Status (INT), Running (BOOL)
    dyn_mapping children;

    mapping speed;
    speed["name"] = "Speed";
    speed["nodeType"] = "DPEL_FLOAT";
    dynAppend(children, speed);

    mapping status;
    status["name"] = "Status";
    status["nodeType"] = "DPEL_INT";
    dynAppend(children, status);

    mapping running;
    running["name"] = "Running";
    running["nodeType"] = "DPEL_BOOL";
    dynAppend(children, running);

    motorNode["children"] = children;
    dynAppend(nodes, motorNode);
    parsedData["nodes"] = nodes;

    // Funktion testen
    int rc = extractImportData(parsedData, importData);

    // Assertions
    this.assertEqual(rc, ERR_SUCCESS, "extractImportData sollte ERR_SUCCESS zurückgeben");
    this.assertEqual(importData.typeCount, 1, "Sollte 1 Type haben");

    // Type Definition prüfen
    DpTypeDefinition typeDef = importData.dpTypes[1];
    this.assertEqual(typeDef.typeName, "Motor", "Type Name sollte 'Motor' sein");
    this.assertEqual(dynlen(typeDef.elements), 3, "Sollte 3 Elements haben");
    this.assertEqual(dynlen(typeDef.elementTypes), 3, "Sollte 3 ElementTypes haben");

    // Elements prüfen
    this.assertEqual(typeDef.elements[1], "Speed", "Erstes Element sollte 'Speed' sein");
    this.assertEqual(typeDef.elements[2], "Status", "Zweites Element sollte 'Status' sein");
    this.assertEqual(typeDef.elements[3], "Running", "Drittes Element sollte 'Running' sein");

    // ElementTypes prüfen
    this.assertEqual(typeDef.elementTypes[1], DPEL_FLOAT, "Speed sollte DPEL_FLOAT sein");
    this.assertEqual(typeDef.elementTypes[2], DPEL_INT, "Status sollte DPEL_INT sein");
    this.assertEqual(typeDef.elementTypes[3], DPEL_BOOL, "Running sollte DPEL_BOOL sein");

    return 0;
  }

  //---------------------------------------------------------------------------
  /**
    @test Unit - extractImportData - Type ohne children
   */
  public int testUnit_ExtractImportData_TypeNoChildren_EmptyElementsArray()
  {
    mapping parsedData;
    ImportData importData;

    // Test-Daten: DPEL_STRUCT ohne children
    parsedData["version"] = "1.0";
    parsedData["metadata"] = makeMapping("createMasterDp", false);

    dyn_mapping nodes;

    mapping emptyStruct;
    emptyStruct["name"] = "EmptyStruct";
    emptyStruct["nodeType"] = "DPEL_STRUCT";
    // Keine children!

    dynAppend(nodes, emptyStruct);
    parsedData["nodes"] = nodes;

    //Function testen
    int rc = extractImportData(parsedData, importData);

    // Assertions
    this.assertEqual(rc, ERR_SUCCESS, "extractImportData sollte ERR_SUCCESS zurückgeben");
    this.assertEqual(importData.typeCount, 1, "Sollte 1 Type haben");

    // Type Definition prüfen
    DpTypeDefinition typeDef = importData.dpTypes[1];
    this.assertEqual(typeDef.typeName, "EmptyStruct", "Type Name sollte 'EmptyStruct' sein");
    this.assertEqual(dynlen(typeDef.elements), 0, "Sollte 0 Elements haben");
    this.assertEqual(dynlen(typeDef.elementTypes), 0, "Sollte 0 ElementTypes haben");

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
