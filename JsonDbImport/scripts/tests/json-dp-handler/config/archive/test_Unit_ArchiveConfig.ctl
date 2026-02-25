// ============================================================================
// test_Unit_ArchiveConfig.ctl - Unit Tests für ArchiveConfig (RDB)
// ============================================================================
// Beschreibung: Testet setArchiveConfig() mit dpSetTimed/dpGetPeriod
// API: dpSetTimed(), dpGetPeriod()
// ============================================================================

#uses "json-dp-handler/config/ArchiveConfig"
#uses "json-dp-handler/dptype/TypeCreator"
#uses "json-dp-handler/utils/Constants"
#uses "classes/oaTest/OaTest"

// ----------------------------------------------------------------------------
// Test Suite
// ----------------------------------------------------------------------------
class TstArchiveConfig : OaTest
{
  //---------------------------------------------------------------------------
  /**
    @brief Helper: Erstelle DP Instanz vom Master DP
   */
  private int createTestInstance(string instanceName, string typeName)
  {
    if (dpExists(instanceName))
    {
      dpDelete(instanceName);
      delay(0, 200);
    }

    string masterDp = "_mp_" + typeName;

    if (!dpExists(masterDp))
    {
      DebugN("[createTestInstance] ERROR: Master DP does not exist: " + masterDp);
      return -1;
    }

    int err; //TODO: Error Handling verbessern
    dpCopy(masterDp, instanceName, err);

    if (err != 0)
    {
      DebugN("[createTestInstance] ERROR: dpCopy failed with rc=" + err);
      return err;
    }

    delay(0, 200);
    DebugN("[createTestInstance] Created instance: " + instanceName);
    return 0;
  }

  //---------------------------------------------------------------------------
  /**
    @brief Helper: Lösche Test-Instanz
   */
  private void deleteTestInstance(string instanceName)
  {
    if (dpExists(instanceName))
    {
      //dpDelete(instanceName);
      delay(0, 200);
    }
  }

  //---------------------------------------------------------------------------
  /**
    @brief Setup VOR ALLEN Tests - wird nur EINMAL ausgeführt
   */
  public int beforeAll()
  {
    DebugN("[beforeAll] Creating test dpType once");

    // Erstelle Test-DP Type einmalig
    if (!checkTypeExists("TestArchiveType"))
    {
      mapping typeDefinition;
      typeDefinition["name"] = "TestArchiveType";
      typeDefinition["nodeType"] = "DPEL_STRUCT";

      dyn_mapping children;

      mapping child1;
      child1["name"] = "Temperature";
      child1["nodeType"] = "DPEL_FLOAT";
      dynAppend(children, child1);

      mapping child2;
      child2["name"] = "Pressure";
      child2["nodeType"] = "DPEL_FLOAT";
      dynAppend(children, child2);

      typeDefinition["children"] = children;

      int rc = createDpType(typeDefinition);
      DebugN("[beforeAll] createDpType returned: " + rc);

      if (rc != 0)
      {
        DebugN("[beforeAll] ERROR: Failed to create dpType!");
        return rc;
      }
    }

    delay(0, 200);
    DebugN("[beforeAll] Setup complete");
    return 0;
  }

  //---------------------------------------------------------------------------
  /**
    @brief Setup vor JEDEM Testfall - Master DP neu erstellen
   */
  public int beforeTc(const string &testCaseId)
  {
    DebugN("[beforeTc] Starting setup for: " + testCaseId);

    // Cleanup: Lösche Masterdatenpunkt falls vorhanden
    if (dpExists("_mp_TestArchiveType"))
    {
      DebugN("[beforeTc] Deleting existing master DP");
      dpDelete("_mp_TestArchiveType");
      delay(0, 200);
    }

    // Erstelle Masterdatenpunkt (ohne Typ zu erstellen - Typ existiert schon)
    DebugN("[beforeTc] Creating master DP");
    int rc = createMasterDatapoint("TestArchiveType");
    DebugN("[beforeTc] createMasterDatapoint returned: " + rc);

    delay(0, 200);
    DebugN("[beforeTc] Setup complete");
    return 0;
  }

