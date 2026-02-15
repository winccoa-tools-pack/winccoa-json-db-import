// $License: NOLICENSE
/** Tests for TypeManager.ctl

  @file $relPath
  @test Unit tests for the library: scripts/libs/json-importer/TypeManager
  @copyright $copyright
  @author Richard
 */

//-----------------------------------------------------------------------------
// Libraries used (#uses)
#uses "json-dp-handler/dptype/TypeCreator"
#uses "json-dp-handler/utils/Constants"
#uses "classes/oaTest/OaTest"

//-----------------------------------------------------------------------------
// Variables and Constants
const string TEST_TYPE_NAME = "TestSensorType";
const string TEST_DP_PREFIX = "TestTypeManager_";

//-----------------------------------------------------------------------------
/** Tests for TypeManager.ctl
*/
class TstTestTypeManager : OaTest
{
  //---------------------------------------------------------------------------
  /**
    @test mapElementType - Gültige Typen mappen
   */
  public int testMapElementType_ValidTypes()
  {
    this.assertEqual(mapElementType("DPEL_FLOAT"), DPEL_FLOAT, "DPEL_FLOAT sollte 22 sein");
    this.assertEqual(mapElementType("DPEL_INT"), DPEL_INT, "DPEL_INT sollte 21 sein");
    this.assertEqual(mapElementType("DPEL_BOOL"), DPEL_BOOL, "DPEL_BOOL sollte 23 sein");
    this.assertEqual(mapElementType("DPEL_STRING"), DPEL_STRING, "DPEL_STRING sollte 25 sein");
    this.assertEqual(mapElementType("DPEL_TIME"), DPEL_TIME, "DPEL_TIME sollte 26 sein");
    this.assertEqual(mapElementType("DPEL_UINT"), DPEL_UINT, "DPEL_UINT sollte 20 sein");
    this.assertEqual(mapElementType("DPEL_STRUCT"), DPEL_STRUCT, "DPEL_STRUCT sollte 1 sein");

    return 0;
  }

  //---------------------------------------------------------------------------
  /**
    @test mapElementType - Dynamic Types mappen
   */
  public int testMapElementType_DynamicTypes()
  {
    this.assertEqual(mapElementType("DPEL_DYN_FLOAT"), DPEL_DYN_FLOAT, "DPEL_DYN_FLOAT sollte 6 sein");
    this.assertEqual(mapElementType("DPEL_DYN_INT"), DPEL_DYN_INT, "DPEL_DYN_INT sollte 5 sein");
    this.assertEqual(mapElementType("DPEL_DYN_BOOL"), DPEL_DYN_BOOL, "DPEL_DYN_BOOL sollte 7 sein");
    this.assertEqual(mapElementType("DPEL_DYN_STRING"), DPEL_DYN_STRING, "DPEL_DYN_STRING sollte 9 sein");

    return 0;
  }

  //---------------------------------------------------------------------------
  /**
    @test mapElementType - Ungültiger Typ
   */
  public int testMapElementType_InvalidType()
  {
    int result = mapElementType("INVALID_TYPE");
    this.assertEqual(result, -1, "Ungültiger Typ sollte -1 zurückgeben");

    return 0;
  }

