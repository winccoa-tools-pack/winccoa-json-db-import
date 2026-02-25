// ============================================================================
// test_OriginalConfig.ctl - Tests für _original Config
// ============================================================================
// Beschreibung: Testet setOriginalConfig() mit WinCC OA _original Attributen
// API: dpSet(), dpGet() für _original.._value, _original.._userbitX, etc.
// ============================================================================

#uses "json-dp-handler/config/OriginalConfig"
#uses "json-dp-handler/dptype/TypeCreator"
#uses "json-dp-handler/utils/Constants"
#uses "classes/oaTest/OaTest"

// ----------------------------------------------------------------------------
// Test Suite
// ----------------------------------------------------------------------------
class TstOriginalConfig : OaTest
{
  //---------------------------------------------------------------------------
  /**
    @brief Setup vor JEDEM Testfall
   */
  public int beforeTc(const string &testCaseId)
  {
    // Cleanup: Lösche Masterdatenpunkt falls vorhanden
    if (dpExists("_mp_TestOriginalType"))
    {
      dpDelete("_mp_TestOriginalType");
      delay(0, 200);
    }

    // Erstelle Test-DP Type falls nicht vorhanden
    if (!checkTypeExists("TestOriginalType"))
    {
      mapping typeDefinition;
      typeDefinition["name"] = "TestOriginalType";

      dyn_mapping children;

      mapping child1;
      child1["name"] = "Value";
      child1["nodeType"] = "DPEL_FLOAT";
      dynAppend(children, child1);

      mapping child2;
      child2["name"] = "Counter";
      child2["nodeType"] = "DPEL_INT";
      dynAppend(children, child2);

      mapping child3;
      child3["name"] = "Status";
      child3["nodeType"] = "DPEL_BOOL";
      dynAppend(children, child3);

      typeDefinition["children"] = children;

      createDpType(typeDefinition);
    }

    // Erstelle Masterdatenpunkt
    createMasterDatapoint("TestOriginalType");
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
    if (dpExists("_mp_TestOriginalType"))
    {
      //dpDelete("_mp_TestOriginalType");
    }

    return 0;
  }

  // --------------------------------------------------------------------------
  // Test: Original Value setzen und lesen
  // --------------------------------------------------------------------------
  public int testSetOriginalValue()
  {
    // Arrange
    mapping configData;
    configData["value"] = 42.5;

    // Act
    int rc = setOriginalConfig("_mp_TestOriginalType.Value", configData);

    // Assert
    this.assertEqual(rc, ERR_SUCCESS, "setOriginalConfig should return ERR_SUCCESS");

    // Verify mit dpGet()
    float value;
    dpGet("_mp_TestOriginalType.Value:_original.._value", value);
    this.assertEqual(value, 42.5, "Original value should be set correctly");

    return 0;
  }

  // --------------------------------------------------------------------------
  // Test: Integer Original Value
  // --------------------------------------------------------------------------
  public int testSetOriginalIntValue()
  {
    // Arrange
    mapping configData;
    configData["value"] = 123;

    // Act
    int rc = setOriginalConfig("_mp_TestOriginalType.Counter", configData);

    // Assert
    this.assertEqual(rc, ERR_SUCCESS, "setOriginalConfig should return ERR_SUCCESS");

    // Verify
    int value;
    dpGet("_mp_TestOriginalType.Counter:_original.._value", value);
    this.assertEqual(value, 123, "Integer original value should be set correctly");

    return 0;
  }

  // --------------------------------------------------------------------------
  // Test: Boolean Original Value
  // --------------------------------------------------------------------------
  public int testSetOriginalBoolValue()
  {
    // Arrange
    mapping configData;
    configData["value"] = true;

    // Act
    int rc = setOriginalConfig("_mp_TestOriginalType.Status", configData);

    // Assert
    this.assertEqual(rc, ERR_SUCCESS, "setOriginalConfig should return ERR_SUCCESS");

    // Verify
    bool value;
    dpGet("_mp_TestOriginalType.Status:_original.._value", value);
    this.assertEqual(value, true, "Boolean original value should be set correctly");

    return 0;
  }

