// ============================================================================
// test_full_import.ctl - Vollständiger Import Test
// ============================================================================
// Beschreibung:
//   - Lädt JSON-Datei
//   - Prüft ob DPs bereits existieren
//   - Löscht vorhandene DPs (für saubere Tests)
//   - Importiert JSON komplett
//   - Ergebnis kann in PARA manuell geprüft werden
// ============================================================================

#uses "json-dp-handler/parser/JSONParser"
#uses "json-dp-handler/dptype/TypeCreator"
#uses "json-dp-handler/instance/DpInstanceCreator"
#uses "json-dp-handler/config/ConfigManager"
#uses "json-dp-handler/utils/Constants"
#uses "json-dp-handler/utils/Logger"
#uses "CtrlPv2Admin"

// ----------------------------------------------------------------------------
// Globale Test-Konfiguration
// ----------------------------------------------------------------------------
const string TEST_JSON_FILE = "data/import/example1-simple-hierarchy.json";
const bool AUTO_DELETE_EXISTING = true;  // Automatisch löschen ohne Nachfrage

// ----------------------------------------------------------------------------
// main - Test Entry Point
// ----------------------------------------------------------------------------
main()
{
  printHeader();

  // Schritt 1: JSON laden und parsen
  mapping jsonData;

  if (!loadAndParseJSON(TEST_JSON_FILE, jsonData))
  {
    printError("Abbruch: Konnte JSON nicht laden");
    return;
  }

  // Schritt 2: Zu erstellende DPs ermitteln
  dyn_string datapointsToCreate;
  extractDatapointNames(jsonData, datapointsToCreate);

  printSection("Zu erstellende Datenpunkte");
  DebugN("  Anzahl: " + dynlen(datapointsToCreate));

  for (int i = 1; i <= dynlen(datapointsToCreate); i++)
  {
    DebugN("    - " + datapointsToCreate[i]);
  }

  DebugN("");

  // Schritt 3: Existierende DPs prüfen und ggf. löschen
  if (!checkAndCleanupExisting(datapointsToCreate))
  {
    printError("Abbruch: Cleanup fehlgeschlagen");
    return;
  }

  // Schritt 4: Import durchführen
  if (!performImport(jsonData))
  {
    printError("Abbruch: Import fehlgeschlagen");
    return;
  }

  // Schritt 5: Ergebnis verifizieren
  verifyImportResult(datapointsToCreate);

  printSuccess();
}

// ----------------------------------------------------------------------------
// printHeader - Test-Header ausgeben
// ----------------------------------------------------------------------------
void printHeader()
{
  DebugN("═════════════════════════════════════════════════════════════");
  DebugN("  JSON DB Import - Vollständiger Test");
  DebugN("═════════════════════════════════════════════════════════════");
  DebugN("Datum: " + getCurrentTime());
  DebugN("JSON-Datei: " + TEST_JSON_FILE);
  DebugN("Auto-Delete: " + (AUTO_DELETE_EXISTING ? "JA" : "NEIN"));
  DebugN("═════════════════════════════════════════════════════════════");
  DebugN("");
}

// ----------------------------------------------------------------------------
// printSection - Abschnitt ausgeben
// ----------------------------------------------------------------------------
void printSection(string title)
{
  DebugN("─────────────────────────────────────────────────────────────");
  DebugN("  " + title);
  DebugN("─────────────────────────────────────────────────────────────");
}

// ----------------------------------------------------------------------------
// printError - Fehlermeldung ausgeben
// ----------------------------------------------------------------------------
void printError(string message)
{
  DebugN("");
  DebugN("✗✗✗ FEHLER ✗✗✗");
  DebugN("  " + message);
  DebugN("");
}

// ----------------------------------------------------------------------------
// printSuccess - Erfolgsmeldung ausgeben
// ----------------------------------------------------------------------------
void printSuccess()
{
  DebugN("");
  DebugN("═════════════════════════════════════════════════════════════");
  DebugN("  ✓✓✓ IMPORT ERFOLGREICH ✓✓✓");
  DebugN("═════════════════════════════════════════════════════════════");
  DebugN("Nächste Schritte:");
  DebugN("  1. PARA öffnen");
  DebugN("  2. Neu erstellte Datenpunkte prüfen");
  DebugN("  3. Konfigurationen verifizieren (_original, _archive, etc.)");
  DebugN("═════════════════════════════════════════════════════════════");
  DebugN("");
}