  //---------------------------------------------------------------------------
  /**
    @brief Cleanup nach JEDEM Testfall
   */
  public int afterTc(const string &testCaseId)
  {
    // Cleanup nach Test - Master DP wird in beforeTc neu erstellt
    if (dpExists("_mp_TestArchiveType"))
    {
      dpDelete("_mp_TestArchiveType");
    }

    delay(0, 200);
    return 0;
  }

  //---------------------------------------------------------------------------
  /**
    @brief Cleanup NACH ALLEN Tests - wird nur EINMAL ausgeführt
   */
  public int afterAll()
  {
    DebugN("[afterAll] Cleanup after all tests");

    // Optional: Lösche Test-Typ (normalerweise nicht nötig)
    // if (checkTypeExists("TestArchiveType"))
    // {
    //   dpTypeDelete("TestArchiveType");
    // }

    return 0;
  }

  // --------------------------------------------------------------------------
  // Test: Setze Archive Config mit _NGA_G_EVENT
  // --------------------------------------------------------------------------
  public int testSetArchiveConfig_NgaEvent()
  {
    // Schritt 1: Setze Archive Config auf Master DP
    mapping configData;
    configData["_class"] = "_NGA_G_EVENT";

    int rc = setArchiveConfig("_mp_TestArchiveType.Temperature", configData);
    this.assertEqual(rc, ERR_SUCCESS, "setArchiveConfig should succeed");

    delay(0, 200);

    // Schritt 2: Erstelle Instanz (erbt Config vom Master DP)
    string instanceName = "TestDevice002";
    rc = createTestInstance(instanceName, "TestArchiveType");
    this.assertEqual(rc, 0, "Test instance should be created");

    delay(0, 200);

    // Schritt 3: Verify Config auf der Instanz
    bool archiveEnabled;
    int configType;
    string archiveClass;

    rc = dpGet(instanceName + ".Temperature:_archive.._archive", archiveEnabled,
               instanceName + ".Temperature:_archive.1._type", configType,
               instanceName + ".Temperature:_archive.1._class", archiveClass);

    this.assertEqual(rc, 0, "dpGet should succeed");
    this.assertTrue(archiveEnabled, "Archive should be enabled");
    this.assertEqual(configType, DPCONFIG_DB_ARCHIVEINFO, "Config type should be DPCONFIG_DB_ARCHIVEINFO");
    this.assertEqual(archiveClass, "_NGA_G_EVENT", "Archive class should be _NGA_G_EVENT");

    // Cleanup
    deleteTestInstance(instanceName);

    return 0;
  }