  // --------------------------------------------------------------------------
  // Test: User Bits setzen
  // --------------------------------------------------------------------------
  public int testSetUserBits()
  {
    // Arrange
    mapping configData;
    configData["value"] = 100.0;
    configData["userbit2"] = true;
    configData["userbit4"] = true;
    configData["userbit8"] = true;

    // Act
    int rc = setOriginalConfig("_mp_TestOriginalType.Value", configData);

    // Assert
    this.assertEqual(rc, ERR_SUCCESS, "setOriginalConfig should return ERR_SUCCESS");

    // Verify value
    float value;
    dpGet("_mp_TestOriginalType.Value:_original.._value", value);
    this.assertEqual(value, 100.0, "Original value should be set");

    // Verify user bits
    bool bit2, bit4, bit8;
    dpGet("_mp_TestOriginalType.Value:_original.._userbit2", bit2,
          "_mp_TestOriginalType.Value:_original.._userbit4", bit4,
          "_mp_TestOriginalType.Value:_original.._userbit8", bit8);

    this.assertEqual(bit2, true, "Userbit2 should be TRUE");
    this.assertEqual(bit4, true, "Userbit4 should be TRUE");
    this.assertEqual(bit8, true, "Userbit8 should be TRUE");

    return 0;
  }

  // --------------------------------------------------------------------------
  // Test: Explizit Invalid setzen
  // --------------------------------------------------------------------------
  public int testSetExpInvalid()
  {
    // Arrange
    mapping configData;
    configData["value"] = 50.0;
    configData["exp_inv"] = true;

    // Act
    int rc = setOriginalConfig("_mp_TestOriginalType.Value", configData);

    // Assert
    this.assertEqual(rc, ERR_SUCCESS, "setOriginalConfig should return ERR_SUCCESS");

    // Verify value
    float value;
    dpGet("_mp_TestOriginalType.Value:_original.._value", value);
    this.assertEqual(value, 50.0, "Original value should be set");

    // Verify exp_inv bit
    bool expInv;
    dpGet("_mp_TestOriginalType.Value:_original.._exp_inv", expInv);
    this.assertEqual(expInv, true, "exp_inv should be TRUE");

    return 0;
  }

  // --------------------------------------------------------------------------
  // Test: Nur User Bits ohne Value
  // --------------------------------------------------------------------------
  public int testSetOnlyUserBits()
  {
    // Arrange
    mapping configData;
    configData["userbit1"] = true;
    configData["userbit3"] = false;

    // Act
    int rc = setOriginalConfig("_mp_TestOriginalType.Value", configData);

    // Assert
    this.assertEqual(rc, ERR_SUCCESS, "setOriginalConfig should succeed without value");

    // Verify user bits
    bool bit1, bit3;
    dpGet("_mp_TestOriginalType.Value:_original.._userbit1", bit1,
          "_mp_TestOriginalType.Value:_original.._userbit3", bit3);

    this.assertEqual(bit1, true, "Userbit1 should be TRUE");
    this.assertEqual(bit3, false, "Userbit3 should be FALSE");

    return 0;
  }

  // --------------------------------------------------------------------------
  // Test: Leere Config
  // --------------------------------------------------------------------------
  public int testSetEmptyConfig()
  {
    // Arrange
    mapping configData; // Leer

    // Act
    int rc = setOriginalConfig("_mp_TestOriginalType.Value", configData);

    // Assert
    this.assertEqual(rc, ERR_SUCCESS, "setOriginalConfig should succeed with empty config");

    return 0;
  }

  // --------------------------------------------------------------------------
  // Test: Ungültiger Datenpunkt
  // --------------------------------------------------------------------------
  public int testSetConfigInvalidDatapoint()
  {
    // Arrange
    mapping configData;
    configData["value"] = 99.9;

    // Act
    int rc = setOriginalConfig("NonExistentDP.Value", configData);

    // Assert
    this.assertEqual(rc, ERR_CONFIG_FAILED, "setOriginalConfig should fail for non-existent DP");

    return 0;
  }

  // --------------------------------------------------------------------------
  // Test: Wert überschreiben
  // --------------------------------------------------------------------------
  public int testOverwriteOriginalValue()
  {
    // Arrange: Setze initial
    mapping configData1;
    configData1["value"] = 10.0;
    setOriginalConfig("_mp_TestOriginalType.Value", configData1);

    // Act: Überschreibe
    mapping configData2;
    configData2["value"] = 20.0;
    int rc = setOriginalConfig("_mp_TestOriginalType.Value", configData2);

    // Assert
    this.assertEqual(rc, ERR_SUCCESS, "setOriginalConfig should succeed");

    float value;
    dpGet("_mp_TestOriginalType.Value:_original.._value", value);
    this.assertEqual(value, 20.0, "Original value should be updated");

    return 0;
  }

