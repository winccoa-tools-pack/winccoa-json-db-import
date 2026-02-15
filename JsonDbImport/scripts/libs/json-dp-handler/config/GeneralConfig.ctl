// ============================================================================
// GeneralConfig.ctl - _general Config Management
// ============================================================================
// Layer: Business Logic Layer
// Beschreibung: Verwaltung der _general Config (Wertspeicherung)
// WinCC OA API: dpSetWait()
// ============================================================================

#uses "CtrlPv2Admin"
#uses "json-dp-handler/utils/Constants"
#uses "json-dp-handler/utils/Logger"

// ----------------------------------------------------------------------------
// setGeneralConfig - _general Config setzen
// ----------------------------------------------------------------------------
// Parameter:
//   dpe: Datenpunkt-Element (vollständiger Pfad)
//   configData: Mapping mit _general Attributen
// Return:
//   int errorCode: ERR_SUCCESS oder ERR_CONFIG_FAILED
// ----------------------------------------------------------------------------
int setGeneralConfig(string dpe, mapping configData)
{
  // TODO: _general Config (Wertspeicherung aktivieren)
  // - dpSetWait(dpe + ":_general.._type", DPCONFIG_GENERAL)
  // - Fehlerbehandlung
  // - return ERR_SUCCESS oder ERR_CONFIG_FAILED

  logDebug("Setting _general config for: " + dpe, "GeneralConfig");
  return ERR_SUCCESS;
}
