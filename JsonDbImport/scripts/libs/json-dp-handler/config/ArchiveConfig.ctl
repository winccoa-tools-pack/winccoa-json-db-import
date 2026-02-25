// ============================================================================
// ArchiveConfig.ctl - _archive Config Management (RDB Archive)
// ============================================================================
// Layer: Business Logic Layer
// Beschreibung: Verwaltung der _archive Config (Historische Datenarchivierung)
// WinCC OA API: dpSetWait()
// Dokumentation: https://www.winccoa.com/documentation/WinCCOA/latest/en_US/Notes/dpconfig_archive.html
//
// WICHTIG: Verwendet RDB Archive Format mit Index 1
//          Alle Parameter müssen in einem einzigen dpSetWait gesetzt werden!
// ============================================================================

#uses "CtrlPv2Admin"
#uses "json-dp-handler/utils/Constants"
#uses "json-dp-handler/utils/Logger"

// ----------------------------------------------------------------------------
// setArchiveConfig - _archive Config setzen (RDB Format)
// ----------------------------------------------------------------------------
// Parameter:
//   dpe: Datenpunkt-Element (vollständiger Pfad)
//   configData: Mapping mit _archive Attributen
//               Unterstützte Attribute:
//               - _class: Archive class (z.B. "_NGA_G_EVENT", "_NGA_G_STAT", etc.)
//               - _type: Archive type (1 = value archive, 2 = alert archive) - OPTIONAL
//               - _smoothing: Smoothing type (0 = none, 1 = linear) - wird zu std_type
//               - _compare: Compare type - wird zu std_tol
// Return:
//   int errorCode: ERR_SUCCESS oder ERR_CONFIG_FAILED
// ----------------------------------------------------------------------------
int setArchiveConfig(string dpe, mapping configData)
{
  logDebug("Setting _archive config (RDB) for: " + dpe, "ArchiveConfig");

  // Validierung: _class ist Pflichtfeld
  if (!mappingHasKey(configData, "_class"))
  {
    logWarning("Missing required attribute '_class' for archive config", "ArchiveConfig");
    return ERR_CONFIG_FAILED;
  }

  string archiveClass = configData["_class"];

  // Optional: std_type (smoothing), std_tol (tolerance), etc.
  int stdType = mappingHasKey(configData, "_smoothing") ? (int)configData["_smoothing"] : 0;
  int stdTol = mappingHasKey(configData, "_compare") ? (int)configData["_compare"] : 0;

  // SCHRITT 1: Archive Config Type ZUERST separat setzen
  int rc = dpSetWait(dpe + ":_archive.1._type", DPCONFIG_DB_ARCHIVEINFO);

  if (rc != 0)
  {
    dyn_errClass err = getLastError();
    logSevere("Failed to set _archive.1._type for '" + dpe + "': " + err, "ArchiveConfig");
    return ERR_CONFIG_FAILED;
  }

  delay(0, 100); // Kurze Pause für Config-Initialisierung

  // SCHRITT 2: Alle anderen Parameter gemeinsam setzen (OHNE _type!)
  rc = dpSetWait(
         dpe + ":_archive.._archive", TRUE,
         dpe + ":_archive.1._class", archiveClass,
         dpe + ":_archive.1.std_type", stdType,
         dpe + ":_archive.1.std_tol", stdTol,
         dpe + ":_archive.1.round_inv", 0,
         dpe + ":_archive.1._std_time", 0
       );

  if (rc != 0)
  {
    dyn_errClass err = getLastError();
    logSevere("Failed to set _archive parameters for '" + dpe + "': " + err, "ArchiveConfig");
    return ERR_CONFIG_FAILED;
  }

  logInfo("Successfully set _archive [class=" + archiveClass + "] for: " + dpe, "ArchiveConfig");
  return ERR_SUCCESS;
}

// ----------------------------------------------------------------------------
// verifyArchiveConfig - _archive Config verifizieren (RDB Format)
// ----------------------------------------------------------------------------
// Parameter:
//   dpe: Datenpunkt-Element (vollständiger Pfad)
// Return:
//   bool: true wenn Archive Config korrekt gesetzt ist
// ----------------------------------------------------------------------------
bool verifyArchiveConfig(string dpe)
{
  bool archiveEnabled;
  int configType;
  string archiveClass;

  int rc = dpGet(dpe + ":_archive.._archive", archiveEnabled,
                 dpe + ":_archive.1._type", configType,
                 dpe + ":_archive.1._class", archiveClass);

  if (rc != 0)
  {
    logWarning("Failed to read archive config for: " + dpe, "ArchiveConfig");
    return false;
  }

  // Archive sollte aktiviert sein
  if (!archiveEnabled)
  {
    logWarning("Archive is not enabled", "ArchiveConfig");
    return false;
  }

  // Config Type sollte DPCONFIG_DB_ARCHIVEINFO sein
  if (configType != DPCONFIG_DB_ARCHIVEINFO)
  {
    logWarning("Archive config type is not DPCONFIG_DB_ARCHIVEINFO: " + configType, "ArchiveConfig");
    return false;
  }

  // Archive Class sollte gesetzt sein
  if (archiveClass == "")
  {
    logWarning("Archive class is not set", "ArchiveConfig");
    return false;
  }

  logDebug("Archive config verified for: " + dpe, "ArchiveConfig");
  return true;
}