  //---------------------------------------------------------------------------
  /**
    @test buildTypeStructureFromNode - Einfache Struktur
   */
  public int testBuildTypeStructureFromNode_SimpleStructure()
  {
    mapping node;
    node["name"] = "TestType";
    node["nodeType"] = "DPEL_STRUCT";

    dyn_mapping children;

    mapping child1;
    child1["name"] = "Value";
    child1["nodeType"] = "DPEL_FLOAT";
    dynAppend(children, child1);

    mapping child2;
    child2["name"] = "Status";
    child2["nodeType"] = "DPEL_INT";
    dynAppend(children, child2);

    mapping child3;
    child3["name"] = "Enabled";
    child3["nodeType"] = "DPEL_BOOL";
    dynAppend(children, child3);

    node["children"] = children;

    dyn_dyn_string elementNames;
    dyn_dyn_int elementTypes;

    int rc = buildTypeStructureFromNode(node, elementNames, elementTypes);

    this.assertEqual(rc, ERR_SUCCESS, "buildTypeStructureFromNode sollte ERR_SUCCESS zurückgeben");
    this.assertEqual(dynlen(elementNames), 4, "Sollte 4 Zeilen haben (Root + 3 Elemente)");
    this.assertEqual(elementNames[1][1], "TestType", "Erste Zeile sollte 'TestType' sein");
    this.assertEqual(elementNames[2][2], "Value", "Zweites Element sollte 'Value' sein");
    this.assertEqual(elementNames[3][2], "Status", "Drittes Element sollte 'Status' sein");
    this.assertEqual(elementNames[4][2], "Enabled", "Viertes Element sollte 'Enabled' sein");
    this.assertEqual(elementTypes[1][1], DPEL_STRUCT, "Root sollte DPEL_STRUCT sein");
    this.assertEqual(elementTypes[2][2], DPEL_FLOAT, "Value sollte DPEL_FLOAT sein");
    this.assertEqual(elementTypes[3][2], DPEL_INT, "Status sollte DPEL_INT sein");
    this.assertEqual(elementTypes[4][2], DPEL_BOOL, "Enabled sollte DPEL_BOOL sein");

    return 0;
  }

  //---------------------------------------------------------------------------
  /**
    @test buildTypeStructureFromNode - Node ohne children
   */
  public int testBuildTypeStructureFromNode_NoChildren()
  {
    mapping node;
    node["name"] = "TestType";
    node["nodeType"] = "DPEL_STRUCT";
    // Keine children

    dyn_dyn_string elementNames;
    dyn_dyn_int elementTypes;

    int rc = buildTypeStructureFromNode(node, elementNames, elementTypes);

    this.assertEqual(rc, ERR_CONFIG_FAILED, "Sollte ERR_CONFIG_FAILED zurückgeben");

    return 0;
  }

  //---------------------------------------------------------------------------
  /**
    @test buildTypeStructureFromNode - Child mit ungültigem Typ
   */
  public int testBuildTypeStructureFromNode_InvalidChildType()
  {
    mapping node;
    node["name"] = "TestType";
    node["nodeType"] = "DPEL_STRUCT";

    dyn_mapping children;

    mapping child1;
    child1["name"] = "Value";
    child1["nodeType"] = "INVALID_TYPE";
    dynAppend(children, child1);

    node["children"] = children;

    dyn_dyn_string elementNames;
    dyn_dyn_int elementTypes;

    int rc = buildTypeStructureFromNode(node, elementNames, elementTypes);

    this.assertEqual(rc, ERR_CONFIG_FAILED, "Sollte ERR_CONFIG_FAILED zurückgeben");

    return 0;
  }

  //---------------------------------------------------------------------------
  /**
    @test checkTypeExists - ExampleDP_Float existiert (built-in)
   */
  public int testCheckTypeExists_BuiltInType()
  {
    bool exists = checkTypeExists("ExampleDP_Float");
    this.assertTrue(exists, "ExampleDP_Float sollte existieren");

    return 0;
  }

  //---------------------------------------------------------------------------
  /**
    @test checkTypeExists - Nicht existierender Typ
   */
  public int testCheckTypeExists_NonExistent()
  {
    bool exists = checkTypeExists("NonExistentType123456");
    this.assertFalse(exists, "NonExistentType123456 sollte nicht existieren");

    return 0;
  }

