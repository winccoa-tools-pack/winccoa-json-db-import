// ============================================================================
// test_CommonConfig.ctl - Tests für Common Config (_comment, _alias, _unit, _format)
// ============================================================================
// Beschreibung: Testet setCommonConfig() mit WinCC OA spezifischen Funktionen
// API: dpSetDescription(), dpSetAlias(), dpSetUnit(), dpGetDescription(), dpGetAlias(), dpGetUnit()
// ============================================================================

#uses "json-dp-handler/config/CommonConfig"
#uses "json-dp-handler/dptype/TypeCreator"
#uses "json-dp-handler/utils/Constants"
#uses "classes/oaTest/OaTest"

// ----------------------------------------------------------------------------
// Test Suite
// ----------------------------------------------------------------------------
class TstCommonConfig : OaTest
{
  //---------------------------------------------------------------------------
  /**
    @brief Setup vor JEDEM Testfall
   */
  public int beforeTc(const string &testCaseId)
  {
    // Cleanup: Lösche Masterdatenpunkt falls vorhanden
    if (dpExists("_mp_TestCommonType"))
    {
      dpDelete("_mp_TestCommonType");
      delay(0, 200);
    }

    // Erstelle Test-DP Type falls nicht vorhanden
    if (!checkTypeExists("TestCommonType"))
    {
      mapping typeDefinition;
      typeDefinition["name"] = "TestCommonType";

      dyn_mapping children;

      mapping child1;
      child1["name"] = "Value";
      child1["nodeType"] = "DPEL_FLOAT";
      dynAppend(children, child1);

      mapping child2;
      child2["name"] = "Temperature";
      child2["nodeType"] = "DPEL_FLOAT";
      dynAppend(children, child2);

      mapping child3;
      child3["name"] = "Pressure";
      child3["nodeType"] = "DPEL_FLOAT";
      dynAppend(children, child3);

      typeDefinition["children"] = children;

      createDpType(typeDefinition);
    }

    // Erstelle Masterdatenpunkt
    createMasterDatapoint("TestCommonType");
    delay(0, 100);

    return 0;
  }

  //---------------------------------------------------------------------------
  /**
    @brief Cleanup nach JEDEM Testfall
   */
  public int afterTc(const string &testCaseId)
  {
    // Cleanup
    if (dpExists("_mp_TestCommonType"))
    {
      dpDelete("_mp_TestCommonType");
    }

    return 0;
  }

  // --------------------------------------------------------------------------
  // Test: Description setzen und lesen mit dpSetDescription/dpGetDescription
  // --------------------------------------------------------------------------
  public int testSetDescription()
  {
    // Arrange
    mapping configData;
    configData["description"] = "Test sensor for temperature measurement";

    // Act
    int rc = setCommonConfig("_mp_TestCommonType.Value", configData);

    // Assert
    this.assertEqual(rc, ERR_SUCCESS, "setCommonConfig should return ERR_SUCCESS");

    // Verify mit dpGetDescription() mit Mode -2 (nur DPE Beschreibung)
    string description;
    description = dpGetDescription("_mp_TestCommonType.Value", -2);
    this.assertEqual(description, "Test sensor for temperature measurement", "Description should be set correctly");

    return 0;
  }

  // --------------------------------------------------------------------------
  // Test: Alias setzen und lesen mit dpSetAlias/dpGetAlias
  // --------------------------------------------------------------------------
  public int testSetAlias()
  {
    // Arrange
    mapping configData;
    configData["alias"] = "TMP_SENSOR_01";

    // Act
    int rc = setCommonConfig("_mp_TestCommonType.Value", configData);

    // Assert
    this.assertEqual(rc, ERR_SUCCESS, "setCommonConfig should return ERR_SUCCESS");

    // Verify mit dpGetAlias()
    string alias;
    alias = dpGetAlias("_mp_TestCommonType.Value");
    this.assertEqual(alias, "TMP_SENSOR_01", "Alias should be set correctly");

    return 0;
  }

  // --------------------------------------------------------------------------
  // Test: Unit setzen und lesen mit dpSetUnit/dpGetUnit
  // --------------------------------------------------------------------------
  public int testSetUnit()
  {
    // Arrange
    mapping configData;
    configData["unit"] = "°C";

    // Act
    int rc = setCommonConfig("_mp_TestCommonType.Temperature", configData);

    // Assert
    this.assertEqual(rc, ERR_SUCCESS, "setCommonConfig should return ERR_SUCCESS");

    // Verify mit dpGetUnit()
    langString unit;
    unit = dpGetUnit("_mp_TestCommonType.Temperature");
    this.assertEqual(unit, "°C", "Unit should be set correctly");

    return 0;
  }

  // --------------------------------------------------------------------------
  // Test: Format setzen und lesen
  // --------------------------------------------------------------------------
  public int testSetFormat() //TODO: Fehlende Doku
  {
    // Arrange
    mapping configData;
    configData["format"] = "%.2f";

    // Act
    int rc = setCommonConfig("_mp_TestCommonType.Value", configData);

    // Assert
    this.assertEqual(rc, ERR_SUCCESS, "setCommonConfig should return ERR_SUCCESS");

    // Verify mit dpGetFormat()
    langString format;
    format = dpGetFormat("_mp_TestCommonType.Value");
    this.assertEqual(format, "%.2f", "Format should be set correctly");

    return 0;
  }

