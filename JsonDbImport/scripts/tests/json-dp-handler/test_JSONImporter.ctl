// $License: NOLICENSE
/** Tests for the library: scripts/libs/json-dp-handler/JSONImporter.ctl

  @file test_JSONImporter.ctl
  @test Integration tests for the library: scripts/libs/json-dp-handler/JSONImporter.ctl
  @copyright $copyright
  @author Richard
 */

//-----------------------------------------------------------------------------
// Libraries used (#uses)
#uses "json-dp-handler/JSONImporter"
#uses "json-dp-handler/utils/Constants"
#uses "json-dp-handler/types/ImportData"
#uses "json-dp-handler/types/NodeData"
#uses "classes/oaTest/OaTest"

//-----------------------------------------------------------------------------
// Variables and Constants
const string TEST_DATA_PATH = DATA_REL_PATH + "import/test/";


//-----------------------------------------------------------------------------
/** Integration Tests for JSONImporter.ctl - End-to-End Orchestrator Tests
*/
class TstJsonImporter : OaTest
{
  //---------------------------------------------------------------------------
  /**
    @test End-to-End - importJSON mit valid-simple.json (Phase 1-2)
   */
  public int testImportJSON_ValidSimple_Phase1And2()
  {
    string filePath = PROJ_PATH + TEST_DATA_PATH + "valid-simple.json";

    // importJSON aufrufen (wird bei Phases 3-5 fehlschlagen, da noch nicht implementiert)
    int rc = importJSON(filePath);

    // Da Phase 3-5 noch nicht implementiert sind, erwarten wir aktuell ERR_SUCCESS
    // wenn Phase 1-2 erfolgreich durchlaufen
    // HINWEIS: Dieser Test muss angepasst werden, wenn Phase 3-5 implementiert sind
    this.assertEqual(rc, ERR_SUCCESS, "importJSON sollte ERR_SUCCESS zurückgeben (Phase 1-2)");

    return 0;
  }

  //---------------------------------------------------------------------------
  /**
    @test End-to-End - importJSON mit example1 (Phase 1-2)
   */
  public int testImportJSON_Example1_Phase1And2()
  {
    string filePath = PROJ_PATH + "data/import/example1-simple-hierarchy.json";

    // importJSON aufrufen
    int rc = importJSON(filePath);

    // Phase 1-2 sollten erfolgreich sein
    this.assertEqual(rc, ERR_SUCCESS, "importJSON sollte ERR_SUCCESS zurückgeben (Phase 1-2)");

    return 0;
  }

  //---------------------------------------------------------------------------
  /**
    @test End-to-End - importJSON mit nicht-existierender Datei
   */
  public int testImportJSON_FileNotFound()
  {
    string filePath = PROJ_PATH + TEST_DATA_PATH + "does-not-exist.json";

    // importJSON aufrufen - sollte in Phase 1 fehlschlagen
    int rc = importJSON(filePath);

    // Sollte ERR_FILE_NOT_FOUND zurückgeben
    this.assertEqual(rc, ERR_FILE_NOT_FOUND, "Sollte ERR_FILE_NOT_FOUND zurückgeben");

    return 0;
  }

  //---------------------------------------------------------------------------
  /**
    @test End-to-End - importJSON mit invalider JSON Syntax
   */
  public int testImportJSON_InvalidSyntax()
  {
    string filePath = PROJ_PATH + TEST_DATA_PATH + "invalid-syntax.json";

    // importJSON aufrufen - sollte in Phase 1 (parseJSON) fehlschlagen
    int rc = importJSON(filePath);

    // Sollte ERR_INVALID_JSON zurückgeben
    this.assertEqual(rc, ERR_INVALID_JSON, "Sollte ERR_INVALID_JSON zurückgeben");

    return 0;
  }

  //---------------------------------------------------------------------------
  /**
    @test End-to-End - importJSON mit Schema-Validierungsfehler
   */
  public int testImportJSON_InvalidSchema()
  {
    string filePath = PROJ_PATH + TEST_DATA_PATH + "invalid-schema-missing-version.json";

    // importJSON aufrufen - sollte in Phase 1 (validateJSONSchema) fehlschlagen
    int rc = importJSON(filePath);

    // Sollte ERR_SCHEMA_VALIDATION zurückgeben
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
  TstJsonImporter test;
  test.cla.readArguments(list, count);
  va_end(list);

  test.startAll();
}
