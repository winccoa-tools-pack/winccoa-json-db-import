// $License: NOLICENSE
/** Tests for DatapointManager.ctl

  @file test_DatapointManager.ctl
  @test Unit tests for the library: scripts/libs/json-importer/DatapointManager
  @author Richard
 */

//-----------------------------------------------------------------------------
// Libraries used (#uses)
#uses "json-dp-handler/instance/DpInstanceCreator"
#uses "json-dp-handler/dptype/TypeCreator"
#uses "json-dp-handler/utils/Constants"
#uses "classes/oaTest/OaTest"

//-----------------------------------------------------------------------------
// Variables and Constants
const string TEST_DP_PREFIX = "TestDPM_";

//-----------------------------------------------------------------------------
/** Tests for DatapointManager.ctl
*/
class TstTestDatapointManager : OaTest
{
  //---------------------------------------------------------------------------
  void cleanupTestDPs()
  {
    // Cleanup Test-DPs
    if (dpExists("TestFolder")) dpDelete("TestFolder.");

    if (dpExists("TestDP")) dpDelete("TestDP");

    if (dpExists("TestSensor")) dpDelete("TestSensor");

    if (dpExists("Folder1")) dpDelete("Folder1.");

    if (dpExists("Folder2")) dpDelete("Folder2.");

    if (dpExists("Parent")) dpDelete("Parent.");

    // Test-Type löschen
    dyn_string types = dpTypes("TestSensorType");

    if (dynlen(types) > 0)
    {
      dpTypeDelete("TestSensorType");
    }
  }

  //---------------------------------------------------------------------------
  /**
    @test buildNodePath - Einfacher Pfad
   */
  public int testBuildNodePath_Simple()
  {
    string result = buildNodePath("", "Node1");
    this.assertEqual(result, "Node1", "Single node path");

    return 0;
  }

  //---------------------------------------------------------------------------
  /**
    @test buildNodePath - Verschachtelter Pfad
   */
  public int testBuildNodePath_Nested()
  {
    string result = buildNodePath("Parent", "Child");
    this.assertEqual(result, "Parent.Child", "Nested node path");

    return 0;
  }

  //---------------------------------------------------------------------------
  /**
    @test buildNodePath - Tief verschachtelt
   */
  public int testBuildNodePath_Deep()
  {
    string path1 = buildNodePath("", "Level1");
    string path2 = buildNodePath(path1, "Level2");
    string path3 = buildNodePath(path2, "Level3");

    this.assertEqual(path1, "Level1", "Level 1");
    this.assertEqual(path2, "Level1.Level2", "Level 2");
    this.assertEqual(path3, "Level1.Level2.Level3", "Level 3");

    return 0;
  }

  //---------------------------------------------------------------------------
  /**
    @test createFolder - Erfolgreich erstellen
   */
  public int testCreateFolder_Success()
  {
    cleanupTestDPs();

    mapping configs;
    int rc = createFolder("TestFolder", configs);

    this.assertEqual(rc, ERR_SUCCESS, "Create folder should succeed");
    this.assertTrue(dpExists("TestFolder"), "Folder should exist");

    cleanupTestDPs();
    return 0;
  }

  //---------------------------------------------------------------------------
  /**
    @test createFolder - Bereits existent (kein Fehler)
   */
  public int testCreateFolder_AlreadyExists()
  {
    cleanupTestDPs();

    mapping configs;

    // Ersten Aufruf
    int rc1 = createFolder("TestFolder", configs);
    this.assertEqual(rc1, ERR_SUCCESS, "First create should succeed");

    // Zweiten Aufruf
    int rc2 = createFolder("TestFolder", configs);
    this.assertEqual(rc2, ERR_SUCCESS, "Second create should not fail");
    this.assertTrue(dpExists("TestFolder"), "Folder should still exist");

    cleanupTestDPs();
    return 0;
  }

  //---------------------------------------------------------------------------
  /**
    @test createDatapoint - Ohne Type (Fehler erwartet)
   */
  public int testCreateDatapoint_NoType()
  {
    cleanupTestDPs();

    int rc = createDatapoint("TestDP", "NonExistentType");

    this.assertTrue(rc != ERR_SUCCESS, "Should fail without type");
    this.assertFalse(dpExists("TestDP"), "DP should not exist");

    cleanupTestDPs();
    return 0;
  }

