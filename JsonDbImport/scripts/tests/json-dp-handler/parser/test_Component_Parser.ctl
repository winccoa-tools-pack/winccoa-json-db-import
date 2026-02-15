// $License: NOLICENSE
/** Component Tests for Parser Layer: JSONParser + DataExtractor

  @file test_Component_Parser.ctl
  @test Component tests - JSONParser + DataExtractor mit echten JSON Files
  @copyright $copyright
  @author Richard
 */

//-----------------------------------------------------------------------------
// Libraries used (#uses)
#uses "json-dp-handler/parser/JSONParser"
#uses "json-dp-handler/parser/DataExtractor"
#uses "json-dp-handler/utils/Constants"
#uses "json-dp-handler/types/ImportData"
#uses "json-dp-handler/types/NodeData"
#uses "json-dp-handler/types/DpTypeDefinition"
#uses "classes/oaTest/OaTest"

//-----------------------------------------------------------------------------
// Variables and Constants
const string TEST_DATA_PATH = DATA_REL_PATH + "import/test/";


//-----------------------------------------------------------------------------
/** Component Tests für Parser Layer - Read + Parse + Extract mit echten JSONs
*/
class TstComponentParser : OaTest
{
  //---------------------------------------------------------------------------
  /**
    @test Component - validSimpleJson: Read, Parse, Extract
   */
  public int testComponent_ValidSimpleJson_ParseAndExtract_ExtractsAllNodes()
  {
    string filePath = PROJ_PATH + TEST_DATA_PATH + "valid-simple.json";
    string jsonContent;
    mapping parsedData;
    ImportData importData;

    // Phase 1: Read + Parse
    int rc = readJSONFile(filePath, jsonContent);
    this.assertEqual(rc, ERR_SUCCESS, "readJSONFile sollte erfolgreich sein");

    rc = parseJSON(jsonContent, parsedData);
    this.assertEqual(rc, ERR_SUCCESS, "parseJSON sollte erfolgreich sein");

    rc = validateJSONSchema(parsedData);
    this.assertEqual(rc, ERR_SUCCESS, "validateJSONSchema sollte erfolgreich sein");

    // Phase 2: Extract
    rc = extractImportData(parsedData, importData);
    this.assertEqual(rc, ERR_SUCCESS, "extractImportData sollte erfolgreich sein");

    // Assertions - valid-simple.json hat 4 Nodes (TestSystem, TestDP001, Value, Status)
    this.assertEqual(importData.nodeCount, 4, "Sollte 4 Nodes haben");
    this.assertTrue(importData.typeCount > 0, "Sollte mindestens 1 Type haben");

    // Prüfe dass Root Node existiert (Suche nach Node ohne Parent)
    bool foundRoot = false;
    NodeData rootNode;

    for (int i = 1; i <= dynlen(importData.nodes); i++)
    {
      NodeData node = importData.nodes[i];

      if (node.parentDp == "")
      {
        foundRoot = true;
        rootNode = node;
        break;
      }
    }

    this.assertTrue(foundRoot, "Sollte Root Node finden");
    this.assertEqual(rootNode.dpName, "TestSystem", "Root sollte 'TestSystem' sein");
    this.assertEqual(rootNode.dpType, "DPEL_STRUCT", "Root sollte DPEL_STRUCT sein");

    return 0;
  }

