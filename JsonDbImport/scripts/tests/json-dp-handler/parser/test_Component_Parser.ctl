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
#uses "json-dp-handler/types/InstanceData"
#uses "json-dp-handler/types/DpTypeDefinition"
#uses "classes/oaTest/OaTest"

//-----------------------------------------------------------------------------
// Variables and Constants
const string TEST_DATA_PATH = DATA_REL_PATH + "import/test/";


//-----------------------------------------------------------------------------
/** Component Tests für Parser Layer - Read + Parse + Extract mit echten JSONs

  Neues Schema: 1 JSON = 1 dpType + N instances
*/
class TstComponentParser : OaTest
{
  //---------------------------------------------------------------------------
  /**
    @test Component - validSimpleJson: Read, Parse, Extract dpType + Instance
   */
  public int testComponent_ValidSimpleJson_ParseAndExtract_ExtractsDpTypeAndInstance()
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

    // Assertions - valid-simple.json: TestType mit 2 Elementen, 1 Instance
    this.assertEqual(importData.dpType.typeName, "TestType", "dpType Name sollte TestType sein");
    this.assertEqual(dynlen(importData.dpType.elements), 2, "Sollte 2 Elemente haben");
    this.assertEqual(importData.dpType.elements[1], "Value", "Erstes Element sollte Value sein");
    this.assertEqual(importData.dpType.elements[2], "Status", "Zweites Element sollte Status sein");
    this.assertEqual(importData.instanceCount, 1, "Sollte 1 Instance haben");

    InstanceData inst = importData.instances[1];
    this.assertEqual(inst.name, "TestDP001", "Instance Name sollte TestDP001 sein");