  //---------------------------------------------------------------------------
  /**
    @test createDatapoint - Mit Type erfolgreich
   */
  public int testCreateDatapoint_WithType()
  {
    cleanupTestDPs();

    // Zuerst Type erstellen
    mapping structure;
    structure["name"] = "TestSensorType";
    structure["nodeType"] = "DPEL_STRUCT";

    dyn_mapping elements;
    mapping element1;
    element1["name"] = "value";
    element1["nodeType"] = "DPEL_FLOAT";
    dynAppend(elements, element1);

    structure["children"] = elements;

    dyn_dyn_string elementNames;
    dyn_dyn_int elementTypes;
    int rc1 = buildTypeStructureFromNode(structure, elementNames, elementTypes);
    this.assertEqual(rc1, ERR_SUCCESS, "Build structure should succeed");

    int rc2 = createDpTypeFromStructure("TestSensorType", elementNames, elementTypes);
    this.assertEqual(rc2, ERR_SUCCESS, "Create type should succeed");

    // Dann Datenpunkt erstellen
    int rc3 = createDatapoint("TestSensor", "TestSensorType");
    this.assertEqual(rc3, ERR_SUCCESS, "Create datapoint should succeed");
    this.assertTrue(dpExists("TestSensor"), "DP should exist");
    this.assertTrue(dpExists("TestSensor.value"), "DPE should exist");

    cleanupTestDPs();
    return 0;
  }

  //---------------------------------------------------------------------------
  /**
    @test createDatapoint - Bereits existent
   */
  public int testCreateDatapoint_AlreadyExists()
  {
    cleanupTestDPs();

    // Type erstellen (leerer Struct)
    dyn_dyn_string elementNames;
    dyn_dyn_int elementTypes;

    dyn_string row1;
    dyn_int types1;
    dynAppend(row1, "TestSensorType");
    dynAppend(types1, DPEL_STRUCT);
    dynAppend(elementNames, row1);
    dynAppend(elementTypes, types1);

    createDpTypeFromStructure("TestSensorType", elementNames, elementTypes);

    // Ersten DP erstellen
    int rc1 = createDatapoint("TestSensor", "TestSensorType");
    this.assertEqual(rc1, ERR_SUCCESS, "First create should succeed");

    // Zweiten Aufruf
    int rc2 = createDatapoint("TestSensor", "TestSensorType");
    this.assertEqual(rc2, ERR_DP_EXISTS, "Second create should return ERR_DP_EXISTS");

    cleanupTestDPs();
    return 0;
  }

  //---------------------------------------------------------------------------
  /**
    @test setElementValue - Erfolgreich
   */
  public int testSetElementValue_Success()
  {
    cleanupTestDPs();

    // Type und DP erstellen
    mapping structure;
    structure["name"] = "TestSensorType";
    structure["nodeType"] = "DPEL_STRUCT";

    dyn_mapping elements;
    mapping element1;
    element1["name"] = "value";
    element1["nodeType"] = "DPEL_FLOAT";
    dynAppend(elements, element1);
    structure["children"] = elements;

    dyn_dyn_string elementNames;
    dyn_dyn_int elementTypes;
    buildTypeStructureFromNode(structure, elementNames, elementTypes);
    createDpTypeFromStructure("TestSensorType", elementNames, elementTypes);
    createDatapoint("TestSensor", "TestSensorType");

    // Wert setzen
    int rc = setElementValue("TestSensor.value", 42.5);
    this.assertEqual(rc, ERR_SUCCESS, "Set value should succeed");

    // Wert prüfen
    float readValue;
    dpGet("TestSensor.value", readValue);
    this.assertEqual(readValue, 42.5, "Value should be set correctly");

    cleanupTestDPs();
    return 0;
  }

  //---------------------------------------------------------------------------
  /**
    @test setElementValue - DPE existiert nicht
   */
  public int testSetElementValue_NotExists()
  {
    int rc = setElementValue("NonExistent.value", 123);
    this.assertTrue(rc != ERR_SUCCESS, "Should fail for non-existent DPE");

    return 0;
  }

