// Debug Script für Archive Config

#uses "json-dp-handler/config/ArchiveConfig"
#uses "json-dp-handler/dptype/TypeCreator"
#uses "json-dp-handler/utils/Constants"

main()
{
  DebugN("=== Debug Archive Config ===");

  // 1. Check if type exists
  if (!checkTypeExists("TestArchiveType"))
  {
    DebugN("Creating TestArchiveType...");
    mapping typeDefinition;
    typeDefinition["name"] = "TestArchiveType";
    typeDefinition["nodeType"] = "DPEL_STRUCT";

    dyn_mapping children;
    mapping child1;
    child1["name"] = "Temperature";
    child1["nodeType"] = "DPEL_FLOAT";
    dynAppend(children, child1);

    typeDefinition["children"] = children;
    createDpType(typeDefinition);
    delay(0, 500);
  }

  // 2. Check if master DP exists
  if (!dpExists("_mp_TestArchiveType"))
  {
    DebugN("Creating master DP...");
    createMasterDatapoint("TestArchiveType");
    delay(0, 500);
  }

  DebugN("Master DP exists: " + dpExists("_mp_TestArchiveType"));

  // 3. Try to set archive config
  DebugN("Setting archive config...");
  DebugN("DPCONFIG_DB_ARCHIVEINFO = " + DPCONFIG_DB_ARCHIVEINFO);

  mapping configData;
  configData["_class"] = "_NGA_G_EVENT";

  int rc = setArchiveConfig("_mp_TestArchiveType.Temperature", configData);
  DebugN("setArchiveConfig returned: " + rc);

  if (rc == 0)
  {
    DebugN("SUCCESS!");

    // Verify
    delay(0, 200);
    bool archiveEnabled;
    int configType;
    string archiveClass;

    int rc2 = dpGet("_mp_TestArchiveType.Temperature:_archive.._archive", archiveEnabled,
                    "_mp_TestArchiveType.Temperature:_archive.1._type", configType,
                    "_mp_TestArchiveType.Temperature:_archive.1._class", archiveClass);

    DebugN("Verification dpGet rc: " + rc2);
    DebugN("Archive enabled: " + archiveEnabled);
    DebugN("Config type: " + configType);
    DebugN("Archive class: " + archiveClass);
  }
  else
  {
    DebugN("FAILED!");
  }
}
