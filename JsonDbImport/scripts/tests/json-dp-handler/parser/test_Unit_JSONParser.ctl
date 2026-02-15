// $License: NOLICENSE
/** Tests for the library: scripts/libs/$origLibRelPath.

  @file $relPath
  @test Unit tests for the library: scripts/libs/$origLibRelPath
  @copyright $copyright
  @author Richard
 */

//-----------------------------------------------------------------------------
// Libraries used (#uses)
//#uses "$origLibRelPathWithoutExtension" // tested object
#uses "json-dp-handler/parser/JSONParser"
#uses "json-dp-handler/utils/Constants"
#uses "classes/oaTest/OaTest"

//-----------------------------------------------------------------------------
// Variables and Constants
const string TEST_DATA_PATH = DATA_REL_PATH + "import/test/";


//-----------------------------------------------------------------------------
/** Tests for $origLibName.ctl
*/
class TstJsonParser : OaTest
{
  // //---------------------------------------------------------------------------
  // /**
  //   @test readJSONFile - Datei existiert und kann gelesen werden
  //  */
  public int testReadJSONFile_Success()
  {
    string content;
    string filePath = PROJ_PATH + TEST_DATA_PATH + "valid-simple.json";

    int rc = readJSONFile(filePath, content);

    this.assertEqual(rc, 0, "readJSONFile sollte 0 zurückgeben");
    this.assertTrue(content.length() > 0, "Content sollte nicht leer sein");
    this.assertContains(content, "\"version\"", "Content sollte 'version' enthalten");

    return 0;
  }

  //---------------------------------------------------------------------------
  /**
    @test readJSONFile - Datei existiert nicht
   */
  public int testReadJSONFile_FileNotFound()
  {
    string content;
    string filePath = PROJ_PATH + TEST_DATA_PATH + "does-not-exist.json";

    int rc = readJSONFile(filePath, content);

    this.assertEqual(rc, ERR_FILE_NOT_FOUND, "Sollte ERR_FILE_NOT_FOUND zurückgeben");
    this.assertEqual(content, "", "Content sollte leer sein");

    return 0;
  }

  //---------------------------------------------------------------------------
  /**
    @test parseJSON - Gültiges JSON parsen
   */
  public int testParseJSON_Success()
  {
    // JSON ohne escaped quotes - direkt aus File lesen
    string jsonContent;
    string filePath = PROJ_PATH + TEST_DATA_PATH + "valid-simple.json";

    int rcRead = readJSONFile(filePath, jsonContent);
    this.assertEqual(rcRead, 0, "readJSONFile sollte erfolgreich sein");

    mapping result;
    int rc = parseJSON(jsonContent, result);

    this.assertEqual(rc, 0, "parseJSON sollte 0 zurückgeben");
    this.assertTrue(mappingHasKey(result, "version"), "Mapping sollte 'version' key haben");
    this.assertEqual(result["version"], "1.0", "version sollte '1.0' sein");

    return 0;
  }

  //---------------------------------------------------------------------------
  /**
    @test parseJSON - Ungültiges JSON (Syntax Error)
   */
  public int testParseJSON_InvalidSyntax()
  {
    string jsonContent;
    string filePath = PROJ_PATH + TEST_DATA_PATH + "invalid-syntax.json";

    // Datei lesen (sollte erfolgreich sein)
    int rcRead = readJSONFile(filePath, jsonContent);
    this.assertEqual(rcRead, 0, "readJSONFile sollte erfolgreich sein");

    // Aber Parsen sollte fehlschlagen
    mapping result;
    int rc = parseJSON(jsonContent, result);

    this.assertEqual(rc, ERR_INVALID_JSON, "Sollte ERR_INVALID_JSON zurückgeben");

    return 0;
  }

  //---------------------------------------------------------------------------
  /**
    @test validateSchema - Grundstruktur valide (dpType + instances)
   */
  public int testValidateSchema_Success()
  {
    mapping data;
    data["version"] = "1.0";

    mapping dpType;
    dpType["name"] = "TestType";
    dpType["createMasterDp"] = false;
    dpType["elements"] = makeDynMapping(
                           makeMapping("name", "Value", "type", "DPEL_FLOAT")
                         );

    data["dpType"] = dpType;
    data["instances"] = makeDynMapping();

    int rc = validateJSONSchema(data);

    this.assertEqual(rc, 0, "validateSchema sollte 0 zurückgeben");

    return 0;
  }

