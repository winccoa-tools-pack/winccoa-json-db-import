// ============================================================================
// AlertClassConfig.ctl - _alert_class Config Management
// ============================================================================
// Layer: Business Logic Layer
// Beschreibung: Verwaltung der _alert_class Config (Meldeklassen)
// WinCC OA API: dpSetWait()
// ============================================================================

#uses "CtrlPv2Admin"
#uses "json-dp-handler/utils/Constants"
#uses "json-dp-handler/utils/Logger"

// ----------------------------------------------------------------------------
// setAlertClassConfig - _alert_class Config setzen
// ----------------------------------------------------------------------------
// Parameter:
//   dpe: Datenpunkt-Element (vollständiger Pfad)
//   configData: Mapping mit _alert_class Attributen
// Return:
//   int errorCode: ERR_SUCCESS oder ERR_CONFIG_FAILED
// ----------------------------------------------------------------------------
int setAlertClassConfig(string dpe, mapping configData)
{
  // TODO: _alert_class Config (Meldeklasse)
  // - dpSetWait(dpe + ":_alert_class.._type", DPCONFIG_ALERT_CLASS)
  // - dpSetWait(dpe + ":_alert_class.._class", configData["_class"])
  // - dpSetWait(dpe + ":_alert_class.._prior", configData["_prior"])
  // - Fehlerbehandlung
  // - return ERR_SUCCESS oder ERR_CONFIG_FAILED

  logDebug("Setting _alert_class config for: " + dpe, "AlertClassConfig");
  return ERR_SUCCESS;
}
