// ============================================================================
// test_TypeManager_MasterDP.ctl - Tests für Master-Datenpunkt Erstellung
// ============================================================================
// Beschreibung: Testet createMasterDatapoint() Funktionalität
// ============================================================================

#uses "json-dp-handler/dptype/TypeCreator"
#uses "json-dp-handler/types/DpTypeDefinition"
#uses "json-dp-handler/utils/Constants"
#uses "classes/oaTest/OaTest"

// ----------------------------------------------------------------------------
// Test Suite
// ----------------------------------------------------------------------------
class TstTypeManagerMasterDP : OaTest
{
  //---------------------------------------------------------------------------
  /**
    @brief Setup vor JEDEM Testfall
   */
  public int beforeTc(const string &testCaseId)
  {
    // Cleanup: Lösche ALLE DPs vom Type TestMasterDP VOR dem Type selbst
    dyn_string dps = dpNames("*", "TestMasterDP");

    for (int i = 1; i <= dynlen(dps); i++)
    {
      DebugN("Deleting DP:", dps[i]);
      dpDelete(dps[i]);
    }

    // Warte auf Löschung
    delay(0, 300);

    // Jetzt Type löschen
    if (dynlen(dpTypes("TestMasterDP")) > 0)
    {
      DebugN("Deleting dpType: TestMasterDP");
      int rc = dpTypeDelete("TestMasterDP");

      if (rc != 0)
      {
        dyn_errClass err = getLastError();
        DebugN("dpTypeDelete FAILED:", rc, err);
      }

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
    // Cleanup nach jedem Test
    if (dpExists("_mp_TestMasterDP"))
    {
      // dpDelete("_mp_TestMasterDP");
    }

    if (dynlen(dpTypes("TestMasterDP")) > 0)
    {
      // dpTypeDelete("TestMasterDP");
    }

    return 0;
  }

  // --------------------------------------------------------------------------
  // Test: Master-Datenpunkt erfolgreich erstellen
  // --------------------------------------------------------------------------
  public int testCreateMasterDatapoint_Success()
  {
    // Arrange: Erstelle zuerst den dpType mit createDpType() (wie in test_TypeManager.ctl)
    mapping typeDefinition;
    typeDefinition["name"] = "TestMasterDP";

    dyn_mapping children;

    mapping child1;
    child1["name"] = "Value";
    child1["nodeType"] = "DPEL_FLOAT";
    dynAppend(children, child1);

    mapping child2;
    child2["name"] = "Status";
    child2["nodeType"] = "DPEL_INT";
    dynAppend(children, child2);

    typeDefinition["children"] = children;

    // Type erstellen mit HIGH-LEVEL Funktion aus TypeManager
    int rc = createDpType(typeDefinition);

    this.assertEqual(rc, ERR_SUCCESS, "createDpType should return ERR_SUCCESS");
    this.assertTrue(checkTypeExists("TestMasterDP"), "Type should exist after createDpType");

    // Act: Master-Datenpunkt erstellen
    rc = createMasterDatapoint("TestMasterDP");

    // Assert
    this.assertEqual(rc, ERR_SUCCESS, "createMasterDatapoint should return ERR_SUCCESS");
    this.assertTrue(dpExists("_mp_TestMasterDP"), "Master datapoint should exist");

    // Verify Elements
    this.assertTrue(dpExists("_mp_TestMasterDP.Value"), "Value element should exist");
    this.assertTrue(dpExists("_mp_TestMasterDP.Status"), "Status element should exist");

    return 0;
  }

  // --------------------------------------------------------------------------
  // Test: Master-Datenpunkt bereits vorhanden
  // --------------------------------------------------------------------------
  public int testCreateMasterDatapoint_AlreadyExists()
  {
    // Arrange: Type und Master-DP erstellen
    mapping typeDefinition;
    typeDefinition["name"] = "TestMasterDP";

    dyn_mapping children;
    mapping child1;
    child1["name"] = "Value";
    child1["nodeType"] = "DPEL_FLOAT";
    dynAppend(children, child1);

    typeDefinition["children"] = children;

    createDpType(typeDefinition);
    dpCreate("_mp_TestMasterDP", "TestMasterDP");

    // Act: Versuche nochmal zu erstellen
    int rc = createMasterDatapoint("TestMasterDP");

    // Assert
    this.assertEqual(rc, ERR_DP_EXISTS, "createMasterDatapoint should return ERR_DP_EXISTS");

    return 0;
  }

  // --------------------------------------------------------------------------
  // Test: Type existiert nicht
  // --------------------------------------------------------------------------
  public int testCreateMasterDatapoint_TypeNotExists()
  {
    // Act: Versuche Master-DP für nicht existierenden Type zu erstellen
    int rc = createMasterDatapoint("NonExistentType");

    // Assert
    this.assertEqual(rc, ERR_CONFIG_FAILED, "createMasterDatapoint should return ERR_CONFIG_FAILED");
    this.assertFalse(dpExists("_mp_NonExistentType"), "Master datapoint should not exist");

    return 0;
  }

  // --------------------------------------------------------------------------
  // Test: Master-Datenpunkt mit verschachtelter Struktur
  // --------------------------------------------------------------------------
  public int testCreateMasterDatapoint_NestedStructure()
  {
    // Arrange: Type mit verschachtelter Struktur erstellen
    mapping typeDefinition;
    typeDefinition["name"] = "TestMasterDP";

    dyn_mapping children;

    // Sensor STRUCT
    mapping sensor;
    sensor["name"] = "Sensor";
    sensor["nodeType"] = "DPEL_STRUCT";

    dyn_mapping sensorChildren;
    mapping temp;
    temp["name"] = "Temperature";
    temp["nodeType"] = "DPEL_FLOAT";
    dynAppend(sensorChildren, temp);

    mapping hum;
    hum["name"] = "Humidity";
    hum["nodeType"] = "DPEL_FLOAT";
    dynAppend(sensorChildren, hum);

    sensor["children"] = sensorChildren;
    dynAppend(children, sensor);

    // Status
    mapping status;
    status["name"] = "Status";
    status["nodeType"] = "DPEL_INT";
    dynAppend(children, status);

    typeDefinition["children"] = children;

    int rc = createDpType(typeDefinition);
    this.assertEqual(rc, ERR_SUCCESS, "createDpType should succeed");

    // Act
    rc = createMasterDatapoint("TestMasterDP");

    // Assert
    this.assertEqual(rc, ERR_SUCCESS, "createMasterDatapoint should return ERR_SUCCESS");
    this.assertTrue(dpExists("_mp_TestMasterDP"), "Master datapoint should exist");
    this.assertTrue(dpExists("_mp_TestMasterDP.Sensor"), "Sensor struct should exist");
    this.assertTrue(dpExists("_mp_TestMasterDP.Sensor.Temperature"), "Temperature element should exist");
    this.assertTrue(dpExists("_mp_TestMasterDP.Sensor.Humidity"), "Humidity element should exist");
    this.assertTrue(dpExists("_mp_TestMasterDP.Status"), "Status element should exist");

    return 0;
  }

  // --------------------------------------------------------------------------
  // Test: Prüfe Master-DP Prefix Konstante
  // --------------------------------------------------------------------------
  public int testMasterDatapoint_PrefixConstant()
  {
    // Assert
    this.assertEqual(MASTER_DP_PREFIX, "_mp_", "MASTER_DP_PREFIX should be '_mp_'");

    return 0;
  }

  // --------------------------------------------------------------------------
  // Test: checkTypeExists funktioniert korrekt
  // --------------------------------------------------------------------------
  public int testCheckTypeExists()
  {
    // Arrange: Type erstellen
    mapping typeDefinition;
    typeDefinition["name"] = "TestMasterDP";

    dyn_mapping children;
    mapping child1;
    child1["name"] = "Value";
    child1["nodeType"] = "DPEL_FLOAT";
    dynAppend(children, child1);

    typeDefinition["children"] = children;

    createDpType(typeDefinition);

    // Act & Assert
    this.assertTrue(checkTypeExists("TestMasterDP"), "Type should exist");
    this.assertFalse(checkTypeExists("NonExistentType"), "Type should not exist");

    return 0;
  }

  // --------------------------------------------------------------------------
  // Test: Master DP mit hierarchischer Struktur (neues Schema)
  // --------------------------------------------------------------------------
  public int testCreateMasterDatapoint_HierarchicalStructure()
  {
    // Arrange: DpTypeDefinition mit hierarchischer Struktur erstellen
    DpTypeDefinition typeDef;
    typeDef.typeName = "TestMasterDP";
    typeDef.createMasterDp = true;
    typeDef.masterDpName = "_mp_TestMasterDP";
    typeDef.description = "";

    // Hierarchische Elemente: General.ProductFamily, General.Type, Status
    typeDef.elements = makeDynString(
                         "General",
                         "General.ProductFamily",
                         "General.Type",
                         "Status"
                       );

    typeDef.elementTypes = makeDynInt(
                             DPEL_STRUCT,
                             DPEL_STRING,
                             DPEL_STRING,
                             DPEL_INT
                           );

    // Act: Type erstellen
    int rc = createDpTypeFromDefinition(typeDef);
    this.assertEqual(rc, ERR_SUCCESS, "createDpTypeFromDefinition should succeed");

    // Act: Master DP erstellen
    rc = createMasterDatapoint("TestMasterDP");

    // Assert
    this.assertEqual(rc, ERR_SUCCESS, "createMasterDatapoint should return ERR_SUCCESS");
    this.assertTrue(dpExists("_mp_TestMasterDP"), "Master datapoint should exist");
    this.assertTrue(dpExists("_mp_TestMasterDP.General"), "General struct should exist");
    this.assertTrue(dpExists("_mp_TestMasterDP.General.ProductFamily"), "General.ProductFamily should exist");
    this.assertTrue(dpExists("_mp_TestMasterDP.General.Type"), "General.Type should exist");
    this.assertTrue(dpExists("_mp_TestMasterDP.Status"), "Status should exist");

    return 0;
  }

  // --------------------------------------------------------------------------
  // Test: Master DP mit 3-Level Hierarchie (wie example4)
  // --------------------------------------------------------------------------
  public int testCreateMasterDatapoint_ThreeLevelHierarchy()
  {
    // Arrange: DpTypeDefinition mit 3-Level Hierarchie
    DpTypeDefinition typeDef;
    typeDef.typeName = "TestMasterDP";
    typeDef.createMasterDp = true;
    typeDef.masterDpName = "_mp_TestMasterDP";
    typeDef.description = "";

    // 3-Level: ValueMappings.Voltage.L1, ValueMappings.Voltage.L2, etc.
    typeDef.elements = makeDynString(
                         "ValueMappings",
                         "ValueMappings.Voltage",
                         "ValueMappings.Voltage.L1",
                         "ValueMappings.Voltage.L2",
                         "ValueMappings.Voltage.L3"
                       );

    typeDef.elementTypes = makeDynInt(
                             DPEL_STRUCT,
                             DPEL_STRUCT,
                             DPEL_FLOAT,
                             DPEL_FLOAT,
                             DPEL_FLOAT
                           );

    // Act: Type und Master DP erstellen
    int rc = createDpTypeFromDefinition(typeDef);
    this.assertEqual(rc, ERR_SUCCESS, "createDpTypeFromDefinition should succeed");

    rc = createMasterDatapoint("TestMasterDP");

    // Assert
    this.assertEqual(rc, ERR_SUCCESS, "createMasterDatapoint should return ERR_SUCCESS");
    this.assertTrue(dpExists("_mp_TestMasterDP.ValueMappings"), "ValueMappings should exist");
    this.assertTrue(dpExists("_mp_TestMasterDP.ValueMappings.Voltage"), "ValueMappings.Voltage should exist");
    this.assertTrue(dpExists("_mp_TestMasterDP.ValueMappings.Voltage.L1"), "ValueMappings.Voltage.L1 should exist");
    this.assertTrue(dpExists("_mp_TestMasterDP.ValueMappings.Voltage.L2"), "ValueMappings.Voltage.L2 should exist");
    this.assertTrue(dpExists("_mp_TestMasterDP.ValueMappings.Voltage.L3"), "ValueMappings.Voltage.L3 should exist");

    return 0;
  }
};

//-----------------------------------------------------------------------------
void main(...)
{
  va_list list;
  int count = va_start(list);
  TstTypeManagerMasterDP test;
  test.cla.readArguments(list, count);
  va_end(list);

  test.startAll();
}
