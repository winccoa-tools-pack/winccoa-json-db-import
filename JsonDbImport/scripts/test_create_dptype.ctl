// Test: Create dpType from hierarchical JSON
#uses "json-dp-handler/JSONImporter"
#uses "json-dp-handler/dptype/TypeCreator"
#uses "json-dp-handler/utils/Logger"

main()
{
  string filePath = getPath(SCRIPTS_REL_PATH, "../data/import/example4-complex-hierarchy.json");

  DebugN("=== Testing dpType Creation from Hierarchical JSON ===");
  DebugN("File:", filePath);
  DebugN("");

  // Import JSON
  int rc = importJSON(filePath);

  if (rc == ERR_SUCCESS)
  {
    DebugN("✓ SUCCESS: dpType 'ComplexDevice' created!");
    DebugN("");

    // Check if type exists
    if (checkTypeExists("ComplexDevice"))
    {
      DebugN("✓ Type 'ComplexDevice' exists in system");

      // Check master DP
      if (dpExists("_mp_ComplexDevice"))
      {
        DebugN("✓ Master DP '_mp_ComplexDevice' created");
      }

      // Check instances
      if (dpExists("Device001"))
      {
        DebugN("✓ Instance 'Device001' created");
      }

      if (dpExists("Device002"))
      {
        DebugN("✓ Instance 'Device002' created");
      }

      if (dpExists("Device003"))
      {
        DebugN("✓ Instance 'Device003' created");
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
