// ============================================================================
// test_Component_CommonConfig.ctl - Component Tests für CommonConfig
// ============================================================================
// Beschreibung: Komponententests für CommonConfig Integration mit dpType
//               und Master DP Erstellung
// ============================================================================

#uses "classes/oaTest/OaTest"
#uses "json-dp-handler/utils/Constants"
#uses "json-dp-handler/parser/JSONParser"
#uses "json-dp-handler/dptype/TypeCreator"
#uses "json-dp-handler/config/CommonConfig"
#uses "json-dp-handler/config/ConfigManager"
#uses "json-dp-handler/JSONImporter"

// ----------------------------------------------------------------------------
// Test Fixture
// ----------------------------------------------------------------------------
class TstComponentCommonConfig : OaTest
{
  public int beforeTc(const string &testCaseId)
  {
    // Cleanup vor jedem Test
    if (dpExists("_mp_TestConfigType"))
    {
      dpDelete("_mp_TestConfigType");
      delay(0, 200);
    }

    if (checkTypeExists("TestConfigType"))
    {
      dpTypeDelete("TestConfigType");
      delay(0, 200);
    }

    return 0;
  }

  public int afterTc(const string &testCaseId)
  {
    // Cleanup nach jedem Test
    if (dpExists("_mp_TestConfigType"))
    {
      dpDelete("_mp_TestConfigType");
    }

    if (checkTypeExists("TestConfigType"))
    {
      dpTypeDelete("TestConfigType");
    }

    return 0;
  }