  // --------------------------------------------------------------------------
  // Test: Alle Attribute gleichzeitig setzen
  // --------------------------------------------------------------------------
  public int testSetAllCommonAttributes()
  {
    // Arrange
    mapping configData;
    configData["description"] = "Pressure measurement in reactor";
    configData["alias"] = "PRESS_REACTOR_A";
    configData["unit"] = "bar";
    configData["format"] = "%.3f";

    // Act
    int rc = setCommonConfig("_mp_TestCommonType.Pressure", configData);

    // Assert
    this.assertEqual(rc, ERR_SUCCESS, "setCommonConfig should return ERR_SUCCESS");

    // Verify all
    string description, alias;
    langString unit, format;
    description = dpGetDescription("_mp_TestCommonType.Pressure", -2);
    alias = dpGetAlias("_mp_TestCommonType.Pressure");
    unit = dpGetUnit("_mp_TestCommonType.Pressure");
    format = dpGetFormat("_mp_TestCommonType.Pressure");

    this.assertEqual(description, "Pressure measurement in reactor", "Description should be set");
    this.assertEqual(alias, "PRESS_REACTOR_A", "Alias should be set");
    this.assertEqual(unit, "bar", "Unit should be set");
    this.assertEqual(format, "%.3f", "Format should be set");

    return 0;
  }

  // --------------------------------------------------------------------------
  // Test: Leere Config (keine Attribute)
  // --------------------------------------------------------------------------
  public int testSetEmptyConfig()
  {
    // Arrange
    mapping configData; // Leer

    // Act
    int rc = setCommonConfig("_mp_TestCommonType.Value", configData);

    // Assert
    this.assertEqual(rc, ERR_SUCCESS, "setCommonConfig should succeed with empty config");

    return 0;
  }

  // --------------------------------------------------------------------------
  // Test: Nur einzelne Attribute setzen
  // --------------------------------------------------------------------------
  public int testSetPartialAttributes()
  {
    // Arrange
    mapping configData;
    configData["description"] = "Only description";

    // Act
    int rc = setCommonConfig("_mp_TestCommonType.Value", configData);

    // Assert
    this.assertEqual(rc, ERR_SUCCESS, "setCommonConfig should succeed");

    string description;
    description = dpGetDescription("_mp_TestCommonType.Value", -2);
    this.assertEqual(description, "Only description", "Description should be set");

    return 0;
  }

  // --------------------------------------------------------------------------
  // Test: Ungültiger Datenpunkt
  // --------------------------------------------------------------------------
  public int testSetConfigInvalidDatapoint()
  {
    // Arrange
    mapping configData;
    configData["description"] = "This will fail";

    // Act
    int rc = setCommonConfig("NonExistentDP.Value", configData);

    // Assert
    this.assertEqual(rc, ERR_CONFIG_FAILED, "setCommonConfig should fail for non-existent DP");

    return 0;
  }

  // --------------------------------------------------------------------------
  // Test: Attribute überschreiben
  // --------------------------------------------------------------------------
  public int testOverwriteAttributes()
  {
    // Arrange: Setze initial
    mapping configData1;
    configData1["description"] = "Initial description";
    configData1["unit"] = "m";
    setCommonConfig("_mp_TestCommonType.Value", configData1);

    // Act: Überschreibe
    mapping configData2;
    configData2["description"] = "Updated description";
    configData2["unit"] = "km";
    int rc = setCommonConfig("_mp_TestCommonType.Value", configData2);

    // Assert
    this.assertEqual(rc, ERR_SUCCESS, "setCommonConfig should succeed");

    string description;
    langString unit;
    description = dpGetDescription("_mp_TestCommonType.Value", -2);
    unit = dpGetUnit("_mp_TestCommonType.Value");

    this.assertEqual(description, "Updated description", "Description should be updated");
    this.assertEqual(unit, "km", "Unit should be updated");

    return 0;
  }

  // --------------------------------------------------------------------------
  // Test: Spezialzeichen in Description
  // --------------------------------------------------------------------------
  public int testSpecialCharactersInDescription()
  {
    // Arrange
    mapping configData;
    configData["description"] = "Sensor für Temperatur-Messung (Bereich: -40°C bis +120°C) – Halle 3";

    // Act
    int rc = setCommonConfig("_mp_TestCommonType.Temperature", configData);

    // Assert
    this.assertEqual(rc, ERR_SUCCESS, "setCommonConfig should succeed");

    string description;
    description = dpGetDescription("_mp_TestCommonType.Temperature", -2);
    this.assertEqual(description, "Sensor für Temperatur-Messung (Bereich: -40°C bis +120°C) – Halle 3",
                     "Special characters should be preserved");

    return 0;
  }

  // --------------------------------------------------------------------------
  // Test: Leere Strings
  // --------------------------------------------------------------------------
  public int testEmptyStrings()
  {
    // Arrange
    mapping configData;
    configData["description"] = "";
    configData["alias"] = "";
    configData["unit"] = "";

    // Act
    int rc = setCommonConfig("_mp_TestCommonType.Value", configData);

    // Assert
    this.assertEqual(rc, ERR_SUCCESS, "setCommonConfig should succeed with empty strings");

    string description, alias;
    langString unit;
    description = dpGetDescription("_mp_TestCommonType.Value", -2);
    alias = dpGetAlias("_mp_TestCommonType.Value");
    unit = dpGetUnit("_mp_TestCommonType.Value");

    this.assertEqual(description, "", "Description should be empty");
    this.assertEqual(alias, "", "Alias should be empty");
    this.assertEqual(unit, "", "Unit should be empty");

    return 0;
  }
};

//-----------------------------------------------------------------------------
void main(...)
{
  va_list list;
  int count = va_start(list);
  TstCommonConfig test;
  test.cla.readArguments(list, count);
  va_end(list);

  test.startAll();
}