  //---------------------------------------------------------------------------
  /**
    @test createDpType - Neuen Typ erstellen
   */
  public int testCreateDpType_NewType()
  {
    string typeName = TEST_DP_PREFIX + "SensorDP";

    // Cleanup: Falls Typ existiert, löschen
    if (checkTypeExists(typeName))
    {
      dpTypeDelete(typeName);
    }

    // Type Definition aufbauen
    mapping typeDefinition;
    typeDefinition["name"] = typeName;

    dyn_mapping children;

    mapping child1;
    child1["name"] = "Temperature";
    child1["nodeType"] = "DPEL_FLOAT";
    dynAppend(children, child1);

    mapping child2;
    child2["name"] = "Humidity";
    child2["nodeType"] = "DPEL_FLOAT";
    dynAppend(children, child2);

    mapping child3;
    child3["name"] = "Status";
    child3["nodeType"] = "DPEL_INT";
    dynAppend(children, child3);

    typeDefinition["children"] = children;

    // Typ erstellen
    int rc = createDpType(typeDefinition);

    this.assertEqual(rc, ERR_SUCCESS, "createDpType sollte ERR_SUCCESS zurückgeben");
    this.assertTrue(checkTypeExists(typeName), "Typ sollte jetzt existieren");

    // Cleanup
    dpTypeDelete(typeName);

    return 0;
  }

  //---------------------------------------------------------------------------
  /**
    @test createDpType - Typ existiert bereits
   */
  public int testCreateDpType_AlreadyExists()
  {
    string typeName = "ExampleDP_Float";

    mapping typeDefinition;
    typeDefinition["name"] = typeName;

    dyn_mapping children;
    mapping child1;
    child1["name"] = "Value";
    child1["nodeType"] = "DPEL_FLOAT";
    dynAppend(children, child1);
    typeDefinition["children"] = children;

    int rc = createDpType(typeDefinition);

    this.assertEqual(rc, ERR_TYPE_EXISTS, "Sollte ERR_TYPE_EXISTS zurückgeben");

    return 0;
  }

  //---------------------------------------------------------------------------
  /**
    @test createMasterDatapoint - Master-DP erstellen
   */
  public int testCreateMasterDatapoint_NewMasterDP()
  {
    string typeName = TEST_DP_PREFIX + "MasterTestDP";
    string masterDpName = MASTER_DP_PREFIX + typeName;

    // Cleanup
    if (dpExists(masterDpName))
    {
      dpDelete(masterDpName);
    }

    if (checkTypeExists(typeName))
    {
      dpTypeDelete(typeName);
    }

    // Erst Typ erstellen
    mapping typeDefinition;
    typeDefinition["name"] = typeName;
    dyn_mapping children;
    mapping child1;
    child1["name"] = "Value";
    child1["nodeType"] = "DPEL_FLOAT";
    dynAppend(children, child1);
    typeDefinition["children"] = children;

    int rcType = createDpType(typeDefinition);
    this.assertEqual(rcType, ERR_SUCCESS, "Typ erstellen sollte erfolgreich sein");

    // Dann Master-DP erstellen
    int rc = createMasterDatapoint(typeName);

    this.assertEqual(rc, ERR_SUCCESS, "createMasterDatapoint sollte ERR_SUCCESS zurückgeben");
    this.assertTrue(dpExists(masterDpName), "Master-DP sollte existieren");

    // Cleanup
    dpDelete(masterDpName);
    dpTypeDelete(typeName);

    return 0;
  }

  //---------------------------------------------------------------------------
  /**
    @test createMasterDatapoint - Master-DP existiert bereits
   */
  public int testCreateMasterDatapoint_AlreadyExists()
  {
    string typeName = TEST_DP_PREFIX + "MasterExistDP";
    string masterDpName = MASTER_DP_PREFIX + typeName;

    // Cleanup & Setup
    if (dpExists(masterDpName))
    {
      dpDelete(masterDpName);
    }

    if (checkTypeExists(typeName))
    {
      dpTypeDelete(typeName);
    }

    // Typ erstellen
    mapping typeDefinition;
    typeDefinition["name"] = typeName;
    dyn_mapping children;
    mapping child1;
    child1["name"] = "Value";
    child1["nodeType"] = "DPEL_FLOAT";
    dynAppend(children, child1);
    typeDefinition["children"] = children;

    createDpType(typeDefinition);

    // Master-DP erstellen (erstes Mal)
    createMasterDatapoint(typeName);

    // Nochmal versuchen (sollte fehlschlagen)
    int rc = createMasterDatapoint(typeName);

    this.assertEqual(rc, ERR_DP_EXISTS, "Sollte ERR_DP_EXISTS zurückgeben");

    // Cleanup
    dpDelete(masterDpName);
    dpTypeDelete(typeName);

    return 0;
  }