    return 0;
  }

  //---------------------------------------------------------------------------
  /**
    @test Component - validNestedDepth3: Complex type mit vielen Elementen
   */
  public int testComponent_ValidNestedDepth3_ParseAndExtract_ExtractsComplexType()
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

    // Assertions - ComplexSensor: 3-level nested structure
    // General (DPEL_STRUCT)
    //   General.SerialNumber (DPEL_STRING)
    //   General.ProductFamily (DPEL_STRING)
    // Values (DPEL_STRUCT)
    //   Values.Measurements (DPEL_STRUCT)
    //     Values.Measurements.Temperature (DPEL_FLOAT)
    //     Values.Measurements.Pressure (DPEL_FLOAT)
    //     Values.Measurements.Flow (DPEL_FLOAT)
    //   Values.Status (DPEL_INT)
    // = 9 flattened elements total

    this.assertEqual(importData.dpType.typeName, "ComplexSensor", "dpType sollte ComplexSensor sein");
    this.assertEqual(dynlen(importData.dpType.elements), 9, "Sollte 9 flattened elements haben");
    this.assertEqual(importData.instanceCount, 2, "Sollte 2 Instances haben");
    this.assertEqual(importData.dpType.createMasterDp, true, "createMasterDp sollte true sein");
    this.assertEqual(importData.dpType.masterDpName, "_mp_ComplexSensor", "masterDpName sollte auto-generated sein");

    // Check first few flattened elements
    this.assertEqual(importData.dpType.elements[1], "General", "Element 1 sollte General sein");
    this.assertEqual(importData.dpType.elements[2], "General.SerialNumber", "Element 2 sollte General.SerialNumber sein");
    this.assertEqual(importData.dpType.elements[4], "Values", "Element 4 sollte Values sein");
    this.assertEqual(importData.dpType.elements[5], "Values.Measurements", "Element 5 sollte Values.Measurements sein");

    return 0;
  }

  //---------------------------------------------------------------------------
  /**
    @test Component - example1SimpleHierarchy: Motor mit 3 Instances
   */
  public int testComponent_Example1_ParseAndExtract_ExtractsMotorType()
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

    // Assertions - Motor Type mit 4 Elementen, 3 Instances
    this.assertEqual(importData.dpType.typeName, "Motor", "dpType sollte Motor sein");
    this.assertEqual(dynlen(importData.dpType.elements), 4, "Sollte 4 Elemente haben");
    this.assertEqual(importData.instanceCount, 3, "Sollte 3 Instances haben");
    this.assertEqual(importData.dpType.createMasterDp, true, "createMasterDp sollte true sein");
    this.assertEqual(importData.dpType.masterDpName, "_mp_Motor", "masterDpName sollte auto-generated sein (_mp_Motor)");

    // Prüfe Element-Namen
    this.assertEqual(importData.dpType.elements[1], "Speed", "Erstes Element sollte Speed sein");
    this.assertEqual(importData.dpType.elements[2], "Status", "Zweites Element sollte Status sein");
    this.assertEqual(importData.dpType.elements[3], "Running", "Drittes Element sollte Running sein");
    this.assertEqual(importData.dpType.elements[4], "Temperature", "Viertes Element sollte Temperature sein");

    // Prüfe Instance-Namen
    InstanceData inst1 = importData.instances[1];
    InstanceData inst2 = importData.instances[2];
    InstanceData inst3 = importData.instances[3];

    this.assertEqual(inst1.name, "Motor001", "Erste Instance sollte Motor001 sein");
    this.assertEqual(inst2.name, "Motor002", "Zweite Instance sollte Motor002 sein");
    this.assertEqual(inst3.name, "Motor003", "Dritte Instance sollte Motor003 sein");

    return 0;
  }

  //---------------------------------------------------------------------------
  /**
    @test Component - example2SimpleMotor: Minimal-Beispiel
   */
  public int testComponent_Example2_ParseAndExtract_ExtractsSimpleMotor()
  {
    string filePath = PROJ_PATH + "data/import/example2-simple-motor.json";
    string jsonContent;
    mapping parsedData;
    ImportData importData;

    // Phase 1: Read + Parse + Extract
    int rc = readJSONFile(filePath, jsonContent);
    this.assertEqual(rc, ERR_SUCCESS, "readJSONFile sollte erfolgreich sein");

    rc = parseJSON(jsonContent, parsedData);
    this.assertEqual(rc, ERR_SUCCESS, "parseJSON sollte erfolgreich sein");

    rc = extractImportData(parsedData, importData);
    this.assertEqual(rc, ERR_SUCCESS, "extractImportData sollte erfolgreich sein");

    // Assertions - SimpleMotor mit 2 Elementen, 1 Instance
    this.assertEqual(importData.dpType.typeName, "SimpleMotor", "dpType sollte SimpleMotor sein");
    this.assertEqual(dynlen(importData.dpType.elements), 2, "Sollte 2 Elemente haben");
    this.assertEqual(importData.instanceCount, 1, "Sollte 1 Instance haben");

    return 0;
  }

  //---------------------------------------------------------------------------
  /**
    @test Component - example3SensorNoMaster: Type ohne Master-DP
   */
  public int testComponent_Example3_ParseAndExtract_NoMasterDp()
  {
    string filePath = PROJ_PATH + "data/import/example3-sensor-no-master.json";
    string jsonContent;
    mapping parsedData;
    ImportData importData;

    // Phase 1: Read + Parse + Extract
    int rc = readJSONFile(filePath, jsonContent);
    this.assertEqual(rc, ERR_SUCCESS, "readJSONFile sollte erfolgreich sein");

    rc = parseJSON(jsonContent, parsedData);
    this.assertEqual(rc, ERR_SUCCESS, "parseJSON sollte erfolgreich sein");

    rc = extractImportData(parsedData, importData);
    this.assertEqual(rc, ERR_SUCCESS, "extractImportData sollte erfolgreich sein");

    // Assertions - TempSensor OHNE Master-DP
    this.assertEqual(importData.dpType.typeName, "TempSensor", "dpType sollte TempSensor sein");
    this.assertEqual(importData.dpType.createMasterDp, false, "createMasterDp sollte false sein");
    this.assertEqual(importData.instanceCount, 2, "Sollte 2 Instances haben");

    return 0;
  }

  //---------------------------------------------------------------------------
  /**
    @test Component - Element Types korrekt gemappt (aus echter JSON)
   */
  public int testComponent_ValidSimpleJson_ExtractTypes_MapsElementTypesCorrectly()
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

    // Assertions - Element Types sollten korrekt gemappt sein
    this.assertEqual(dynlen(importData.dpType.elementTypes), 2, "Sollte 2 Element-Types haben");
    this.assertEqual(importData.dpType.elementTypes[1], DPEL_FLOAT, "Value sollte DPEL_FLOAT sein");
    this.assertEqual(importData.dpType.elementTypes[2], DPEL_INT, "Status sollte DPEL_INT sein");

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
