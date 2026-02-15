// ============================================================================
// ConfigManager.ctl - Config Management Dispatcher
// ============================================================================
// Layer: Business Logic Layer
// Beschreibung: Zentraler Dispatcher für Datenpunkt-Konfigurationen
// WinCC OA API: dpSetWait(), dpGet()
// ============================================================================

#uses "CtrlPv2Admin"
#uses "json-dp-handler/utils/Constants"
#uses "json-dp-handler/utils/Logger"
#uses "json-dp-handler/config/OriginalConfig"
#uses "json-dp-handler/config/CommonConfig"
#uses "json-dp-handler/config/PvRangeConfig"
#uses "json-dp-handler/config/ArchiveConfig"
#uses "json-dp-handler/config/GeneralConfig"
#uses "json-dp-handler/config/AlertClassConfig"

// ----------------------------------------------------------------------------
// setConfig - Generische Config setzen
// ----------------------------------------------------------------------------
// Parameter:
//   dpe: Datenpunkt-Element (vollständiger Pfad)
//   configName: Name der Config (_original, _archive, _pv_range, _common)
//   configData: Mapping mit Config-Attributen
// Return:
//   int errorCode: ERR_SUCCESS oder ERR_CONFIG_FAILED
// ----------------------------------------------------------------------------
int setConfig(string dpe, string configName, mapping configData)
{
  logDebug("Setting config " + configName + " for: " + dpe, "ConfigManager");

  // Switch nach configName und passende Funktion aufrufen
  if (configName == "_original")
  {
    return setOriginalConfig(dpe, configData);
  }
  else if (configName == "_common")
  {
    return setCommonConfig(dpe, configData);
  }
  else if (configName == "_pv_range")
  {
    return setPvRangeConfig(dpe, configData);
  }
  else if (configName == "_archive")
  {
    return setArchiveConfig(dpe, configData);
  }
  else if (configName == "_alert_class")
  {
    return setAlertClassConfig(dpe, configData);
  }
  else if (configName == "_general")
  {
    return setGeneralConfig(dpe, configData);
  }
  else
  {
    logWarning("Unknown config type: " + configName, "ConfigManager");
    return ERR_CONFIG_FAILED;
  }
}

// ----------------------------------------------------------------------------
// checkConfigExists - Prüfen ob Config bereits existiert
// ----------------------------------------------------------------------------
// Parameter:
//   dpe: Datenpunkt-Element (vollständiger Pfad)
//   configName: Name der Config (_original, _archive, _pv_range, etc.)
// Return:
//   bool: true wenn Config existiert, false sonst
// ----------------------------------------------------------------------------
bool checkConfigExists(string dpe, string configName)
{
  int configType;
  int rc = dpGet(dpe + ":" + configName + ".._type", configType);

  if (rc != 0)
  {
    return false; // Fehler beim Lesen = Config existiert nicht
  }

  // Config existiert wenn Type != DPCONFIG_NONE
  return (configType != DPCONFIG_NONE);
}

// ----------------------------------------------------------------------------
// deleteConfig - Config löschen (für Update-Strategie)
// ----------------------------------------------------------------------------
// Parameter:
//   dpe: Datenpunkt-Element (vollständiger Pfad)
//   configName: Name der Config (_original, _archive, _pv_range, etc.)
// Return:
//   int errorCode: ERR_SUCCESS oder ERR_CONFIG_FAILED
// ----------------------------------------------------------------------------
int deleteConfig(string dpe, string configName)
{
  logDebug("Deleting config " + configName + " for: " + dpe, "ConfigManager");

  int rc = dpSetWait(dpe + ":" + configName + ".._type", DPCONFIG_NONE);

  if (rc != 0)
  {
    dyn_errClass err = getLastError();
    logSevere("Failed to delete config '" + configName + "' for '" + dpe + "': " + err, "ConfigManager");
    return ERR_CONFIG_FAILED;
  }

  delay(0, 100); // Kurze Pause damit Config wirklich gelöscht ist

  logInfo("Successfully deleted config " + configName + " for: " + dpe, "ConfigManager");
  return ERR_SUCCESS;
}

//TODO: Methode welche die gesetzte Config überprüft ob alles gesetzt wurde.