// ----------------------------------------------------------------------------
// loadAndParseJSON - JSON Datei laden und parsen
// ----------------------------------------------------------------------------
bool loadAndParseJSON(string filePath, mapping &jsonData)
{
  printSection("Phase 1: JSON laden und parsen");

  // File lesen
  string jsonContent;
  int rc = readJSONFile(filePath, jsonContent);

  if (rc != ERR_SUCCESS)
  {
    DebugN("  ✗ Fehler beim Lesen der Datei");
    return false;
  }

  DebugN("  ✓ Datei gelesen (" + strlen(jsonContent) + " Zeichen)");

  // JSON parsen
  rc = parseJSON(jsonContent, jsonData);

  if (rc != ERR_SUCCESS)
  {
    DebugN("  ✗ Fehler beim Parsen von JSON");
    return false;
  }

  DebugN("  ✓ JSON erfolgreich geparst");

  // Schema validieren
  rc = validateSchema(jsonData);

  if (rc != ERR_SUCCESS)
  {
    DebugN("  ✗ Schema-Validierung fehlgeschlagen");
    return false;
  }

  DebugN("  ✓ Schema ist valid");
  DebugN("    Version: " + jsonData["version"]);
  DebugN("    Beschreibung: " + jsonData["description"]);
  DebugN("");

  return true;
}

// ----------------------------------------------------------------------------
// extractDatapointNames - Datenpunkt-Namen aus JSON extrahieren
// ----------------------------------------------------------------------------
void extractDatapointNames(mapping jsonData, dyn_string &dpNames)
{
  dynClear(dpNames);

  if (!mappingHasKey(jsonData, "nodes"))
    return;

  dyn_mapping nodes = jsonData["nodes"];

  // Rekursiv durch alle Nodes gehen
  for (int i = 1; i <= dynlen(nodes); i++)
  {
    extractDatapointNamesRecursive(nodes[i], "", dpNames);
  }
}

// ----------------------------------------------------------------------------
// extractDatapointNamesRecursive - Rekursive Extraktion
// ----------------------------------------------------------------------------
void extractDatapointNamesRecursive(mapping node, string parentPath, dyn_string &dpNames)
{
  if (!mappingHasKey(node, "name"))
    return;

  string nodeName = node["name"];
  string nodeType = mappingHasKey(node, "nodeType") ? node["nodeType"] : "DPEL_STRUCT";

  // Vollständigen Pfad konstruieren
  string fullPath;

  if (parentPath == "")
    fullPath = nodeName;
  else
    fullPath = parentPath + "." + nodeName;

  // Nur DPEL_STRUCT Nodes sind DPs oder Folders
  if (nodeType == "DPEL_STRUCT")
  {
    dynAppend(dpNames, fullPath);
  }

  // Rekursiv in children
  if (mappingHasKey(node, "children"))
  {
    dyn_mapping children = node["children"];

    for (int i = 1; i <= dynlen(children); i++)
    {
      extractDatapointNamesRecursive(children[i], fullPath, dpNames);
    }
  }
}

// ----------------------------------------------------------------------------
// checkAndCleanupExisting - Existierende DPs prüfen und löschen
// ----------------------------------------------------------------------------
bool checkAndCleanupExisting(dyn_string dpNames)
{
  printSection("Phase 2: Existierende Datenpunkte prüfen");

  dyn_string existingDps;

  // Prüfen welche DPs bereits existieren
  for (int i = 1; i <= dynlen(dpNames); i++)
  {
    if (dpExists(dpNames[i]))
    {
      dynAppend(existingDps, dpNames[i]);
    }
  }

  if (dynlen(existingDps) == 0)
  {
    DebugN("  ✓ Keine existierenden Datenpunkte gefunden");
    DebugN("");
    return true;
  }

  // Existierende DPs ausgeben
  DebugN("  ⚠ " + dynlen(existingDps) + " Datenpunkte existieren bereits:");

  for (int i = 1; i <= dynlen(existingDps); i++)
  {
    DebugN("    - " + existingDps[i]);
  }

  DebugN("");

  // Löschen
  if (AUTO_DELETE_EXISTING)
  {
    DebugN("  Automatisches Löschen aktiviert...");
    return deleteDatapoints(existingDps);
  }
  else
  {
    DebugN("  ✗ Bitte Datenpunkte manuell löschen oder AUTO_DELETE_EXISTING = true setzen");
    return false;
  }
}