  // --------------------------------------------------------------------------
  // Test: DefaultConfigs auf Master DP anwenden (inkl. _common)
  // --------------------------------------------------------------------------
  public int testComponent_ApplyDefaultConfigs_WithCommonConfig()
  {
    // Arrange: dpType typeDefinition (mapping format für createDpType)
    mapping typeDefinition;
    typeDefinition["name"] = "TestConfigType";
    typeDefinition["nodeType"] = "DPEL_STRUCT";

    // General struct mit 2 children
    mapping generalChild;
    generalChild["name"] = "General";
    generalChild["nodeType"] = "DPEL_STRUCT";

    dyn_mapping generalChildren;

    mapping prodFamilyChild;
    prodFamilyChild["name"] = "ProductFamily";
    prodFamilyChild["nodeType"] = "DPEL_STRING";
    dynAppend(generalChildren, prodFamilyChild);

    mapping deviceTypeChild;
    deviceTypeChild["name"] = "DeviceType";
    deviceTypeChild["nodeType"] = "DPEL_STRING";
    dynAppend(generalChildren, deviceTypeChild);

    generalChild["children"] = generalChildren;

    // Value element
    mapping valueChild;
    valueChild["name"] = "Value";
    valueChild["nodeType"] = "DPEL_FLOAT";

    // Alle children zum typeDefinition hinzufügen
    dyn_mapping children;
    dynAppend(children, generalChild);
    dynAppend(children, valueChild);
    typeDefinition["children"] = children;

    // dpType erstellen mit TypeCreator Helper
    int rc = createDpType(typeDefinition);
    this.assertEqual(rc, ERR_SUCCESS, "dpType creation should succeed");

    // Master DP erstellen
    rc = createMasterDatapoint("TestConfigType");
    this.assertEqual(rc, ERR_SUCCESS, "Master DP creation should succeed");

    delay(0, 200);

    // JSON für applyDefaultConfigsToMasterDp
    string jsonContent = "{"
                         "  \"version\": \"1.0\","
                         "  \"dpType\": {"
                         "    \"name\": \"TestConfigType\","
                         "    \"createMasterDp\": true,"
                         "    \"elements\": ["
                         "      {"
                         "        \"name\": \"General\","
                         "        \"type\": \"DPEL_STRUCT\","
                         "        \"children\": ["
                         "          {"
                         "            \"name\": \"ProductFamily\","
                         "            \"type\": \"DPEL_STRING\","
                         "            \"defaultConfigs\": {"
                         "              \"_common\": {"
                         "                \"description\": \"Product family identifier\","
                         "                \"alias\": \"PROD_FAMILY\""
                         "              }"
                         "            }"
                         "          },"
                         "          {"
                         "            \"name\": \"DeviceType\","
                         "            \"type\": \"DPEL_STRING\","
                         "            \"defaultConfigs\": {"
                         "              \"_common\": {"
                         "                \"description\": \"Device type code\""
                         "              }"
                         "            }"
                         "          }"
                         "        ]"
                         "      },"
                         "      {"
                         "        \"name\": \"Value\","
                         "        \"type\": \"DPEL_FLOAT\","
                         "        \"defaultConfigs\": {"
                         "          \"_common\": {"
                         "            \"description\": \"Main measurement value\","
                         "            \"unit\": \"V\","
                         "            \"format\": \"%.2f\""
                         "          }"
                         "        }"
                         "      }"
                         "    ]"
                         "  }"
                         "}";

    // Parse JSON
    anytype parsedData;
    rc = parseJSON(jsonContent, parsedData);
    this.assertEqual(rc, ERR_SUCCESS, "JSON parsing should succeed");

    // Act: DefaultConfigs anwenden
    rc = applyDefaultConfigsToMasterDp("TestConfigType", parsedData);

    // Assert: Funktion sollte erfolgreich sein
    this.assertEqual(rc, ERR_SUCCESS, "applyDefaultConfigsToMasterDp should succeed");

    delay(0, 200);

    // Verify: _common configs für General.ProductFamily
    string description = dpGetDescription("_mp_TestConfigType.General.ProductFamily", -2);
    string alias = dpGetAlias("_mp_TestConfigType.General.ProductFamily");

    this.assertEqual(description, "Product family identifier",
                     "ProductFamily description should be set");
    this.assertEqual(alias, "PROD_FAMILY",
                     "ProductFamily alias should be set");

    // Verify: _common configs für General.DeviceType
    description = dpGetDescription("_mp_TestConfigType.General.DeviceType", -2);

    this.assertEqual(description, "Device type code",
                     "DeviceType description should be set");

    // Verify: _common configs für Value
    description = dpGetDescription("_mp_TestConfigType.Value", -2);
    langString unit = dpGetUnit("_mp_TestConfigType.Value");
    string format = dpGetFormat("_mp_TestConfigType.Value");

    this.assertEqual(description, "Main measurement value",
                     "Value description should be set");
    this.assertEqual(unit, "V",
                     "Value unit should be set");
    this.assertEqual(format, "%.2f",
                     "Value format should be set");

    return 0;
  }