  //---------------------------------------------------------------------------
  /**
    @test createMasterDatapoint - Typ existiert nicht
   */
  public int testCreateMasterDatapoint_TypeDoesNotExist()
  {
    string typeName = "NonExistentType999";

    int rc = createMasterDatapoint(typeName);

    this.assertEqual(rc, ERR_CONFIG_FAILED, "Sollte ERR_CONFIG_FAILED zurückgeben");

    return 0;
  }

  //---------------------------------------------------------------------------
  /**
    @test buildTypeStructureFromNode - Verschachtelte Struktur (Depth 2)
   */
  public int testBuildTypeStructureFromNode_NestedStructure_Depth2()
  {
    // Root: SensorType
    mapping node;
    node["name"] = "SensorType";
    node["nodeType"] = "DPEL_STRUCT";

    dyn_mapping rootChildren;

    // Child Level 1: Measurements (STRUCT)
    mapping measurements;
    measurements["name"] = "Measurements";
    measurements["nodeType"] = "DPEL_STRUCT";

    // Measurements Children (Level 2)
    dyn_mapping measurementChildren;

    mapping temp;
    temp["name"] = "Temperature";
    temp["nodeType"] = "DPEL_FLOAT";
    dynAppend(measurementChildren, temp);

    mapping hum;
    hum["name"] = "Humidity";
    hum["nodeType"] = "DPEL_FLOAT";
    dynAppend(measurementChildren, hum);

    measurements["children"] = measurementChildren;
    dynAppend(rootChildren, measurements);

    // Child Level 1: Status (primitive)
    mapping status;
    status["name"] = "Status";
    status["nodeType"] = "DPEL_INT";
    dynAppend(rootChildren, status);

    node["children"] = rootChildren;

    dyn_dyn_string elementNames;
    dyn_dyn_int elementTypes;

    int rc = buildTypeStructureFromNode(node, elementNames, elementTypes);

    this.assertEqual(rc, ERR_SUCCESS, "buildTypeStructureFromNode sollte ERR_SUCCESS zurückgeben");
    this.assertEqual(dynlen(elementNames), 5, "Sollte 5 Zeilen haben (Root + 1 STRUCT + 2 nested + 1 primitive)");

    // Root
    this.assertEqual(elementNames[1][1], "SensorType", "Root sollte 'SensorType' sein");
    this.assertEqual(elementTypes[1][1], DPEL_STRUCT, "Root sollte DPEL_STRUCT sein");

    // Level 1: Measurements
    this.assertEqual(elementNames[2][2], "Measurements", "Element 2 sollte 'Measurements' sein");
    this.assertEqual(elementTypes[2][2], DPEL_STRUCT, "Measurements sollte DPEL_STRUCT sein");

    // Level 2: Temperature (depth = 2, also ["", "", "Temperature"])
    this.assertEqual(dynlen(elementNames[3]), 3, "Temperature sollte depth 2 haben (3 Einträge)");
    this.assertEqual(elementNames[3][3], "Temperature", "Element 3 sollte 'Temperature' sein");
    this.assertEqual(elementTypes[3][3], DPEL_FLOAT, "Temperature sollte DPEL_FLOAT sein");

    // Level 2: Humidity
    this.assertEqual(dynlen(elementNames[4]), 3, "Humidity sollte depth 2 haben");
    this.assertEqual(elementNames[4][3], "Humidity", "Element 4 sollte 'Humidity' sein");
    this.assertEqual(elementTypes[4][3], DPEL_FLOAT, "Humidity sollte DPEL_FLOAT sein");

    // Level 1: Status
    this.assertEqual(elementNames[5][2], "Status", "Element 5 sollte 'Status' sein");
    this.assertEqual(elementTypes[5][2], DPEL_INT, "Status sollte DPEL_INT sein");

    return 0;
  }