  //---------------------------------------------------------------------------
  /**
    @test validateSchema - Version fehlt
   */
  public int testValidateSchema_MissingVersion()
  {
    mapping data;

    mapping dpType;
    dpType["name"] = "TestType";
    dpType["createMasterDp"] = false;
    dpType["elements"] = makeDynMapping(
                           makeMapping("name", "Value", "type", "DPEL_FLOAT")
                         );

    data["dpType"] = dpType;

    int rc = validateJSONSchema(data);

    this.assertEqual(rc, ERR_SCHEMA_VALIDATION, "Sollte ERR_SCHEMA_VALIDATION zurückgeben");

    return 0;
  }

  //---------------------------------------------------------------------------
  /**
    @test validateSchema - dpType fehlt
   */
  public int testValidateSchema_MissingDpType()
  {
    mapping data;
    data["version"] = "1.0";
    data["instances"] = makeDynMapping();

    int rc = validateJSONSchema(data);

    this.assertEqual(rc, ERR_SCHEMA_VALIDATION, "Sollte ERR_SCHEMA_VALIDATION zurückgeben");

    return 0;
  }

  //---------------------------------------------------------------------------
  /**
    @test validateSchema - dpType.name fehlt
   */
  public int testValidateSchema_MissingDpTypeName()
  {
    mapping data;
    data["version"] = "1.0";

    mapping dpType;
    dpType["createMasterDp"] = false;
    dpType["elements"] = makeDynMapping();

    data["dpType"] = dpType;

    int rc = validateJSONSchema(data);

    this.assertEqual(rc, ERR_SCHEMA_VALIDATION, "Sollte ERR_SCHEMA_VALIDATION zurückgeben");

    return 0;
  }

  //---------------------------------------------------------------------------
  /**
    @test validateSchema - dpType.createMasterDp fehlt
   */
  public int testValidateSchema_MissingCreateMasterDp()
  {
    mapping data;
    data["version"] = "1.0";

    mapping dpType;
    dpType["name"] = "TestType";
    dpType["elements"] = makeDynMapping();

    data["dpType"] = dpType;

    int rc = validateJSONSchema(data);

    this.assertEqual(rc, ERR_SCHEMA_VALIDATION, "Sollte ERR_SCHEMA_VALIDATION zurückgeben");

    return 0;
  }

  //---------------------------------------------------------------------------
  /**
    @test validateSchema - dpType.elements fehlt
   */
  public int testValidateSchema_MissingElements()
  {
    mapping data;
    data["version"] = "1.0";

    mapping dpType;
    dpType["name"] = "TestType";
    dpType["createMasterDp"] = false;

    data["dpType"] = dpType;

    int rc = validateJSONSchema(data);

    this.assertEqual(rc, ERR_SCHEMA_VALIDATION, "Sollte ERR_SCHEMA_VALIDATION zurückgeben");

    return 0;
  }

  //---------------------------------------------------------------------------
  /**
    @test validateSchema - dpType.elements ist leer
   */
  public int testValidateSchema_EmptyElements()
  {
    mapping data;
    data["version"] = "1.0";

    mapping dpType;
    dpType["name"] = "TestType";
    dpType["createMasterDp"] = false;
    dpType["elements"] = makeDynMapping();

    data["dpType"] = dpType;

    int rc = validateJSONSchema(data);

    this.assertEqual(rc, ERR_SCHEMA_VALIDATION, "Sollte ERR_SCHEMA_VALIDATION zurückgeben (mindestens 1 Element)");

    return 0;
  }

  //---------------------------------------------------------------------------
  /**
    @test validateSchema - DPEL_STRUCT ohne children (muss fehlschlagen)
   */
  public int testValidateSchema_StructWithoutChildren()
  {
    mapping data;
    data["version"] = "1.0";

    mapping dpType;
    dpType["name"] = "TestType";
    dpType["createMasterDp"] = false;

    // DPEL_STRUCT ohne children - sollte fehlschlagen
    dpType["elements"] = makeDynMapping(
                           makeMapping("name", "MyStruct", "type", "DPEL_STRUCT")
                         );

    data["dpType"] = dpType;

    int rc = validateJSONSchema(data);

    this.assertEqual(rc, ERR_SCHEMA_VALIDATION, "DPEL_STRUCT ohne children sollte fehlschlagen");

    return 0;
  }