  //---------------------------------------------------------------------------
  /**
    @test createNodeFromDefinition - Folder
   */
  public int testCreateNodeFromDefinition_Folder()
  {
    cleanupTestDPs();

    mapping node;
    node["name"] = "TestFolder";
    node["nodeType"] = "DPEL_STRUCT";

    int rc = createNodeFromDefinition(node, "", "");

    this.assertEqual(rc, ERR_SUCCESS, "Create folder node should succeed");
    this.assertTrue(dpExists("TestFolder"), "Folder should exist");

    cleanupTestDPs();
    return 0;
  }

  //---------------------------------------------------------------------------
  /**
    @test createNodeFromDefinition - DP mit Type
   */
  public int testCreateNodeFromDefinition_Datapoint()
  {
    cleanupTestDPs();

    // Type erstellen
    mapping structure;
    structure["name"] = "TestSensorType";
    structure["nodeType"] = "DPEL_STRUCT";
    dyn_mapping elements;
    structure["children"] = elements;

    dyn_dyn_string elementNames;
    dyn_dyn_int elementTypes;
    buildTypeStructureFromNode(structure, elementNames, elementTypes);
    createDpTypeFromStructure("TestSensorType", elementNames, elementTypes);

    // Node erstellen
    mapping node;
    node["name"] = "TestSensor";
    node["nodeType"] = "DPEL_STRUCT";

    int rc = createNodeFromDefinition(node, "", "TestSensorType");

    this.assertEqual(rc, ERR_SUCCESS, "Create DP node should succeed");
    this.assertTrue(dpExists("TestSensor"), "DP should exist");

    cleanupTestDPs();
    return 0;
  }

  //---------------------------------------------------------------------------
  /**
    @test createNodeFromDefinition - Missing name
   */
  public int testCreateNodeFromDefinition_MissingName()
  {
    mapping node;
    node["nodeType"] = "DPEL_STRUCT";

    int rc = createNodeFromDefinition(node, "", "");

    this.assertTrue(rc != ERR_SUCCESS, "Should fail without name");

    return 0;
  }

  //---------------------------------------------------------------------------
  /**
    @test processNodeHierarchy - Leere Liste
   */
  public int testProcessNodeHierarchy_Empty()
  {
    dyn_mapping nodes;
    int count = processNodeHierarchy(nodes, "");

    this.assertEqual(count, 0, "Empty hierarchy should return 0");

    return 0;
  }

  //---------------------------------------------------------------------------
  /**
    @test processNodeHierarchy - Einfache Liste
   */
  public int testProcessNodeHierarchy_Simple()
  {
    cleanupTestDPs();

    dyn_mapping nodes;

    mapping node1;
    node1["name"] = "Folder1";
    node1["nodeType"] = "DPEL_STRUCT";
    dynAppend(nodes, node1);

    mapping node2;
    node2["name"] = "Folder2";
    node2["nodeType"] = "DPEL_STRUCT";
    dynAppend(nodes, node2);

    int count = processNodeHierarchy(nodes, "");

    this.assertEqual(count, 2, "Should process 2 nodes");
    this.assertTrue(dpExists("Folder1"), "Folder1 should exist");
    this.assertTrue(dpExists("Folder2"), "Folder2 should exist");

    cleanupTestDPs();
    return 0;
  }

  //---------------------------------------------------------------------------
  /**
    @test processNodeHierarchy - Mit Children (flache Hierarchie)
   */
  public int testProcessNodeHierarchy_WithChildren()
  {
    cleanupTestDPs();

    dyn_mapping nodes;

    // Beide Nodes als separate top-level Folders
    // WinCC OA unterstützt keine Parent.Child Hierarchie für Folders
    mapping parent;
    parent["name"] = "Parent";
    parent["nodeType"] = "DPEL_STRUCT";
    dynAppend(nodes, parent);

    mapping child;
    child["name"] = "Child1";
    child["nodeType"] = "DPEL_STRUCT";
    dynAppend(nodes, child);

    int count = processNodeHierarchy(nodes, "");

    this.assertEqual(count, 2, "Should process 2 nodes");
    this.assertTrue(dpExists("Parent"), "Parent should exist");
    this.assertTrue(dpExists("Child1"), "Child1 should exist");

    cleanupTestDPs();
    return 0;
  }
};

//-----------------------------------------------------------------------------
void main(...)
{
  va_list list;
  int count = va_start(list);
  TstTestDatapointManager test;
  test.cla.readArguments(list, count);
  va_end(list);

  test.startAll();
}