  //---------------------------------------------------------------------------
  /**
    @test Component - validNestedDepth3: Deep hierarchy extraction
   */
  public int testComponent_ValidNestedDepth3_ParseAndExtract_BuildsDeepPaths()
  {
    string filePath = PROJ_PATH + TEST_DATA_PATH + "valid-nested-depth3.json";
    string jsonContent;
    mapping parsedData;
    ImportData importData;

    // Phase 1: Read + Parse
    int rc = readJSONFile(filePath, jsonContent);
    this.assertEqual(rc, ERR_SUCCESS, "readJSONFile sollte erfolgreich sein");

    rc = parseJSON(jsonContent, parsedData);
    this.assertEqual(rc, ERR_SUCCESS, "parseJSON sollte erfolgreich sein");

    rc = validateJSONSchema(parsedData);
    this.assertEqual(rc, ERR_SUCCESS, "validateJSONSchema sollte erfolgreich sein");

    // Phase 2: Extract
    rc = extractImportData(parsedData, importData);
    this.assertEqual(rc, ERR_SUCCESS, "extractImportData sollte erfolgreich sein");

    // Assertions - verschachtelte Hierarchie sollte alle Nodes extrahieren
    this.assertTrue(importData.nodeCount > 5, "Sollte mehr als 5 Nodes haben (deep hierarchy)");
    this.assertTrue(importData.typeCount > 0, "Sollte mindestens 1 Type haben");

    // Prüfe, dass verschachtelte Pfade korrekt aufgebaut wurden
    bool foundDeepNode = false;

    for (int i = 1; i <= dynlen(importData.nodes); i++)
    {
      NodeData node = importData.nodes[i];

      if (strpos(node.dpName, ".") > 0) // Hat Parent (enthält '.')
      {
        foundDeepNode = true;
        break;
      }
    }

    this.assertTrue(foundDeepNode, "Sollte verschachtelte Nodes mit '.' im Namen haben");

    return 0;
  }

  //---------------------------------------------------------------------------
  /**
    @test Component - example1SimpleHierarchy: Real-world example
   */
  public int testComponent_Example1_ParseAndExtract_ExtractsComplexHierarchy()
  {
    string filePath = PROJ_PATH + "data/import/example1-simple-hierarchy.json";
    string jsonContent;
    mapping parsedData;
    ImportData importData;

    // Phase 1: Read + Parse
    int rc = readJSONFile(filePath, jsonContent);
    this.assertEqual(rc, ERR_SUCCESS, "readJSONFile sollte erfolgreich sein");

    rc = parseJSON(jsonContent, parsedData);
    this.assertEqual(rc, ERR_SUCCESS, "parseJSON sollte erfolgreich sein");

    rc = validateJSONSchema(parsedData);
    this.assertEqual(rc, ERR_SUCCESS, "validateJSONSchema sollte erfolgreich sein");

    // Phase 2: Extract
    rc = extractImportData(parsedData, importData);
    this.assertEqual(rc, ERR_SUCCESS, "extractImportData sollte erfolgreich sein");

    // Assertions - example1 ist eine komplexe Hierarchie
    this.assertTrue(importData.nodeCount > 10, "Sollte mehr als 10 Nodes haben");
    this.assertTrue(importData.typeCount > 0, "Sollte mehrere Types haben");

    // Prüfe ROOT Node (suche Node ohne Parent)
    bool foundRoot = false;
    NodeData rootNode;

    for (int i = 1; i <= dynlen(importData.nodes); i++)
    {
      NodeData node = importData.nodes[i];

      if (node.parentDp == "")
      {
        foundRoot = true;
        rootNode = node;
        break;
      }
    }

    this.assertTrue(foundRoot, "Sollte Root Node finden");
    this.assertEqual(rootNode.dpName, "System1", "Root sollte 'System1' sein");
    this.assertTrue(dynlen(rootNode.children) > 0, "Root sollte Children haben");

    return 0;
  }