  // --------------------------------------------------------------------------
  // Test: Kompletter Workflow mit example4-complex-hierarchy.json
  // --------------------------------------------------------------------------
  public int testComponent_CompleteWorkflow_Example4Integration()
  {
    // Arrange: Cleanup ComplexDevice falls vorhanden
    dyn_string dps = dpNames("*", "ComplexDevice");

    for (int i = 1; i <= dynlen(dps); i++)
    {
      dpDelete(dps[i]);
    }

    delay(0, 300);

    if (checkTypeExists("ComplexDevice"))
    {
      dpTypeDelete("ComplexDevice");
      delay(0, 200);
    }

    // Act: Führe kompletten Import durch (wie JSONImporter)
    string filePath = getPath(SCRIPTS_REL_PATH, "../data/import/example4-complex-hierarchy.json");
    int rc = importJSON(filePath);

    // Assert: Import sollte erfolgreich sein
    this.assertEqual(rc, ERR_SUCCESS, "importJSON should succeed");

    delay(0, 300);

    // Verify: dpType und Master DP existieren
    this.assertTrue(checkTypeExists("ComplexDevice"), "ComplexDevice type should exist");
    this.assertTrue(dpExists("_mp_ComplexDevice"), "Master DP should exist");

    // Verify: _common configs für General.ProductFamily
    string description = dpGetDescription("_mp_ComplexDevice.General.ProductFamily", -2);
    string alias = dpGetAlias("_mp_ComplexDevice.General.ProductFamily");

    this.assertEqual(description, "Manufacturer product family identifier",
                     "ProductFamily description should be set from JSON");
    this.assertEqual(alias, "PROD_FAMILY",
                     "ProductFamily alias should be set from JSON");

    // Verify: _common configs für General.DeviceType
    description = dpGetDescription("_mp_ComplexDevice.General.DeviceType", -2);
    alias = dpGetAlias("_mp_ComplexDevice.General.DeviceType");

    this.assertEqual(description, "Specific device type code",
                     "DeviceType description should be set from JSON");
    this.assertEqual(alias, "DEVICE_TYPE",
                     "DeviceType alias should be set from JSON");

    // Verify: _common configs für ValueMappings.Voltage.L1 (3-level hierarchy)
    description = dpGetDescription("_mp_ComplexDevice.ValueMappings.Voltage.L1", -2);
    alias = dpGetAlias("_mp_ComplexDevice.ValueMappings.Voltage.L1");
    langString unit = dpGetUnit("_mp_ComplexDevice.ValueMappings.Voltage.L1");
    string format = dpGetFormat("_mp_ComplexDevice.ValueMappings.Voltage.L1");

    this.assertEqual(description, "Voltage measurement Phase L1",
                     "L1 description should be set from JSON");
    this.assertEqual(alias, "VOLT_L1",
                     "L1 alias should be set from JSON");
    this.assertEqual(unit, "V",
                     "L1 unit should be set from JSON");
    this.assertEqual(format, "%.2f",
                     "L1 format should be set from JSON");

    // Cleanup
    if (dpExists("_mp_ComplexDevice"))
    {
      dpDelete("_mp_ComplexDevice");
    }

    delay(0, 200);

    if (checkTypeExists("ComplexDevice"))
    {
      dpTypeDelete("ComplexDevice");
    }

    return 0;
  }

  // --------------------------------------------------------------------------
  // Test: DefaultConfigs 3-Level Hierarchie (wie example4)
  // --------------------------------------------------------------------------
  public int testComponent_ApplyDefaultConfigs_ThreeLevelHierarchy()
  {
    // Arrange: 3-Level Struktur - ValueMappings.Voltage.L1
    mapping typeDefinition;
    typeDefinition["name"] = "TestConfigType";
    typeDefinition["nodeType"] = "DPEL_STRUCT";

    // ValueMappings (level 1)
    mapping valueMappings;
    valueMappings["name"] = "ValueMappings";
    valueMappings["nodeType"] = "DPEL_STRUCT";

    // Voltage (level 2)
    mapping voltage;
    voltage["name"] = "Voltage";
    voltage["nodeType"] = "DPEL_STRUCT";

    // L1 (level 3)
    mapping l1;
    l1["name"] = "L1";
    l1["nodeType"] = "DPEL_FLOAT";

    dyn_mapping voltageChildren;
    dynAppend(voltageChildren, l1);
    voltage["children"] = voltageChildren;

    dyn_mapping valueMappingsChildren;
    dynAppend(valueMappingsChildren, voltage);
    valueMappings["children"] = valueMappingsChildren;

    dyn_mapping topChildren;
    dynAppend(topChildren, valueMappings);
    typeDefinition["children"] = topChildren;

    int rc = createDpType(typeDefinition);
    this.assertEqual(rc, ERR_SUCCESS, "dpType creation should succeed");

    // Master DP erstellen
    rc = createMasterDatapoint("TestConfigType");
    this.assertEqual(rc, ERR_SUCCESS, "Master DP creation should succeed");

    delay(0, 200);

    // JSON mit defaultConfigs
    string jsonContent = "{"
                         "  \"version\": \"1.0\","
                         "  \"dpType\": {"
                         "    \"name\": \"TestConfigType\","
                         "    \"createMasterDp\": true,"
                         "    \"elements\": ["
                         "      {"
                         "        \"name\": \"ValueMappings\","
                         "        \"type\": \"DPEL_STRUCT\","
                         "        \"children\": ["
                         "          {"
                         "            \"name\": \"Voltage\","
                         "            \"type\": \"DPEL_STRUCT\","
                         "            \"children\": ["
                         "              {"
                         "                \"name\": \"L1\","
                         "                \"type\": \"DPEL_FLOAT\","
                         "                \"defaultConfigs\": {"
                         "                  \"_common\": {"
                         "                    \"description\": \"Voltage L1\","
                         "                    \"unit\": \"V\""
                         "                  }"
                         "                }"
                         "              }"
                         "            ]"
                         "          }"
                         "        ]"
                         "      }"
                         "    ]"
                         "  }"
                         "}";

    // Parse JSON
    anytype parsedData;
    rc = parseJSON(jsonContent, parsedData);
    this.assertEqual(rc, ERR_SUCCESS, "JSON parsing should succeed");

    // Act: DefaultConfigs anwenden
    rc = applyDefaultConfigsToMasterDp("TestConfigType", parsedData);

    // Assert
    this.assertEqual(rc, ERR_SUCCESS, "applyDefaultConfigsToMasterDp should succeed");

    delay(0, 200);

    // Verify: _common configs für 3-level hierarchy
    string description = dpGetDescription("_mp_TestConfigType.ValueMappings.Voltage.L1", -2);
    langString unit = dpGetUnit("_mp_TestConfigType.ValueMappings.Voltage.L1");

    this.assertEqual(description, "Voltage L1",
                     "L1 description should be set");
    this.assertEqual(unit, "V",
                     "L1 unit should be set");

    return 0;
  }

