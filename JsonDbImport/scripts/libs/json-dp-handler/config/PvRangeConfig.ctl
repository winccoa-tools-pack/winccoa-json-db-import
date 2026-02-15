// ============================================================================
// PvRangeConfig.ctl - _pv_range Config Management
// ============================================================================
// Layer: Business Logic Layer
// Beschreibung: Verwaltung der _pv_range Config (Min/Max Wertebereiche)
// WinCC OA API: dpSetWait()
// ============================================================================

#uses "CtrlPv2Admin"
#uses "json-dp-handler/utils/Constants"
#uses "json-dp-handler/utils/Logger"

// ----------------------------------------------------------------------------
// setPvRangeConfig - _pv_range Config setzen
// ----------------------------------------------------------------------------
// Parameter:
//   dpe: Datenpunkt-Element (vollständiger Pfad)
//   configData: Mapping mit _pv_range Attributen (_min, _max, _incl_min, _incl_max)
// Return:
//   int errorCode: ERR_SUCCESS oder ERR_CONFIG_FAILED
// ----------------------------------------------------------------------------
int setPvRangeConfig(string dpe, mapping configData)
{
  logDebug("Setting _pv_range config for: " + dpe, "PvRangeConfig");

  // Validierung: _min und _max müssen vorhanden sein
  if (!mappingHasKey(configData, "_min") || !mappingHasKey(configData, "_max"))
  {
    logWarning("_pv_range requires _min and _max values", "PvRangeConfig");
    return ERR_CONFIG_FAILED;
  }

  float minVal = configData["_min"];
  float maxVal = configData["_max"];
  bool inclMin = mappingHasKey(configData, "_incl_min") ? configData["_incl_min"] : true;
  bool inclMax = mappingHasKey(configData, "_incl_max") ? configData["_incl_max"] : true;

  // _pv_range.._type setzen
  int rc = dpSetWait(dpe + ":_pv_range.._type", DPCONFIG_NONE);

  if (rc != 0)
  {
    dyn_errClass err = getLastError();
    logSevere("Failed to clear _pv_range config for '" + dpe + "': " + err, "PvRangeConfig");
    return ERR_CONFIG_FAILED;
  }

  rc = dpSetWait(dpe + ":_pv_range.._type", DPCONFIG_PV_RANGE);

  if (rc != 0)
  {
    dyn_errClass err = getLastError();
    logSevere("Failed to set _pv_range.._type for '" + dpe + "': " + err, "PvRangeConfig");
    return ERR_CONFIG_FAILED;
  }

  // Min, Max und Include-Flags setzen
  dyn_string dpes;
  dyn_anytype values;

  dynAppend(dpes, dpe + ":_pv_range.._min");
  dynAppend(values, minVal);

  dynAppend(dpes, dpe + ":_pv_range.._max");
  dynAppend(values, maxVal);

  dynAppend(dpes, dpe + ":_pv_range.._incl_min");
  dynAppend(values, inclMin);

  dynAppend(dpes, dpe + ":_pv_range.._incl_max");
  dynAppend(values, inclMax);

  rc = dpSetWait(dpes, values);

  if (rc != 0)
  {
    dyn_errClass err = getLastError();
    logSevere("Failed to set _pv_range values for '" + dpe + "': " + err, "PvRangeConfig");
    return ERR_CONFIG_FAILED;
  }

  logInfo("Successfully set _pv_range [" + minVal + ".." + maxVal + "] for: " + dpe, "PvRangeConfig");
  return ERR_SUCCESS;
}