  // --------------------------------------------------------------------------
  // Test: Mehrere User Bits
  // --------------------------------------------------------------------------
  public int testSetMultipleUserBits()
  {
    // Arrange
    mapping configData;
    configData["value"] = 77.7;
    configData["userbit1"] = true;
    configData["userbit5"] = true;
    configData["userbit10"] = false;
    configData["userbit15"] = true;
    configData["userbit32"] = true;

    // Act
    int rc = setOriginalConfig("_mp_TestOriginalType.Value", configData);

    // Assert
    this.assertEqual(rc, ERR_SUCCESS, "setOriginalConfig should return ERR_SUCCESS");

    // Verify all bits
    bool bit1, bit5, bit10, bit15, userbit32;
    dpGet("_mp_TestOriginalType.Value:_original.._userbit1", bit1,
          "_mp_TestOriginalType.Value:_original.._userbit5", bit5,
          "_mp_TestOriginalType.Value:_original.._userbit10", bit10,
          "_mp_TestOriginalType.Value:_original.._userbit15", bit15,
          "_mp_TestOriginalType.Value:_original.._userbit32", userbit32);

    this.assertEqual(bit1, true, "Userbit1 should be TRUE");
    this.assertEqual(bit5, true, "Userbit5 should be TRUE");
    this.assertEqual(bit10, false, "Userbit10 should be FALSE");
    this.assertEqual(bit15, true, "Userbit15 should be TRUE");
    this.assertEqual(userbit32, true, "Userbit32 should be TRUE");

    return 0;
  }

  // --------------------------------------------------------------------------
  // Test: Negativer Wert
  // --------------------------------------------------------------------------
  public int testSetNegativeValue()
  {
    // Arrange
    mapping configData;
    configData["value"] = -99.99;

    // Act
    int rc = setOriginalConfig("_mp_TestOriginalType.Value", configData);

    // Assert
    this.assertEqual(rc, ERR_SUCCESS, "setOriginalConfig should return ERR_SUCCESS");

    float value;
    dpGet("_mp_TestOriginalType.Value:_original.._value", value);
    this.assertEqual(value, -99.99, "Negative value should be set correctly");

    return 0;
  }

  // --------------------------------------------------------------------------
  // Test: Null-Wert
  // --------------------------------------------------------------------------
  public int testSetZeroValue()
  {
    // Arrange
    mapping configData;
    configData["value"] = 0.0;

    // Act
    int rc = setOriginalConfig("_mp_TestOriginalType.Value", configData);

    // Assert
    this.assertEqual(rc, ERR_SUCCESS, "setOriginalConfig should return ERR_SUCCESS");

    float value;
    dpGet("_mp_TestOriginalType.Value:_original.._value", value);
    this.assertEqual(value, 0.0, "Zero value should be set correctly");

    return 0;
  }

  // --------------------------------------------------------------------------
  // Test: Active Flag setzen
  // --------------------------------------------------------------------------
  public int testSetActiveFlag()
  {
    // Arrange
    mapping configData;
    configData["value"] = 123.45;
    configData["active"] = true;

    // Act
    int rc = setOriginalConfig("_mp_TestOriginalType.Value", configData);

    // Assert
    this.assertEqual(rc, ERR_SUCCESS, "setOriginalConfig should return ERR_SUCCESS");

    // Verify value
    float value;
    dpGet("_mp_TestOriginalType.Value:_original.._value", value);
    this.assertEqual(value, 123.45, "Original value should be set");

    // Verify active flag
    bool active;
    dpGet("_mp_TestOriginalType.Value:_original.._active", active);
    this.assertEqual(active, true, "Active flag should be TRUE");

    return 0;
  }

  // --------------------------------------------------------------------------
  // Test: Active deaktivieren
  // --------------------------------------------------------------------------
  public int testSetActiveDeactivate()
  {
    // Arrange - First activate the config
    mapping configDataActivate;
    configDataActivate["value"] = 99.0;
    configDataActivate["active"] = true;

    int rc = setOriginalConfig("_mp_TestOriginalType.Value", configDataActivate);
    this.assertEqual(rc, ERR_SUCCESS, "Initial activation should succeed");

    // Now deactivate
    mapping configData;
    configData["value"] = 99.0;
    configData["active"] = false;

    // Act
    rc = setOriginalConfig("_mp_TestOriginalType.Value", configData);

    // Assert
    this.assertEqual(rc, ERR_SUCCESS, "setOriginalConfig should return ERR_SUCCESS");

    // Verify active flag
    bool active;
    dpGet("_mp_TestOriginalType.Value:_original.._active", active);
    this.assertEqual(active, false, "Active flag should be FALSE");

    return 0;
  }
};

//-----------------------------------------------------------------------------
void main(...)
{
  va_list list;
  int count = va_start(list);
  TstOriginalConfig test;
  test.cla.readArguments(list, count);
  va_end(list);

  test.startAll();
}