  //---------------------------------------------------------------------------
  /**
    @test buildTypeStructureFromNode - Verschachtelte Struktur (Depth 3)
   */
  public int testBuildTypeStructureFromNode_NestedStructure_Depth3()
  {
    // Root: DeviceType
    mapping node;
    node["name"] = "DeviceType";
    node["nodeType"] = "DPEL_STRUCT";

    dyn_mapping rootChildren;

    // Level 1: Sensors (STRUCT)
    mapping sensors;
    sensors["name"] = "Sensors";
    sensors["nodeType"] = "DPEL_STRUCT";

    dyn_mapping sensorsChildren;

    // Level 2: Temperature (STRUCT)
    mapping tempSensor;
    tempSensor["name"] = "Temperature";
    tempSensor["nodeType"] = "DPEL_STRUCT";

    // Level 3: Temperature values
    dyn_mapping tempChildren;

    mapping l1;
    l1["name"] = "L1";
    l1["nodeType"] = "DPEL_FLOAT";
    dynAppend(tempChildren, l1);

    mapping l2;
    l2["name"] = "L2";
    l2["nodeType"] = "DPEL_FLOAT";
    dynAppend(tempChildren, l2);

    tempSensor["children"] = tempChildren;
    dynAppend(sensorsChildren, tempSensor);

    sensors["children"] = sensorsChildren;
    dynAppend(rootChildren, sensors);

    node["children"] = rootChildren;

    dyn_dyn_string elementNames;
    dyn_dyn_int elementTypes;

    int rc = buildTypeStructureFromNode(node, elementNames, elementTypes);

    this.assertEqual(rc, ERR_SUCCESS, "buildTypeStructureFromNode sollte ERR_SUCCESS zurückgeben");
    this.assertEqual(dynlen(elementNames), 5, "Sollte 5 Zeilen haben");

    // Root
    this.assertEqual(elementNames[1][1], "DeviceType", "Root sollte 'DeviceType' sein");

    // Level 1: Sensors
    this.assertEqual(dynlen(elementNames[2]), 2, "Sensors sollte depth 1 haben");
    this.assertEqual(elementNames[2][2], "Sensors", "Element sollte 'Sensors' sein");
    this.assertEqual(elementTypes[2][2], DPEL_STRUCT, "Sensors sollte DPEL_STRUCT sein");

    // Level 2: Temperature
    this.assertEqual(dynlen(elementNames[3]), 3, "Temperature sollte depth 2 haben");
    this.assertEqual(elementNames[3][3], "Temperature", "Element sollte 'Temperature' sein");
    this.assertEqual(elementTypes[3][3], DPEL_STRUCT, "Temperature sollte DPEL_STRUCT sein");

    // Level 3: L1
    this.assertEqual(dynlen(elementNames[4]), 4, "L1 sollte depth 3 haben (4 Einträge)");
    this.assertEqual(elementNames[4][4], "L1", "Element sollte 'L1' sein");
    this.assertEqual(elementTypes[4][4], DPEL_FLOAT, "L1 sollte DPEL_FLOAT sein");

    // Level 3: L2
    this.assertEqual(dynlen(elementNames[5]), 4, "L2 sollte depth 3 haben");
    this.assertEqual(elementNames[5][4], "L2", "Element sollte 'L2' sein");
    this.assertEqual(elementTypes[5][4], DPEL_FLOAT, "L2 sollte DPEL_FLOAT sein");

    return 0;
  }