  //---------------------------------------------------------------------------
  /**
    @test Component - validSimpleJson: Type extraction mit elements/types
   */
  public int testComponent_ValidSimpleJson_ExtractTypes_FillsElementsAndTypes()
  {
    string filePath = PROJ_PATH + TEST_DATA_PATH + "valid-simple.json";
    string jsonContent;
    mapping parsedData;
    ImportData importData;

    // Read + Parse + Extract
    int rc = readJSONFile(filePath, jsonContent);
    this.assertEqual(rc, ERR_SUCCESS, "readJSONFile sollte erfolgreich sein");

    rc = parseJSON(jsonContent, parsedData);
    this.assertEqual(rc, ERR_SUCCESS, "parseJSON sollte erfolgreich sein");

    rc = extractImportData(parsedData, importData);
    this.assertEqual(rc, ERR_SUCCESS, "extractImportData sollte erfolgreich sein");

    // Prüfe dass Types extrahiert wurden
    this.assertTrue(importData.typeCount > 0, "Sollte mindestens 1 Type haben");

    // Suche TestSystem Type
    bool foundTestSystemType = false;
    DpTypeDefinition testSystemType;

    for (int i = 1; i <= dynlen(importData.dpTypes); i++)
    {
      DpTypeDefinition typeDef = importData.dpTypes[i];

      if (typeDef.typeName == "TestSystem")
      {
        foundTestSystemType = true;
        testSystemType = typeDef;
        break;
      }
    }

    this.assertTrue(foundTestSystemType, "Sollte 'TestSystem' Type finden");
    this.assertTrue(dynlen(testSystemType.elements) > 0, "TestSystem sollte Elements haben");
    this.assertTrue(dynlen(testSystemType.elementTypes) > 0, "TestSystem sollte ElementTypes haben");

    return 0;
  }

  //---------------------------------------------------------------------------
  /**
    @test Component - example1: Type extraction von Motor001
   */
  public int testComponent_Example1_ExtractMotor001Type_HasSpeedStatusRunningTemp()
  {
    string filePath = PROJ_PATH + "data/import/example1-simple-hierarchy.json";
    string jsonContent;
    mapping parsedData;
    ImportData importData;

    // Read + Parse + Extract
    int rc = readJSONFile(filePath, jsonContent);
    this.assertEqual(rc, ERR_SUCCESS, "readJSONFile sollte erfolgreich sein");

    rc = parseJSON(jsonContent, parsedData);
    this.assertEqual(rc, ERR_SUCCESS, "parseJSON sollte erfolgreich sein");

    rc = extractImportData(parsedData, importData);
    this.assertEqual(rc, ERR_SUCCESS, "extractImportData sollte erfolgreich sein");

    // Suche System1.Production.Motors.Motor001 Type
    bool foundMotorType = false;
    DpTypeDefinition motorType;

    for (int i = 1; i <= dynlen(importData.dpTypes); i++)
    {
      DpTypeDefinition typeDef = importData.dpTypes[i];

      if (strpos(typeDef.typeName, "Motor001") > 0)
      {
        foundMotorType = true;
        motorType = typeDef;
        break;
      }
    }

    this.assertTrue(foundMotorType, "Sollte 'Motor001' Type finden");
    this.assertEqual(dynlen(motorType.elements), 4, "Motor001 sollte 4 Elements haben");

    // Prüfe Elements: Speed, Status, Running, Temperature
    this.assertEqual(motorType.elements[1], "Speed", "Erstes Element sollte 'Speed' sein");
    this.assertEqual(motorType.elements[2], "Status", "Zweites Element sollte 'Status' sein");
    this.assertEqual(motorType.elements[3], "Running", "Drittes Element sollte 'Running' sein");
    this.assertEqual(motorType.elements[4], "Temperature", "Viertes Element sollte 'Temperature' sein");

    // Prüfe ElementTypes
    this.assertEqual(motorType.elementTypes[1], DPEL_FLOAT, "Speed sollte DPEL_FLOAT sein");
    this.assertEqual(motorType.elementTypes[2], DPEL_INT, "Status sollte DPEL_INT sein");
    this.assertEqual(motorType.elementTypes[3], DPEL_BOOL, "Running sollte DPEL_BOOL sein");
    this.assertEqual(motorType.elementTypes[4], DPEL_FLOAT, "Temperature sollte DPEL_FLOAT sein");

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
  TstComponentParser test;
  test.cla.readArguments(list, count);
  va_end(list);

  test.startAll();
}
