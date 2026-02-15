// ============================================================================
// Demo: DpType aus JSON erstellen
// ============================================================================
// Zeigt wie JSONParser + TypeManager zusammenarbeiten um aus einer JSON-Datei
// einen WinCC OA Datenpunkttyp zu erstellen
// ============================================================================

#uses "json-dp-handler/parser/JSONParser"
#uses "json-dp-handler/dptype/TypeCreator"
#uses "json-dp-handler/utils/Constants"
#uses "json-dp-handler/utils/Logger"
#uses "CtrlPv2Admin"

// ----------------------------------------------------------------------------
// main - Demo Script
// ----------------------------------------------------------------------------
main()
{
  string jsonFile = "data/import/test/valid-nested-depth3.json";

  DebugN("=============================================================");
  DebugN("Demo: DpType aus JSON erstellen");
  DebugN("=============================================================");
  DebugN("JSON-Datei: " + jsonFile);
  DebugN("");

  // -------------------------------------------------------------------------
  // Schritt 1: JSON-Datei einlesen
  // -------------------------------------------------------------------------
  DebugN("Schritt 1: JSON-Datei einlesen...");

  string jsonContent;
  int rc = readJSONFile(jsonFile, jsonContent);

  if (rc != ERR_SUCCESS)
  {
    DebugN("FEHLER: Konnte JSON-Datei nicht lesen!");
    return;
  }

  DebugN("  ✓ Datei gelesen (" + strlen(jsonContent) + " Zeichen)");
  DebugN("");

  // -------------------------------------------------------------------------
  // Schritt 2: JSON parsen
  // -------------------------------------------------------------------------
  DebugN("Schritt 2: JSON parsen...");

  mapping jsonData;
  rc = parseJSON(jsonContent, jsonData);

  if (rc != ERR_SUCCESS)
  {
    DebugN("FEHLER: Konnte JSON nicht parsen!");
    return;
  }

  DebugN("  ✓ JSON geparst");
  DebugN("  Version: " + jsonData["version"]);
  DebugN("  Beschreibung: " + jsonData["description"]);
  DebugN("");

  // -------------------------------------------------------------------------
  // Schritt 3: Schema validieren
  // -------------------------------------------------------------------------
  DebugN("Schritt 3: Schema validieren...");

  rc = validateSchema(jsonData);

  if (rc != ERR_SUCCESS)
  {
    DebugN("FEHLER: Schema-Validierung fehlgeschlagen!");
    return;
  }

  DebugN("  ✓ Schema ist valid");
  DebugN("");

  // -------------------------------------------------------------------------
  // Schritt 4: Nodes extrahieren
  // -------------------------------------------------------------------------
  DebugN("Schritt 4: Nodes extrahieren...");

  dyn_mapping nodes = jsonData["nodes"];

  DebugN("  ✓ " + dynlen(nodes) + " Top-Level Nodes gefunden");
  DebugN("");

  // -------------------------------------------------------------------------
  // Schritt 5: Ersten DP-Type Node finden
  // -------------------------------------------------------------------------
  DebugN("Schritt 5: DP-Type Node finden...");

  mapping dpTypeNode;
  bool found = false;

  // Durch Hierarchie gehen bis wir einen Node mit "DPEL_STRUCT" + children finden
  for (int i = 1; i <= dynlen(nodes); i++)
  {
    mapping topNode = nodes[i];

    if (mappingHasKey(topNode, "children"))
    {
      dyn_mapping children = topNode["children"];

      for (int j = 1; j <= dynlen(children); j++)
      {
        mapping child = children[j];

        if (child["nodeType"] == "DPEL_STRUCT" && mappingHasKey(child, "children"))
        {
          // Kompletten Node kopieren
          dpTypeNode["name"] = child["name"];
          dpTypeNode["nodeType"] = child["nodeType"];
          dpTypeNode["children"] = child["children"];

          if (mappingHasKey(child, "configs"))
          {
            dpTypeNode["configs"] = child["configs"];
          }

          found = true;
          break;
        }
      }
    }

    if (found) break;
  }

  if (!found)
  {
    DebugN("FEHLER: Kein passender DP-Type Node gefunden!");
    return;
  }

  string typeName = dpTypeNode["name"] + "Type";
  DebugN("  ✓ DP-Type Node gefunden: " + dpTypeNode["name"]);
  DebugN("  Type-Name wird: " + typeName);
  DebugN("  Children count: " + dynlen(dpTypeNode["children"]));
  DebugN("  Children type: " + getType(dpTypeNode["children"]));
  DebugN("");

  // -------------------------------------------------------------------------
  // Schritt 5a: Falls Type existiert, zuerst löschen
  // -------------------------------------------------------------------------
  if (checkTypeExists(typeName))
  {
    DebugN("Schritt 5a: Type existiert bereits, wird gelöscht...");

    dyn_dyn_string delNames;
    dyn_dyn_int delTypes;
    dynAppend(delNames, makeDynString(typeName));
    dynAppend(delTypes, makeDynInt(DPEL_STRUCT));

    int delRc = dpTypeChange(delNames, delTypes);

    if (delRc != 0)
    {
      DebugN("WARNUNG: Konnte Type nicht löschen: " + getLastError());
    }
    else
    {
      DebugN("  ✓ Type gelöscht");
    }

    DebugN("");
  }

  // -------------------------------------------------------------------------
  // Schritt 6: Type-Struktur aufbauen (mit Rekursion)
  // -------------------------------------------------------------------------
  DebugN("Schritt 6: Type-Struktur aufbauen (rekursiv)...");

  // Node für TypeManager vorbereiten
  dpTypeNode["name"] = typeName;

  dyn_dyn_string elementNames;
  dyn_dyn_int elementTypes;

  rc = buildTypeStructureFromNode(dpTypeNode, elementNames, elementTypes);

  if (rc != ERR_SUCCESS)
  {
    DebugN("FEHLER: Konnte Type-Struktur nicht aufbauen!");
    return;
  }

  DebugN("  ✓ Type-Struktur aufgebaut");
  DebugN("  Anzahl Zeilen: " + dynlen(elementNames));

  // Struktur anzeigen
  for (int i = 1; i <= dynlen(elementNames); i++)
  {
    string indent = "";

    for (int j = 1; j < dynlen(elementNames[i]); j++) indent += "  ";

    string elemName = elementNames[i][dynlen(elementNames[i])];
    int elemType = elementTypes[i][dynlen(elementTypes[i])];

    string typeStr;

    switch (elemType)
    {
      case DPEL_STRUCT: typeStr = "DPEL_STRUCT"; break;

      case DPEL_FLOAT: typeStr = "DPEL_FLOAT"; break;

      case DPEL_INT: typeStr = "DPEL_INT"; break;

      case DPEL_BOOL: typeStr = "DPEL_BOOL"; break;

      case DPEL_STRING: typeStr = "DPEL_STRING"; break;

      default: typeStr = "Type " + elemType;
    }

    DebugN("    " + indent + elemName + " [" + typeStr + "]");
  }

  DebugN("");

  // -------------------------------------------------------------------------
  // Schritt 7: Type in WinCC OA erstellen
  // -------------------------------------------------------------------------
  DebugN("Schritt 7: dpType erstellen...");

  // Prüfen ob Type schon existiert
  if (checkTypeExists(typeName))
  {
    DebugN("  ⚠ Type existiert bereits - lösche zuerst...");
    dpTypeDelete(typeName);
    delay(0, 100); // Kurz warten
  }

  rc = createDpTypeFromStructure(typeName, elementNames, elementTypes);

  if (rc != ERR_SUCCESS)
  {
    DebugN("FEHLER: Konnte dpType nicht erstellen! (Error Code: " + rc + ")");
    return;
  }

  DebugN("  ✓ dpType erfolgreich erstellt: " + typeName);
  DebugN("");

  // -------------------------------------------------------------------------
  // Schritt 8: Verifikation
  // -------------------------------------------------------------------------
  DebugN("Schritt 8: Verifikation...");

  if (checkTypeExists(typeName))
  {
    DebugN("  ✓ Type ist in WinCC OA verfügbar");

    // Type-Details anzeigen
    dyn_string typeElements = dpTypes(typeName);
    DebugN("  Anzahl Type-Elemente: " + dynlen(typeElements));

    DebugN("");
    DebugN("  Type-Elemente:");

    for (int i = 1; i <= dynlen(typeElements); i++)
    {
      DebugN("    " + typeElements[i]);
    }

    DebugN("");
    DebugN("=============================================================");
    DebugN("✓ ERFOLG!");
    DebugN("=============================================================");
    DebugN("Der Datenpunkttyp '" + typeName + "' wurde erfolgreich");
    DebugN("aus der JSON-Datei erstellt.");
    DebugN("");
    DebugN("Du kannst jetzt Datenpunkte dieses Typs erstellen:");
    DebugN("  dpCreate(\"MeinDP\", \"" + typeName + "\");");
    DebugN("=============================================================");
  }
  else
  {
    DebugN("");
    DebugN("=============================================================");
    DebugN("✗ FEHLER!");
    DebugN("=============================================================");
    DebugN("Type wurde erstellt, ist aber nicht verfügbar!");
    DebugN("=============================================================");
  }
}
