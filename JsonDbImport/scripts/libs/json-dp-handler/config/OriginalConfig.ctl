// ============================================================================
// OriginalConfig.ctl - _original Config Management
// ============================================================================
// Layer: Business Logic Layer
// Beschreibung: Verwaltung der _original Config (Originalwert und Status)
// WinCC OA API: dpSet(), dpSetWait(), dpGet()
// Referenz: https://www.winccoa.com/documentation/WinCCOA/latest/en_US/Notes/dpconfig_original.html
// ============================================================================

#uses "CtrlPv2Admin"
#uses "json-dp-handler/utils/Constants"
#uses "json-dp-handler/utils/Logger"

// ----------------------------------------------------------------------------
// setOriginalConfig - _original Config setzen
// ----------------------------------------------------------------------------
// Parameter:
//   dpe: Datenpunkt-Element (vollständiger Pfad)
//   configData: Mapping mit _original Attributen (_value, userbits, etc.)
// Return:
//   int errorCode: ERR_SUCCESS oder ERR_CONFIG_FAILED
// ----------------------------------------------------------------------------
int setOriginalConfig(string dpe, mapping configData)
{
  logDebug("Setting _original config for: " + dpe, "OriginalConfig");

  int errorCount = 0;

  // _active setzen falls vorhanden (Config aktivieren/deaktivieren)
  if (mappingHasKey(configData, "active"))
  {
    bool active = configData["active"];
    int rc = dpSetWait(dpe + ":_original.._active", active);

    if (rc != 0)
    {
      dyn_errClass err = getLastError();
      logWarning("Failed to set _original.._active for '" + dpe + "': " + err, "OriginalConfig");
      errorCount++;
    }
    else
    {
      logDebug("Set _original.._active = " + active + " for: " + dpe, "OriginalConfig");
    }
  }

  // _value setzen falls vorhanden
  if (mappingHasKey(configData, "value"))
  {
    anytype value = configData["value"];
    int rc = dpSetWait(dpe + ":_original.._value", value);

    if (rc != 0)
    {
      dyn_errClass err = getLastError();
      logWarning("Failed to set _original.._value for '" + dpe + "': " + err, "OriginalConfig");
      errorCount++;
    }
    else
    {
      logDebug("Set _original.._value = " + value + " for: " + dpe, "OriginalConfig");
    }
  }

  // User-Bits setzen (userbit1-32)
  for (int i = 1; i <= 32; i++)
  {
    string bitKey = "userbit" + i;

    if (mappingHasKey(configData, bitKey))
    {
      bool bitValue = configData[bitKey];
      int rc = dpSetWait(dpe + ":_original.._userbit" + i, bitValue);

      if (rc != 0)
      {
        dyn_errClass err = getLastError();
        logWarning("Failed to set _original.._userbit" + i + " for '" + dpe + "': " + err, "OriginalConfig");
        errorCount++;
      }
      else
      {
        logDebug("Set _original.._userbit" + i + " = " + bitValue + " for: " + dpe, "OriginalConfig");
      }
    }
  }

  // _exp_inv (explizit invalid) setzen falls vorhanden
  if (mappingHasKey(configData, "exp_inv"))
  {
    bool expInv = configData["exp_inv"];
    int rc = dpSetWait(dpe + ":_original.._exp_inv", expInv);

    if (rc != 0)
    {
      dyn_errClass err = getLastError();
      logWarning("Failed to set _original.._exp_inv for '" + dpe + "': " + err, "OriginalConfig");
      errorCount++;
    }
    else
    {
      logDebug("Set _original.._exp_inv = " + expInv + " for: " + dpe, "OriginalConfig");
    }
  }

  if (errorCount > 0)
  {
    logWarning("Set _original config with " + errorCount + " errors for: " + dpe, "OriginalConfig");
    return ERR_CONFIG_FAILED;
  }

  logInfo("Successfully set _original config for: " + dpe, "OriginalConfig");
  return ERR_SUCCESS;
}