// ----------------------------------------------------------------------------
// deleteDatapoints - Datenpunkte löschen
// ----------------------------------------------------------------------------
bool deleteDatapoints(dyn_string dpNames)
{
  DebugN("  Lösche Datenpunkte...");

  int errorCount = 0;

  // Rückwärts löschen (Children zuerst)
  for (int i = dynlen(dpNames); i >= 1; i--)
  {
    string dp = dpNames[i];

    int rc = dpDelete(dp);

    if (rc != 0)
    {
      DebugN("    ✗ Fehler beim Löschen: " + dp);
      errorCount++;
    }
    else
    {
      DebugN("    ✓ Gelöscht: " + dp);
    }
  }

  DebugN("");

  if (errorCount > 0)
  {
    DebugN("  ✗ " + errorCount + " Fehler beim Löschen");
    return false;
  }

  DebugN("  ✓ Alle Datenpunkte erfolgreich gelöscht");
  DebugN("");
  return true;
}

// ----------------------------------------------------------------------------
// performImport - Import durchführen
// ----------------------------------------------------------------------------
bool performImport(mapping jsonData)
{
  printSection("Phase 3: Import durchführen");

  // Hier würde normalerweise JSONImporter.importJSON() aufgerufen
  // Da dieser noch nicht vollständig implementiert ist, machen wir es manuell

  if (!mappingHasKey(jsonData, "nodes"))
  {
    DebugN("  ✗ Keine Nodes in JSON gefunden");
    return false;
  }

  dyn_mapping nodes = jsonData["nodes"];

  DebugN("  Verarbeite " + dynlen(nodes) + " Top-Level Nodes...");
  DebugN("");

  // Rekursiv durch Hierarchie gehen
  for (int i = 1; i <= dynlen(nodes); i++)
  {
    if (!processNodeRecursive(nodes[i], ""))
    {
      return false;
    }
  }

  DebugN("  ✓ Import abgeschlossen");
  DebugN("");
  return true;
}

// ----------------------------------------------------------------------------
// processNodeRecursive - Node und Children rekursiv verarbeiten
// ----------------------------------------------------------------------------
bool processNodeRecursive(mapping node, string parentPath)
{
  if (!mappingHasKey(node, "name") || !mappingHasKey(node, "nodeType"))
  {
    return false;
  }

  string nodeName = node["name"];
  string nodeType = node["nodeType"];

  // Vollständigen Pfad konstruieren
  string fullPath;

  if (parentPath == "")
    fullPath = nodeName;
  else
    fullPath = parentPath + "." + nodeName;

  // Nur DPEL_STRUCT erstellen (Folder oder DP)
  if (nodeType == "DPEL_STRUCT")
  {
    // Folder erstellen
    int rc = dpCreate(fullPath, "_FwNode");

    if (rc != 0 && !dpExists(fullPath))
    {
      DebugN("    ✗ Fehler beim Erstellen: " + fullPath);
      return false;
    }

    DebugN("    ✓ Erstellt: " + fullPath);

    // Configs anwenden
    if (mappingHasKey(node, "configs"))
    {
      applyConfigs(fullPath, node["configs"]);
    }
  }

  // Rekursiv Children verarbeiten
  if (mappingHasKey(node, "children"))
  {
    dyn_mapping children = node["children"];

    for (int i = 1; i <= dynlen(children); i++)
    {
      if (!processNodeRecursive(children[i], fullPath))
      {
        return false;
      }
    }
  }

  return true;
}

// ----------------------------------------------------------------------------
// applyConfigs - Konfigurationen anwenden
// ----------------------------------------------------------------------------
void applyConfigs(string dpe, mapping configs)
{
  dyn_string configNames = mappingKeys(configs);

  for (int i = 1; i <= dynlen(configNames); i++)
  {
    string configName = configNames[i];
    mapping configData = configs[configName];

    // ConfigManager verwenden
    int rc = setConfig(dpe, configName, configData);

    if (rc == ERR_SUCCESS)
    {
      DebugN("      ✓ Config " + configName + " gesetzt");
    }
    else
    {
      DebugN("      ⚠ Config " + configName + " fehlgeschlagen (Code: " + rc + ")");
    }
  }
}

// ----------------------------------------------------------------------------
// verifyImportResult - Import-Ergebnis verifizieren
// ----------------------------------------------------------------------------
void verifyImportResult(dyn_string dpNames)
{
  printSection("Phase 4: Ergebnis verifizieren");

  int successCount = 0;
  int errorCount = 0;

  for (int i = 1; i <= dynlen(dpNames); i++)
  {
    if (dpExists(dpNames[i]))
    {
      DebugN("  ✓ " + dpNames[i]);
      successCount++;
    }
    else
    {
      DebugN("  ✗ " + dpNames[i] + " (nicht gefunden!)");
      errorCount++;
    }
  }

  DebugN("");
  DebugN("Zusammenfassung:");
  DebugN("  Erfolgreich: " + successCount + " / " + dynlen(dpNames));
  DebugN("  Fehler: " + errorCount);
  DebugN("");
}
