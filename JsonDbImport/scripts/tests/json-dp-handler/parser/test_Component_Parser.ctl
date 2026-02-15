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