  //---------------------------------------------------------------------------
  /**
    @test validateSchema - DPEL_STRUCT mit leeren children (muss fehlschlagen)
   */
  public int testValidateSchema_StructWithEmptyChildren()
  {
    mapping data;
    data["version"] = "1.0";

    mapping dpType;
    dpType["name"] = "TestType";
    dpType["createMasterDp"] = false;

    // DPEL_STRUCT mit leeren children Array - sollte fehlschlagen
    mapping structElem = makeMapping("name", "MyStruct", "type", "DPEL_STRUCT");
    structElem["children"] = makeDynMapping();

    dpType["elements"] = makeDynMapping(structElem);

    data["dpType"] = dpType;

    int rc = validateJSONSchema(data);

    this.assertEqual(rc, ERR_SCHEMA_VALIDATION, "DPEL_STRUCT mit leeren children sollte fehlschlagen");

    return 0;
  }

  //---------------------------------------------------------------------------
  /**
    @test validateSchema - DPEL_FLOAT mit children (muss fehlschlagen)
   */
  public int testValidateSchema_NonStructWithChildren()
  {
    mapping data;
    data["version"] = "1.0";

    mapping dpType;
    dpType["name"] = "TestType";
    dpType["createMasterDp"] = false;

    // DPEL_FLOAT mit children - sollte fehlschlagen
    mapping floatElem = makeMapping("name", "Value", "type", "DPEL_FLOAT");
    floatElem["children"] = makeDynMapping(
                              makeMapping("name", "Child", "type", "DPEL_INT")
                            );

    dpType["elements"] = makeDynMapping(floatElem);

    data["dpType"] = dpType;

    int rc = validateJSONSchema(data);

    this.assertEqual(rc, ERR_SCHEMA_VALIDATION, "DPEL_FLOAT mit children sollte fehlschlagen");

    return 0;
  }

  //---------------------------------------------------------------------------
  /**
    @test validateSchema - Hierarchische Struktur mit children (muss erfolgreich sein)
   */
  public int testValidateSchema_HierarchicalStructure()
  {
    mapping data;
    data["version"] = "1.0";

    mapping dpType;
    dpType["name"] = "TestType";
    dpType["createMasterDp"] = false;

    // DPEL_STRUCT mit gültigen children
    mapping structElem = makeMapping("name", "MyStruct", "type", "DPEL_STRUCT");
    structElem["children"] = makeDynMapping(
                               makeMapping("name", "Child1", "type", "DPEL_INT"),
                               makeMapping("name", "Child2", "type", "DPEL_FLOAT")
                             );

    dpType["elements"] = makeDynMapping(structElem);

    data["dpType"] = dpType;

    int rc = validateJSONSchema(data);

    this.assertEqual(rc, 0, "Hierarchische Struktur sollte gültig sein");

    return 0;
  }

  //---------------------------------------------------------------------------
  /**
    @test validateSchema - Nested DPEL_STRUCT (3 Ebenen)
   */
  public int testValidateSchema_NestedStructure()
  {
    mapping data;
    data["version"] = "1.0";

    mapping dpType;
    dpType["name"] = "TestType";
    dpType["createMasterDp"] = false;

    // Level 3: DPEL_STRUCT mit DPEL_FLOAT children
    mapping level3 = makeMapping("name", "Voltage", "type", "DPEL_STRUCT");
    level3["children"] = makeDynMapping(
                           makeMapping("name", "L1", "type", "DPEL_FLOAT"),
                           makeMapping("name", "L2", "type", "DPEL_FLOAT"),
                           makeMapping("name", "L3", "type", "DPEL_FLOAT")
                         );

    // Level 2: DPEL_STRUCT mit DPEL_STRUCT child
    mapping level2 = makeMapping("name", "ValueMappings", "type", "DPEL_STRUCT");
    level2["children"] = makeDynMapping(level3);

    // Level 1: DPEL_STRUCT
    dpType["elements"] = makeDynMapping(level2);

    data["dpType"] = dpType;

    int rc = validateJSONSchema(data);

    this.assertEqual(rc, 0, "Nested DPEL_STRUCT (3 Ebenen) sollte gültig sein");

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
  TstJsonParser test;
  test.cla.readArguments(list, count);
  va_end(list);

  test.startAll();
}
