// Test: Create dpType from hierarchical JSON
#uses "json-dp-handler/JSONImporter"
#uses "json-dp-handler/dptype/TypeCreator"
#uses "json-dp-handler/utils/Logger"

main()
{
  string filePath = getPath(SCRIPTS_REL_PATH, "../data/import/example4-switchgear-complex.json");

  DebugN("=== Testing dpType Creation from Hierarchical JSON ===");
  DebugN("File:", filePath);
  DebugN("");

  // Import JSON
  int rc = importJSON(filePath);

  if (rc == ERR_SUCCESS)
  {
    DebugN("✓ SUCCESS: dpType 'Switchgear' created!");
    DebugN("");

    // Check if type exists
    if (checkTypeExists("Switchgear"))
    {
      DebugN("✓ Type 'Switchgear' exists in system");

      // Check master DP
      if (dpExists("_mp_Switchgear"))
      {
        DebugN("✓ Master DP '_mp_Switchgear' created");
      }

      // Check instances
      if (dpExists("SW_AIS_CC"))
      {
        DebugN("✓ Instance 'SW_AIS_CC' created");
      }

      if (dpExists("SW_GIS_CB"))
      {
        DebugN("✓ Instance 'SW_GIS_CB' created");
      }

      if (dpExists("SW_GIS_BC"))
      {
        DebugN("✓ Instance 'SW_GIS_BC' created");
      }

      DebugN("");
      DebugN("Checking hierarchical structure:");

      // Test hierarchical access
      string val;

      if (dpExists("_mp_Switchgear.General.ProductFamily"))
      {
        DebugN("✓ Element '_mp_Switchgear.General.ProductFamily' exists");
      }

      if (dpExists("_mp_Switchgear.ValueMappings.Voltage.L1"))
      {
        DebugN("✓ Element '_mp_Switchgear.ValueMappings.Voltage.L1' exists");
      }

      if (dpExists("_mp_Switchgear.Result.HealthValue"))
      {
        DebugN("✓ Element '_mp_Switchgear.Result.HealthValue' exists");
      }
    }
  }
  else
  {
    DebugN("✗ FAILED with error code:", rc);
  }

  DebugN("");
  DebugN("=== Test Complete ===");
}
