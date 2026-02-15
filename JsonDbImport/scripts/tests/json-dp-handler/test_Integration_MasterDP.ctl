// Integration Test: Complete Import with Master DP Creation
#uses "json-dp-handler/JSONImporter"
#uses "json-dp-handler/dptype/TypeCreator"
#uses "json-dp-handler/utils/Logger"
#uses "classes/oaTest/OaTest"

//-----------------------------------------------------------------------------
/** Integration Tests - Complete Import Flow with Master DP
*/
class TstIntegrationMasterDP : OaTest
{
  //---------------------------------------------------------------------------
  /**
    @brief Setup vor JEDEM Testfall
   */
  public int beforeTc(const string &testCaseId)
  {
    // Cleanup: Lösche ALLE DPs vom Type ComplexDevice VOR dem Type selbst
    dyn_string dps = dpNames("*", "ComplexDevice");

    for (int i = 1; i <= dynlen(dps); i++)
    {
      DebugN("Deleting DP:", dps[i]);
      dpDelete(dps[i]);
    }

    delay(0, 300);

    // Jetzt Type löschen
    if (dynlen(dpTypes("ComplexDevice")) > 0)
    {
      DebugN("Deleting dpType: ComplexDevice");
      dpTypeDelete("ComplexDevice");
      delay(0, 200);
    }

    return 0;
  }

  //---------------------------------------------------------------------------
  /**
    @brief Cleanup nach JEDEM Testfall
   */
  public int afterTc(const string &testCaseId)
  {
    // Cleanup bleibt für Inspektion
    return 0;
  }

  //---------------------------------------------------------------------------
  /**
    @test Integration - Example4 Import mit Master DP
   */
  public int testIntegration_Example4_CreatesTypeAndMasterDP()
  {
    // Arrange
    string filePath = getPath(SCRIPTS_REL_PATH, "../data/import/example4-complex-hierarchy.json");

    // Act
    int rc = importJSON(filePath);

    // Assert
    this.assertEqual(rc, ERR_SUCCESS, "importJSON should return ERR_SUCCESS");

    // Verify dpType exists
    this.assertTrue(checkTypeExists("ComplexDevice"), "dpType 'ComplexDevice' should exist");

    // Verify Master DP exists
    this.assertTrue(dpExists("_mp_ComplexDevice"), "Master DP '_mp_ComplexDevice' should exist");

    // Verify hierarchical structure - Level 1
    this.assertTrue(dpExists("_mp_ComplexDevice.General"), "General struct should exist");
    this.assertTrue(dpExists("_mp_ComplexDevice.ValueMappings"), "ValueMappings struct should exist");
    this.assertTrue(dpExists("_mp_ComplexDevice.Result"), "Result struct should exist");

    // Verify hierarchical structure - Level 2
    this.assertTrue(dpExists("_mp_ComplexDevice.General.ProductFamily"), "General.ProductFamily should exist");
    this.assertTrue(dpExists("_mp_ComplexDevice.General.DeviceType"), "General.DeviceType should exist");

    this.assertTrue(dpExists("_mp_ComplexDevice.ValueMappings.Voltage"), "ValueMappings.Voltage should exist");
    this.assertTrue(dpExists("_mp_ComplexDevice.ValueMappings.Current"), "ValueMappings.Current should exist");
    this.assertTrue(dpExists("_mp_ComplexDevice.ValueMappings.Temperature"), "ValueMappings.Temperature should exist");

    this.assertTrue(dpExists("_mp_ComplexDevice.Result.HealthValue"), "Result.HealthValue should exist");
    this.assertTrue(dpExists("_mp_ComplexDevice.Result.HealthMsg"), "Result.HealthMsg should exist");
    this.assertTrue(dpExists("_mp_ComplexDevice.Result.HealthState"), "Result.HealthState should exist");

    // Verify hierarchical structure - Level 3 (deepest)
    this.assertTrue(dpExists("_mp_ComplexDevice.ValueMappings.Voltage.L1"), "ValueMappings.Voltage.L1 should exist");
    this.assertTrue(dpExists("_mp_ComplexDevice.ValueMappings.Voltage.L2"), "ValueMappings.Voltage.L2 should exist");
    this.assertTrue(dpExists("_mp_ComplexDevice.ValueMappings.Voltage.L3"), "ValueMappings.Voltage.L3 should exist");

    this.assertTrue(dpExists("_mp_ComplexDevice.ValueMappings.Current.L1"), "ValueMappings.Current.L1 should exist");
    this.assertTrue(dpExists("_mp_ComplexDevice.ValueMappings.Current.L2"), "ValueMappings.Current.L2 should exist");
    this.assertTrue(dpExists("_mp_ComplexDevice.ValueMappings.Current.L3"), "ValueMappings.Current.L3 should exist");

    this.assertTrue(dpExists("_mp_ComplexDevice.ValueMappings.Temperature.L1"), "ValueMappings.Temperature.L1 should exist");
    this.assertTrue(dpExists("_mp_ComplexDevice.ValueMappings.Temperature.L2"), "ValueMappings.Temperature.L2 should exist");
    this.assertTrue(dpExists("_mp_ComplexDevice.ValueMappings.Temperature.L3"), "ValueMappings.Temperature.L3 should exist");

    return 0;
  }

  //---------------------------------------------------------------------------
  /**
    @test Integration - Type ohne Master DP (createMasterDp = false)
   */
  public int testIntegration_NoMasterDP_SkipsMasterCreation()
  {
    // Arrange
    string filePath = getPath(SCRIPTS_REL_PATH, "../data/import/example3-sensor-no-master.json");

    // Act
    int rc = importJSON(filePath);

    // Assert
    this.assertEqual(rc, ERR_SUCCESS, "importJSON should return ERR_SUCCESS");

    // Verify dpType exists
    this.assertTrue(checkTypeExists("TempSensor"), "dpType 'TempSensor' should exist");

    // Verify Master DP does NOT exist
    this.assertFalse(dpExists("_mp_TempSensor"), "Master DP '_mp_TempSensor' should NOT exist (createMasterDp=false)");

    return 0;
  }
};

//-----------------------------------------------------------------------------
void main(...)
{
  va_list list;
  int count = va_start(list);
  TstIntegrationMasterDP test;
  test.cla.readArguments(list, count);
  va_end(list);

  test.startAll();
}