  //---------------------------------------------------------------------------
  /**
    @test buildTypeStructureFromNode - Gemischte Verschachtelung
   */
  public int testBuildTypeStructureFromNode_MixedNesting()
  {
    // Root mit mehreren verschachtelten und primitiven Elementen
    mapping node;
    node["name"] = "ComplexType";
    node["nodeType"] = "DPEL_STRUCT";

    dyn_mapping rootChildren;

    // Primitive auf Level 1
    mapping id;
    id["name"] = "ID";
    id["nodeType"] = "DPEL_INT";
    dynAppend(rootChildren, id);

    // STRUCT auf Level 1 mit nested children
    mapping config;
    config["name"] = "Config";
    config["nodeType"] = "DPEL_STRUCT";

    dyn_mapping configChildren;

    mapping enabled;
    enabled["name"] = "Enabled";
    enabled["nodeType"] = "DPEL_BOOL";
    dynAppend(configChildren, enabled);

    mapping timeout;
    timeout["name"] = "Timeout";
    timeout["nodeType"] = "DPEL_INT";
    dynAppend(configChildren, timeout);

    config["children"] = configChildren;
    dynAppend(rootChildren, config);

    // Weitere Primitive
    mapping name;
    name["name"] = "Name";
    name["nodeType"] = "DPEL_STRING";
    dynAppend(rootChildren, name);

    node["children"] = rootChildren;

    dyn_dyn_string elementNames;
    dyn_dyn_int elementTypes;

    int rc = buildTypeStructureFromNode(node, elementNames, elementTypes);

    this.assertEqual(rc, ERR_SUCCESS, "buildTypeStructureFromNode sollte ERR_SUCCESS zurückgeben");
    this.assertEqual(dynlen(elementNames), 6, "Sollte 6 Zeilen haben");

    // Prüfen dass Depth korrekt ist
    this.assertEqual(dynlen(elementNames[1]), 1, "Root sollte depth 0 haben (1 Eintrag)");
    this.assertEqual(dynlen(elementNames[2]), 2, "ID sollte depth 1 haben");
    this.assertEqual(dynlen(elementNames[3]), 2, "Config sollte depth 1 haben");
    this.assertEqual(dynlen(elementNames[4]), 3, "Enabled sollte depth 2 haben");
    this.assertEqual(dynlen(elementNames[5]), 3, "Timeout sollte depth 2 haben");
    this.assertEqual(dynlen(elementNames[6]), 2, "Name sollte depth 1 haben");

    return 0;
  }

  //---------------------------------------------------------------------------
  /**
    @test createDpType - Komplexe verschachtelte Struktur (End-to-End)
   */
  public int testCreateDpType_ComplexNestedStructure()
  {
    string typeName = TEST_DP_PREFIX + "NestedSensorType";

    // Cleanup
    if (checkTypeExists(typeName))
    {
      dpTypeDelete(typeName);
    }

    // Aufbau wie in valid-nested-depth3.json
    mapping typeDefinition;
    typeDefinition["name"] = typeName;
    typeDefinition["nodeType"] = "DPEL_STRUCT";

    dyn_mapping rootChildren;

    // Temperature STRUCT
    mapping tempStruct;
    tempStruct["name"] = "Temperature";
    tempStruct["nodeType"] = "DPEL_STRUCT";

    dyn_mapping tempChildren;

    mapping t1;
    t1["name"] = "L1";
    t1["nodeType"] = "DPEL_FLOAT";
    dynAppend(tempChildren, t1);

    mapping t2;
    t2["name"] = "L2";
    t2["nodeType"] = "DPEL_FLOAT";
    dynAppend(tempChildren, t2);

    mapping t3;
    t3["name"] = "L3";
    t3["nodeType"] = "DPEL_FLOAT";
    dynAppend(tempChildren, t3);

    tempStruct["children"] = tempChildren;
    dynAppend(rootChildren, tempStruct);

    // Current STRUCT
    mapping currStruct;
    currStruct["name"] = "Current";
    currStruct["nodeType"] = "DPEL_STRUCT";

    dyn_mapping currChildren;

    mapping c1;
    c1["name"] = "L1";
    c1["nodeType"] = "DPEL_FLOAT";
    dynAppend(currChildren, c1);

    mapping c2;
    c2["name"] = "L2";
    c2["nodeType"] = "DPEL_FLOAT";
    dynAppend(currChildren, c2);

    currStruct["children"] = currChildren;
    dynAppend(rootChildren, currStruct);

    typeDefinition["children"] = rootChildren;

    // Type erstellen
    int rc = createDpType(typeDefinition);

    this.assertEqual(rc, ERR_SUCCESS, "createDpType sollte erfolgreich sein");
    this.assertTrue(checkTypeExists(typeName), "Type sollte erstellt worden sein");

    // Prüfen ob Type wirklich die richtige Struktur hat
    // Versuchen einen DP zu erstellen
    string testDpName = TEST_DP_PREFIX + "NestedTest";

    if (dpExists(testDpName))
    {
      dpDelete(testDpName);
    }

    dpCreate(testDpName, typeName);
    this.assertTrue(dpExists(testDpName), "DP sollte erstellt werden können");

    // Prüfen ob Sub-Elemente existieren
    this.assertTrue(dpExists(testDpName + ".Temperature.L1"), "Temperature.L1 sollte existieren");
    this.assertTrue(dpExists(testDpName + ".Temperature.L2"), "Temperature.L2 sollte existieren");
    this.assertTrue(dpExists(testDpName + ".Temperature.L3"), "Temperature.L3 sollte existieren");
    this.assertTrue(dpExists(testDpName + ".Current.L1"), "Current.L1 sollte existieren");
    this.assertTrue(dpExists(testDpName + ".Current.L2"), "Current.L2 sollte existieren");

    // Cleanup
    dpDelete(testDpName);
    dpTypeDelete(typeName);

    return 0;
  }

