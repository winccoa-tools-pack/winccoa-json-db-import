// ============================================================================
// ArchiveConfig.ctl - _archive Config Management
// ============================================================================
// Layer: Business Logic Layer
// Beschreibung: Verwaltung der _archive Config (Historische Datenarchivierung)
// WinCC OA API: dpSetWait()
// ============================================================================

#uses "CtrlPv2Admin"
#uses "json-dp-handler/utils/Constants"
#uses "json-dp-handler/utils/Logger"

// ----------------------------------------------------------------------------
// setArchiveConfig - _archive Config setzen
// ----------------------------------------------------------------------------
// Parameter:
//   dpe: Datenpunkt-Element (vollständiger Pfad)
//   configData: Mapping mit _archive Attributen (_archive, _class, etc.)
// Return:
//   int errorCode: ERR_SUCCESS oder ERR_CONFIG_FAILED
// ----------------------------------------------------------------------------
int setArchiveConfig(string dpe, mapping configData)
{
  logDebug("Setting _archive config for: " + dpe, "ArchiveConfig");

  // Default: _NGA_G_EVENT (value change archiving)
  string archiveClass = mappingHasKey(configData, "_class") ? configData["_class"] : "_NGA_G_EVENT";
  bool archiveEnabled = mappingHasKey(configData, "_archive") ? configData["_archive"] : true;

  // _archive.._type setzen
  int rc = dpSetWait(dpe + ":_archive.._type", DPCONFIG_NONE);

  if (rc != 0)
  {
    dyn_errClass err = getLastError();
    logSevere("Failed to clear _archive config for '" + dpe + "': " + err, "ArchiveConfig");
    return ERR_CONFIG_FAILED;
  }

  rc = dpSetWait(dpe + ":_archive.._type", DPCONFIG_ARCHIVE);

  if (rc != 0)
  {
    dyn_errClass err = getLastError();
    logSevere("Failed to set _archive.._type for '" + dpe + "': " + err, "ArchiveConfig");
    return ERR_CONFIG_FAILED;
  }

  // Archive-Klasse und Enable-Flag setzen
  dyn_string dpes;
  dyn_anytype values;

  dynAppend(dpes, dpe + ":_archive.._archive");
  dynAppend(values, archiveEnabled);

  dynAppend(dpes, dpe + ":_archive.._class");
  dynAppend(values, archiveClass);

  rc = dpSetWait(dpes, values);

  if (rc != 0)
  {
    dyn_errClass err = getLastError();
    logSevere("Failed to set _archive values for '" + dpe + "': " + err, "ArchiveConfig");
    return ERR_CONFIG_FAILED;
  }

  logInfo("Successfully set _archive [" + archiveClass + "] for: " + dpe, "ArchiveConfig");
  return ERR_SUCCESS;
}
