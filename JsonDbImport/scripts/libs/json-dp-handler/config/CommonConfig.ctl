// ============================================================================
// CommonConfig.ctl - Common Metadata Config Management
// ============================================================================
// Layer: Business Logic Layer
// Beschreibung: Verwaltung allgemeiner Metadaten (description, alias, unit, format)
// WinCC OA API: dpSetDescription(), dpSetAlias(), dpSetUnit(), dpSetWait()
// Referenz: https://www.winccoa.com/documentation/WinCCOA/latest/en_US/Referenz_PARA/Referenz_PARA-10.html
// ============================================================================

#uses "CtrlPv2Admin"
#uses "json-dp-handler/utils/Constants"
#uses "json-dp-handler/utils/Logger"

// ----------------------------------------------------------------------------
// setCommonConfig - Common Metadata setzen
// ----------------------------------------------------------------------------
// Parameter:
//   dpe: Datenpunkt-Element (vollständiger Pfad)
//   configData: Mapping mit common Attributen (description, alias, unit, format)
// Return:
//   int errorCode: ERR_SUCCESS oder ERR_CONFIG_FAILED
// ----------------------------------------------------------------------------
int setCommonConfig(string dpe, mapping configData)
{
  logDebug("Setting common config for: " + dpe, "CommonConfig");

  int errorCount = 0;

  // Description setzen mit dpSetDescription()
  if (mappingHasKey(configData, "description"))
  {
    string description = configData["description"];
    int rc = dpSetDescription(dpe, description);

    if (rc != 0)
    {
      dyn_errClass err = getLastError();
      logWarning("Failed to set description for '" + dpe + "': " + err, "CommonConfig");
      errorCount++;
    }
    else
    {
      logDebug("Set description = '" + description + "' for: " + dpe, "CommonConfig");
    }
  }

  // Alias setzen mit dpSetAlias()
  if (mappingHasKey(configData, "alias"))
  {
    string alias = configData["alias"];
    int rc = dpSetAlias(dpe, alias);

    if (rc != 0)
    {
      dyn_errClass err = getLastError();
      logWarning("Failed to set alias for '" + dpe + "': " + err, "CommonConfig");
      errorCount++;
    }
    else
    {
      logDebug("Set alias = '" + alias + "' for: " + dpe, "CommonConfig");
    }
  }

  // Unit setzen mit dpSetUnit()
  if (mappingHasKey(configData, "unit"))
  {
    string unit = configData["unit"];
    int rc = dpSetUnit(dpe, unit);

    if (rc != 0)
    {
      dyn_errClass err = getLastError();
      logWarning("Failed to set unit for '" + dpe + "': " + err, "CommonConfig");
      errorCount++;
    }
    else
    {
      logDebug("Set unit = '" + unit + "' for: " + dpe, "CommonConfig");
    }
  }

  // Format setzen mit dpSetFormat()
  if (mappingHasKey(configData, "format"))
  {
    string format = configData["format"];
    int rc = dpSetFormat(dpe, format);

    if (rc != 0)
    {
      dyn_errClass err = getLastError();
      logWarning("Failed to set format for '" + dpe + "': " + err, "CommonConfig");
      errorCount++;
    }
    else
    {
      logDebug("Set format = '" + format + "' for: " + dpe, "CommonConfig");
    }
  }

  if (errorCount > 0)
  {
    logWarning("Set common config with " + errorCount + " errors for: " + dpe, "CommonConfig");
    return ERR_CONFIG_FAILED;
  }

  logInfo("Successfully set common config for: " + dpe, "CommonConfig");
  return ERR_SUCCESS;
}