  //---------------------------------------------------------------------------
  /**
    @test buildTypeStructureFromNode - Sehr tiefe Verschachtelung (Depth 5)
   */
  public int testBuildTypeStructureFromNode_DeepNesting()
  {
    // Test für sehr tiefe Verschachtelung (Edge Case)
    mapping node;
    node["name"] = "DeepType";
    node["nodeType"] = "DPEL_STRUCT";

    // Level 1
    dyn_mapping l1Children;
    mapping l1;
    l1["name"] = "Level1";
    l1["nodeType"] = "DPEL_STRUCT";

    // Level 2
    dyn_mapping l2Children;
    mapping l2;
    l2["name"] = "Level2";
    l2["nodeType"] = "DPEL_STRUCT";

    // Level 3
    dyn_mapping l3Children;
    mapping l3;
    l3["name"] = "Level3";
    l3["nodeType"] = "DPEL_STRUCT";

    // Level 4
    dyn_mapping l4Children;
    mapping l4;
    l4["name"] = "Level4";
    l4["nodeType"] = "DPEL_STRUCT";

    // Level 5 (final value)
    dyn_mapping l5Children;
    mapping l5Value;
    l5Value["name"] = "FinalValue";
    l5Value["nodeType"] = "DPEL_FLOAT";
    dynAppend(l5Children, l5Value);

    l4["children"] = l5Children;
    dynAppend(l4Children, l4);

    l3["children"] = l4Children;
    dynAppend(l3Children, l3);

    l2["children"] = l3Children;
    dynAppend(l2Children, l2);

    l1["children"] = l2Children;
    dynAppend(l1Children, l1);

    node["children"] = l1Children;

    dyn_dyn_string elementNames;
    dyn_dyn_int elementTypes;

    int rc = buildTypeStructureFromNode(node, elementNames, elementTypes);

    this.assertEqual(rc, ERR_SUCCESS, "Sollte auch bei depth 5 funktionieren");
    this.assertEqual(dynlen(elementNames), 6, "Sollte 6 Zeilen haben (Root + 5 Levels)");

    // Prüfe dass FinalValue depth 5 hat (6 Einträge: ["","","","","","FinalValue"])
    this.assertEqual(dynlen(elementNames[6]), 6, "FinalValue sollte depth 5 haben (6 Einträge)");
    this.assertEqual(elementNames[6][6], "FinalValue", "Letztes Element sollte 'FinalValue' sein");
    this.assertEqual(elementTypes[6][6], DPEL_FLOAT, "FinalValue sollte DPEL_FLOAT sein");

    return 0;
  }
};

//-----------------------------------------------------------------------------
void main(...)
{
  va_list list;
  int count = va_start(list);
  TstTestTypeManager test;
  test.cla.readArguments(list, count);
  va_end(list);

  test.startAll();
}
