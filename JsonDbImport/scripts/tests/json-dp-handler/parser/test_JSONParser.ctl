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
  public int testParseJSON_InvalidSyntax() //TODO: Wie funktioniert das badcase handling bei jsonDecode..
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
    @test validateSchema - Grundstruktur valide
   */
  public int testValidateSchema_Success()
  {
    mapping data;
    data["version"] = "1.0";
    data["metadata"] = makeMapping("createMasterDp", false);
    data["nodes"] = makeDynMapping();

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
    data["metadata"] = makeMapping("createMasterDp", false);
    data["nodes"] = makeDynMapping();

    int rc = validateJSONSchema(data);

    this.assertEqual(rc, ERR_SCHEMA_VALIDATION, "Sollte ERR_SCHEMA_VALIDATION zurückgeben");

    return 0;
  }

  //---------------------------------------------------------------------------
  /**
    @test validateSchema - Nodes fehlt
   */
  public int testValidateSchema_MissingNodes()
  {
    mapping data;
    data["version"] = "1.0";
    data["metadata"] = makeMapping("createMasterDp", false);

    int rc = validateJSONSchema(data);

    this.assertEqual(rc, ERR_SCHEMA_VALIDATION, "Sollte ERR_SCHEMA_VALIDATION zurückgeben");

    return 0;
  }

  //---------------------------------------------------------------------------
  /**
    @test validateSchema - Metadata fehlt
   */
  public int testValidateSchema_MissingMetadata()
  {
    mapping data;
    data["version"] = "1.0";
    data["nodes"] = makeDynMapping();

    int rc = validateJSONSchema(data);

    this.assertEqual(rc, ERR_SCHEMA_VALIDATION, "Sollte ERR_SCHEMA_VALIDATION zurückgeben");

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