  // --------------------------------------------------------------------------
  // Test: Archive Config - Historische Daten mit dpSetTimed/dpGetPeriod
  // --------------------------------------------------------------------------
  public int testSetArchiveConfig_HistoricalDataWrite()
  {
    // Schritt 1: Setze Archive Config auf Master DP
    mapping configData;
    configData["_class"] = "_NGA_G_EVENT";

    int rc = setArchiveConfig("_mp_TestArchiveType.Temperature", configData);
    this.assertEqual(rc, ERR_SUCCESS, "Archive config should be set on master DP");

    delay(0, 300);

    // Schritt 2: Erstelle Instanz (erbt Config vom Master DP)
    string instanceName = "TestDevice001";
    rc = createTestInstance(instanceName, "TestArchiveType");
    this.assertEqual(rc, 0, "Test instance should be created");

    delay(0, 500); // Warte bis Archive Config aktiv ist

    // Schritt 3: Schreibe historische Werte mit dpSetTimed auf die Instanz
    time now = getCurrentTime();
    time past1 = now - 3600; // 1 Stunde zurück
    time past2 = now - 1800; // 30 Minuten zurück
    time past3 = now - 900;  // 15 Minuten zurück

    rc = dpSetTimed(past1, instanceName + ".Temperature", 20.5);
    this.assertEqual(rc, 0, "dpSetTimed for past1 should succeed");

    rc = dpSetTimed(past2, instanceName + ".Temperature", 21.3);
    this.assertEqual(rc, 0, "dpSetTimed for past2 should succeed");

    rc = dpSetTimed(past3, instanceName + ".Temperature", 22.1);
    this.assertEqual(rc, 0, "dpSetTimed for past3 should succeed");

    delay(0, 1000); // Warte bis Werte ins Archiv geschrieben wurden

    // Schritt 4: Lese historische Daten mit dpGetPeriod
    dyn_time timestamps;
    dyn_float values;

    rc = dpGetPeriod(past1 - 60, now, 0, instanceName + ".Temperature", timestamps, values);
    this.assertEqual(rc, 0, "dpGetPeriod should succeed");

    // Assert: Mindestens 3 Werte sollten im Archiv sein
    this.assertTrue(dynlen(timestamps) >= 3, "Should have at least 3 archived values");
    this.assertTrue(dynlen(values) >= 3, "Should have at least 3 archived values");

    // Prüfe ob die geschriebenen Werte im Archiv sind
    bool found1 = false, found2 = false, found3 = false;

    for (int i = 1; i <= dynlen(values); i++)
    {
      if (abs(values[i] - 20.5) < 0.01) found1 = true;

      if (abs(values[i] - 21.3) < 0.01) found2 = true;

      if (abs(values[i] - 22.1) < 0.01) found3 = true;
    }

    this.assertTrue(found1, "Value 20.5 should be in archive");
    this.assertTrue(found2, "Value 21.3 should be in archive");
    this.assertTrue(found3, "Value 22.1 should be in archive");

    // Cleanup
    deleteTestInstance(instanceName);

    return 0;
  }

  // --------------------------------------------------------------------------
  // Test: verifyArchiveConfig - Korrekte Config
  // --------------------------------------------------------------------------
  public int testVerifyArchiveConfig_ValidConfig()
  {
    // Schritt 1: Setze Archive Config auf Master DP
    mapping configData;
    configData["_class"] = "_NGA_G_EVENT";

    int rc = setArchiveConfig("_mp_TestArchiveType.Temperature", configData);
    this.assertEqual(rc, ERR_SUCCESS, "Archive config should be set");

    delay(0, 200);

    // Schritt 2: Erstelle Instanz
    string instanceName = "TestDevice003";
    rc = createTestInstance(instanceName, "TestArchiveType");
    this.assertEqual(rc, 0, "Test instance should be created");

    delay(0, 200);

    // Schritt 3: Verify Config auf der Instanz
    bool valid = verifyArchiveConfig(instanceName + ".Temperature");
    this.assertTrue(valid, "Archive config should be valid");

    // Cleanup
    deleteTestInstance(instanceName);

    return 0;
  }

  // --------------------------------------------------------------------------
  // Test: Fehlender Pflichtparameter _class
  // --------------------------------------------------------------------------
  public int testSetArchiveConfig_MissingClass()
  {
    // Arrange: Erstelle DP Instanz
    string instanceName = "TestDevice004";
    int rc = createTestInstance(instanceName, "TestArchiveType");
    this.assertEqual(rc, 0, "Test instance should be created");

    // Act: Versuche Config ohne _class zu setzen
    mapping configData;
    rc = setArchiveConfig(instanceName + ".Temperature", configData);

    // Assert
    this.assertEqual(rc, ERR_CONFIG_FAILED, "Should fail without _class");

    // Cleanup
    deleteTestInstance(instanceName);

    return 0;
  }
};

//-----------------------------------------------------------------------------
void main(...)
{
  va_list list;
  int count = va_start(list);
  TstArchiveConfig test;
  test.cla.readArguments(list, count);
  va_end(list);
  test.beforeAll();
  test.startAll();
}