  // --------------------------------------------------------------------------
  // Test: Keine defaultConfigs (sollte nicht fehlschlagen)
  // --------------------------------------------------------------------------
  public int testComponent_ApplyDefaultConfigs_NoConfigs()
  {
    // Arrange: dpType erstellen
    mapping typeDefinition;
    typeDefinition["name"] = "TestConfigType";
    typeDefinition["nodeType"] = "DPEL_STRUCT";

    dyn_mapping children;
    mapping valueChild;
    valueChild["name"] = "Value";
    valueChild["nodeType"] = "DPEL_FLOAT";
    dynAppend(children, valueChild);

    typeDefinition["children"] = children;

    int rc = createDpType(typeDefinition);
    this.assertEqual(rc, ERR_SUCCESS, "dpType creation should succeed");

    // Master DP erstellen
    rc = createMasterDatapoint("TestConfigType");
    this.assertEqual(rc, ERR_SUCCESS, "Master DP creation should succeed");

    delay(0, 200);

    // JSON ohne defaultConfigs
    string jsonContent = "{"
                         "  \"version\": \"1.0\","
                         "  \"dpType\": {"
                         "    \"name\": \"TestConfigType\","
                         "    \"createMasterDp\": true,"
                         "    \"elements\": ["
                         "      {"
                         "        \"name\": \"Value\","
                         "        \"type\": \"DPEL_FLOAT\""
                         "      }"
                         "    ]"
                         "  }"
                         "}";

    // Parse JSON
    anytype parsedData;
    rc = parseJSON(jsonContent, parsedData);
    this.assertEqual(rc, ERR_SUCCESS, "JSON parsing should succeed");

    // Act: DefaultConfigs anwenden (keine vorhanden)
    rc = applyDefaultConfigsToMasterDp("TestConfigType", parsedData);

    // Assert: Sollte erfolgreich sein (keine Configs = kein Fehler)
    this.assertEqual(rc, ERR_SUCCESS,
                     "applyDefaultConfigsToMasterDp should succeed even without configs");

    return 0;
  }
};

//-----------------------------------------------------------------------------
void main(...)
{
  va_list list;
  int count = va_start(list);
  TstComponentCommonConfig test;
  test.cla.readArguments(list, count);
  va_end(list);

  test.startAll();
}
