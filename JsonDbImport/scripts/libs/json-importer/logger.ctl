//// ---------------------------------------------------------------------------
//// $License: NOLICENSE
//// ---------------------------------------------------------------------------
//// @file $relPath
//// @copyright $copyright
//// @author z042e1r
//// ---------------------------------------------------------------------------

//// ---------------------------------------------------------------------------
//// libraries.
//// ---------------------------------------------------------------------------

//// ---------------------------------------------------------------------------

//// ---------------------------------------------------------------------------
//// variables and constants.
//// ---------------------------------------------------------------------------

// Log Level Constants
const int LOG_LEVEL_DEBUG   = 0;
const int LOG_LEVEL_INFO    = 1;
const int LOG_LEVEL_WARNING = 2;
const int LOG_LEVEL_SEVERE  = 3;
const int LOG_LEVEL_FATAL   = 4;

// Default Configuration Values
const string DEFAULT_LOG_LEVEL = "DEBUG";
const bool DEFAULT_LOG_TO_WINCCOA = false;
const bool DEFAULT_LOG_TO_FILE = false;
const bool DEFAULT_LOG_TO_PVSS = true;
const bool DEFAULT_LOG_WITH_STACKTRACE = false;
const string DEFAULT_LOG_FILENAME = "SimarisControl";

// Global Variables
string g_LogLevel;
bool g_LogToWinCCOA;
bool g_LogToFile;
bool g_LogToPVSS;
bool g_LogWithStackTrace;
string g_LogFileName;
int g_CurrentLogLevel = LOG_LEVEL_INFO;  // Default: INFO

// Cache for resolved paths (filename -> fullPath)
mapping g_ResolvedPathsCache;

/// Maps string log level to numeric value
/// @param levelStr String from config (e.g. "DEBUG", "INFO", "WARNING", "ERROR")
/// @return Numeric log level or -1 for invalid value
int mapLogLevelStringToInt(string levelStr)
{
  // Normalize to uppercase for case-insensitive comparison
  levelStr = strtoupper(strltrim(strrtrim(levelStr)));

  if (levelStr == "DEBUG")   return LOG_LEVEL_DEBUG;

  if (levelStr == "INFO")    return LOG_LEVEL_INFO;

  if (levelStr == "WARNING") return LOG_LEVEL_WARNING;

  if (levelStr == "FATAL")   return LOG_LEVEL_FATAL;

  if (levelStr == "SEVERE")  return LOG_LEVEL_SEVERE;

  // Invalid value
  return -1;
}

/// Returns string representation of a log level
/// @param level Numeric log level
/// @return String representation
string logLevelToString(int level)
{
  if (level == LOG_LEVEL_DEBUG)   return "DEBUG";

  if (level == LOG_LEVEL_INFO)    return "INFO";

  if (level == LOG_LEVEL_WARNING) return "WARNING";

  if (level == LOG_LEVEL_FATAL)   return "FATAL";

  if (level == LOG_LEVEL_SEVERE)  return "SEVERE";

  return "UNKNOWN";
}

/// Reads log configuration from config file and validates
void getLogConfigPara()
{
  int iRet = -1;

  // Read logLevel from config, use default if not found
  iRet = paCfgReadValue(getPath(CONFIG_REL_PATH, "config"), "log", "logLevel", g_LogLevel);

  if (iRet != 0)
  {
    g_LogLevel = DEFAULT_LOG_LEVEL;
  }

  // Read log method flags
  iRet = paCfgReadValue(getPath(CONFIG_REL_PATH, "config"), "log", "logToWinCCOA", g_LogToWinCCOA);

  if (iRet != 0)
  {
    g_LogToWinCCOA = DEFAULT_LOG_TO_WINCCOA;
  }

  iRet = paCfgReadValue(getPath(CONFIG_REL_PATH, "config"), "log", "logToFile", g_LogToFile);

  if (iRet != 0)
  {
    g_LogToFile = DEFAULT_LOG_TO_FILE;
  }

  iRet = paCfgReadValue(getPath(CONFIG_REL_PATH, "config"), "log", "logToPVSS", g_LogToPVSS);

  if (iRet != 0)
  {
    g_LogToPVSS = DEFAULT_LOG_TO_PVSS;
  }

  iRet = paCfgReadValue(getPath(CONFIG_REL_PATH, "config"), "log", "logFileName", g_LogFileName);

  if (iRet != 0)
  {
    g_LogFileName = DEFAULT_LOG_FILENAME;
  }

  // Automatically append .log if not present
  if (g_LogFileName != "" && strpos(g_LogFileName, ".") == -1)
  {
    g_LogFileName = g_LogFileName + ".log";
  }

  iRet = paCfgReadValue(getPath(CONFIG_REL_PATH, "config"), "log", "logWithStackTrace", g_LogWithStackTrace);

  if (iRet != 0)
  {
    g_LogWithStackTrace = DEFAULT_LOG_WITH_STACKTRACE;
  }

  // Validate and map log level
  int mappedLevel = mapLogLevelStringToInt(g_LogLevel);

  if (mappedLevel == -1)
  {
    // Invalid log level in config, use default
    g_LogLevel = DEFAULT_LOG_LEVEL;
    g_CurrentLogLevel = mapLogLevelStringToInt(DEFAULT_LOG_LEVEL);
  }
  else
  {
    g_CurrentLogLevel = mappedLevel;
  }
}

/// Prints current logger configuration (for diagnostic purposes)
/// Writes all config values to WinCC OA Logger (DebugN)
void printLoggerConfig()
{
  getLogConfigPara();
  DebugN("========================================");
  DebugN("=== Logger Configuration ===");
  DebugN("========================================");
  DebugN("Log Level (String):       " + g_LogLevel);
  DebugN("Log Level (Numeric):      " + g_CurrentLogLevel + " (" + logLevelToString(g_CurrentLogLevel) + ")");
  DebugN("----------------------------------------");
  DebugN("Log to WinCC OA:          " + (g_LogToWinCCOA ? "ENABLED" : "DISABLED"));
  DebugN("Log to File:              " + (g_LogToFile ? "ENABLED" : "DISABLED"));
  DebugN("Log to PVSS:              " + (g_LogToPVSS ? "ENABLED" : "DISABLED"));
  DebugN("----------------------------------------");
  DebugN("Log File Name:            " + g_LogFileName);
  DebugN("Resolved File Path:       " + getPath(LOG_REL_PATH, "logs/" + g_LogFileName));
  DebugN("PVSS Log Path:            " + getPath(LOG_REL_PATH, "PVSS_II.log"));
  DebugN("----------------------------------------");
  DebugN("Include Stack Trace:      " + (g_LogWithStackTrace ? "YES" : "NO"));
  DebugN("========================================");
}

/// Converts varargs to a single string
/// @param ... Variable arguments (any type)
/// @return Complete message string
string argsToString(...)
{
  string result = "";
  int len;
  va_list parameters;

  len = va_start(parameters);

  // Build complete message string from all arguments
  for (int i = 1; i <= len; i++)
  {
    // Add space between elements (except before first element)
    if (i > 1)
      result += " ";

    // Convert to string and append
    result += (string)parameters[i];
  }

  va_end(parameters);
  return result;
}

// Helper functions with varargs support
void logDebug(...)
{
  string msg = "";
  int len;
  va_list parameters;
  len = va_start(parameters);

  for (int i = 1; i <= len; i++)
  {
    if (i > 1) msg += " ";

    msg += (string)parameters[i];
  }

  va_end(parameters);
  logMessageInternal(LOG_LEVEL_DEBUG, msg);
}

void logInfo(...)
{
  string msg = "";
  int len;
  va_list parameters;
  len = va_start(parameters);

  for (int i = 1; i <= len; i++)
  {
    if (i > 1) msg += " ";

    msg += (string)parameters[i];
  }

  va_end(parameters);
  logMessageInternal(LOG_LEVEL_INFO, msg);
}

void logWarning(...)
{
  string msg = "";
  int len;
  va_list parameters;
  len = va_start(parameters);

  for (int i = 1; i <= len; i++)
  {
    if (i > 1) msg += " ";

    msg += (string)parameters[i];
  }

  va_end(parameters);
  logMessageInternal(LOG_LEVEL_WARNING, msg);
}

void logSevere(...)
{
  string msg = "";
  int len;
  va_list parameters;
  len = va_start(parameters);

  for (int i = 1; i <= len; i++)
  {
    if (i > 1) msg += " ";

    msg += (string)parameters[i];
  }

  va_end(parameters);
  logMessageInternal(LOG_LEVEL_SEVERE, msg);
}

void logFatal(...)
{
  string msg = "";
  int len;
  va_list parameters;
  len = va_start(parameters);

  for (int i = 1; i <= len; i++)
  {
    if (i > 1) msg += " ";

    msg += (string)parameters[i];
  }

  va_end(parameters);
  logMessageInternal(LOG_LEVEL_FATAL, msg);
}

/// Generates timestamp string in format: YYYY.MM.DD HH:MM:SS.mmm
/// @return Formatted timestamp
string generateTimestamp()
{
  time now = getCurrentTime();
  int ms = milliSecond(now);
  string timestr = "";
  sprintf(timestr, "%04d.%02d.%02d %02d:%02d:%02d.%03d",
          year(now), month(now), day(now),
          hour(now), minute(now), second(now), ms);
  return timestr;
}

/// Helper: Normalizes path (backslashes to slashes, remove trailing slash)
/// @param path Path to normalize
/// @return Normalized path
string normalizePath(string path)
{
  strreplace(path, "\\", "/");

  int len = strlen(path);

  if (len > 0 && substr(path, len - 1, 1) == "/")
  {
    path = substr(path, 0, len - 1);
  }

  return path;
}

/// Helper: Fixes duplicated path segments
/// @param path Path with possible duplicates
/// @return Cleaned path
string fixDuplicatePath(string path)
{
  path = normalizePath(path);

  // Case 1: Double slash (Linux)
  int pos = strpos(path, "//", 1);

  if (pos > 0)
  {
    return substr(path, pos + 2);
  }

  // Case 2: Windows - second drive letter (e.g. "C:/path/D:")
  int len = strlen(path);

  for (int i = 3; i < len - 1; i++)
  {
    if (substr(path, i, 1) == "/" && i + 2 < len && substr(path, i + 2, 1) == ":")
    {
      return substr(path, i + 1);
    }
  }

  return path;
}

/// Reads all proj_path entries from config file
/// @return Array with all project paths
dyn_string getProjectPathsFromConfig()
{
  dyn_string projPaths;

  string projPath = getPath(PROJ_PATH);
  projPath = fixDuplicatePath(projPath);
  string relConfigPath = CONFIG_REL_PATH + "config";
  string configPath = projPath + "/" + relConfigPath;

  if (!isfile(configPath))
    return projPaths;

  string fileContent;
  bool ok = fileToString(configPath, fileContent);

  if (!ok || fileContent == "")
    return projPaths;

  dyn_string lines = strsplit(fileContent, "\n");

  for (int i = 1; i <= dynlen(lines); i++)
  {
    string line = lines[i];
    strreplace(line, "\r", "");

    // Trim whitespace
    while (strlen(line) > 0 && substr(line, 0, 1) == " ")
      line = substr(line, 1);

    // Skip comments and empty lines
    if (line == "" || substr(line, 0, 1) == "#")
      continue;

    if (strpos(line, "proj_path") == -1)
      continue;

    // Parse: proj_path = "..."
    string key, value;
    int parsed = sscanf(line, "%s = \"%[^\"]\"", key, value);

    if (parsed == 2 && key == "proj_path")
    {
      dynAppend(projPaths, value);
    }
  }

  return projPaths;
}

/// Attempts to find the full path of a file at runtime
/// Uses cache + isfile() for maximum performance
/// Searches all project paths from config
/// @param filename File name (e.g. "myScript.ctl")
/// @return Full path or empty string if not found
string resolveScriptFullPath(string filename)
{
  if (filename == "")
    return "";

  // If filename is already a path (contains ":" or "/" or "\"), return it
  if (patternMatch("*:*", filename) || patternMatch("*/*", filename) || patternMatch("*\\*", filename))
    return filename;

  // Cache lookup (instant on repeated call)
  if (mappingHasKey(g_ResolvedPathsCache, filename))
    return g_ResolvedPathsCache[filename];

  // Get all project paths from config
  dyn_string projPaths = getProjectPathsFromConfig();

  // Build most likely paths (in priority order)
  dyn_string candidates;

  // For each project path: search only scripts/ (libs is underneath)
  for (int p = 1; p <= dynlen(projPaths); p++)
  {
    string projPath = normalizePath(projPaths[p]);
    dynAppend(candidates, projPath + "/scripts/libs/" + filename);  // Highest priority
    dynAppend(candidates, projPath + "/scripts/" + filename);
  }

  // Fast test with isfile() (no filesystem scan!)
  for (int i = 1; i <= dynlen(candidates); i++)
  {
    if (isfile(candidates[i]))
    {
      g_ResolvedPathsCache[filename] = candidates[i]; // Save to cache
      return candidates[i];
    }
  }

  // Fallback: Recursive search with DIR for each project path
  for (int p = 1; p <= dynlen(projPaths); p++)
  {
    string projPath = normalizePath(projPaths[p]);
    string searchPath = projPath + "/scripts";
    strreplace(searchPath, "/", "\\"); // Windows path

    string cmd = "DIR \"" + searchPath + "\\" + filename + "\" /s /b";
    string out, err;
    system(cmd, out, err);

    if (out != "")
    {
      dyn_string lines = strsplit(out, "\n");

      for (int l = 1; l <= dynlen(lines); l++)
      {
        string candidate = lines[l];
        strreplace(candidate, "\r", "");
        strreplace(candidate, "\n", "");

        if (candidate != "")
        {
          g_ResolvedPathsCache[filename] = candidate; // Save to cache
          return candidate;
        }
      }
    }
  }

  return ""; // Not found
}

/// Processes stack trace and returns formatted lines
/// @return Array with formatted stack trace lines
dyn_string processStackTrace()
{
  dyn_string processed;
  dyn_string st = getStackTrace();

  for (int i = 1; i <= dynlen(st); i++)
  {
    string s = st[i];

    // Clean control characters
    strreplace(s, "\"", "");
    strreplace(s, "\\n", "");
    strreplace(s, "\\r", "");

    // Remove numbering prefix (e.g. "1: ")
    int idx = 0;
    int L = strlen(s);

    while (idx < L && (substr(s, idx, 1) == " " ||
                       (substr(s, idx, 1) >= "0" && substr(s, idx, 1) <= "9") ||
                       substr(s, idx, 1) == ":"))
      idx++;

    if (idx > 0 && idx < L)
      s = substr(s, idx, L - idx);

    // Trim leading spaces
    while (strlen(s) > 0 && substr(s, 0, 1) == " ")
      s = substr(s, 1, strlen(s) - 1);

    // Parse the element: search for " at <file>:<line>"
    int atP = -1, colonP = -1;
    int sLen = strlen(s);

    for (int j = 0; j <= sLen - 4; j++)
      if (substr(s, j, 4) == " at ") { atP = j; break; }

    for (int j = sLen - 1; j >= 0; j--)
      if (substr(s, j, 1) == ":") { colonP = j; break; }

    if (atP != -1 && colonP != -1 && colonP > atP)
    {
      // Extract filename from " at <file>:<line>"
      string extractedFile = substr(s, atP + 4, colonP - (atP + 4));

      // If no path (no ":", "/", "\"), call resolver
      if (!patternMatch("*:*", extractedFile) &&
          !patternMatch("*/*", extractedFile) &&
          !patternMatch("*\\\\*", extractedFile))
      {
        string resolvedFile = resolveScriptFullPath(extractedFile);

        if (resolvedFile != "")
        {
          // Replace filename in string with resolved path
          string before = substr(s, 0, atP + 4);
          string after = substr(s, colonP, strlen(s) - colonP);
          s = before + resolvedFile + after;
        }
      }
    }

    dynAppend(processed, s);
  }

  return processed;
}

/// Generates formatted stack trace string
/// @return Formatted stack trace with script info and all entries (without logger-internal calls)
string generateStackTraceString()
{
  string stackTraceStr = "";
  dyn_string processed = processStackTrace();

  // Find first non-logger entry for script/line info
  string firstRelevant = "";

  for (int i = dynlen(processed); i >= 1; i--)
  {
    if (strpos(processed[i], "logger.ctl") == -1)
    {
      firstRelevant = processed[i];
      break;
    }
  }

  // Extract script and line from first relevant stack trace element
  if (firstRelevant != "")
  {
    int atPos = strpos(firstRelevant, " at ");
    int lastColon = -1;

    for (int i = strlen(firstRelevant) - 1; i >= 0; i--)
    {
      if (substr(firstRelevant, i, 1) == ":")
      {
        lastColon = i;
        break;
      }
    }

    if (atPos != -1 && lastColon != -1 && lastColon > atPos)
    {
      string funcName = substr(firstRelevant, 0, atPos);
      string scriptFile = substr(firstRelevant, atPos + 4, lastColon - (atPos + 4));
      string lineNum = substr(firstRelevant, lastColon + 1, strlen(firstRelevant) - (lastColon + 1));

      stackTraceStr += "    Script: " + scriptFile + "\n";
      stackTraceStr += "    Line: " + lineNum + ", " + funcName + "\n";
    }
  }

  stackTraceStr += "    Stacktrace:\n";

  // Stack trace entries (skip logger.ctl-internal calls)
  int k = 1;

  for (int i = 1; i <= dynlen(processed); i++)
  {
    string entry = processed[i];

    // Skip logger-internal calls
    if (strpos(entry, "logger.ctl") != -1)
      continue;

    stackTraceStr += "        " + k + ": " + entry + "\n";
    k++;
  }

  return stackTraceStr;
}

/// Formats log message for own log file
/// Format: TIMESTAMP, SimaCtrl, LEVEL, MSG (no prefix, no comma at end)
/// @param timestamp Timestamp string
/// @param levelStr Log level as string
/// @param msg Log message
/// @param includeStackTrace Whether stack trace should be appended
/// @return Formatted log message for file
string formatForFile(string timestamp, string levelStr, string msg, bool includeStackTrace)
{
  string formatted = timestamp + ", " + levelStr + ", " + msg + "\n";

  if (includeStackTrace)
  {
    formatted += generateStackTraceString();
  }

  return formatted;
}

/// Formats log message for PVSS log
/// Format: WCCOActrl (0), TIMESTAMP, SimaCtrl, LEVEL, 0, MSG (no comma at end)
/// @param timestamp Timestamp string
/// @param levelStr Log level as string
/// @param msg Log message
/// @param includeStackTrace Whether stack trace should be appended
/// @return Formatted log message for PVSS
string formatForPVSS(string timestamp, string levelStr, string msg, bool includeStackTrace)
{
  string formatted = "WCCOActrl    (0), " + timestamp + ", SimaCtrl, " + levelStr + ",     0, " + msg + "\n";

  if (includeStackTrace)
  {
    formatted += generateStackTraceString();
  }

  return formatted;
}

/// Formats log message for WinCC OA DebugN
/// Format: TIMESTAMP, SimaCtrl, LEVEL, MSG (compact)
/// @param timestamp Timestamp string
/// @param levelStr Log level as string
/// @param msg Log message
/// @return Formatted log message for DebugN
string formatForDebugN(string timestamp, string levelStr, string msg)
{
  return timestamp + ", SimaCtrl, " + levelStr + ", " + msg;
}

/// Writes log message to external file
/// @param formattedMsg Formatted log message
/// @return True on success
bool writeToFile(string formattedMsg)
{
  if (!g_LogToFile)
    return true; // Disabled, no error

  // Build path: LOG_REL_PATH/logs/FileName
  string logPath = getPath(LOG_REL_PATH);
  string logFilePath = logPath + g_LogFileName;

  // Check if directory exists
  // string logDir = dirName(logFilePath);
  // if (!isdir(logDir))
  // {
  //   if (!mkdir(logDir))
  //   {
  //     DebugN("ERROR: Could not create log directory: " + logDir);
  //     return false;
  //   }
  // }

  // Open file in append mode
  file f = fopen(logFilePath, "a+");

  if (f == 0)
  {
    DebugN("ERROR: Could not open log file: " + logPath);
    return false;
  }

  fputs(formattedMsg, f);
  fclose(f);
  return true;
}

/// Writes log message to PVSS log file
/// @param formattedMsg Formatted log message
/// @return True on success
bool writeToPVSS(string formattedMsg)
{
  if (!g_LogToPVSS)
    return true; // Disabled, no error

  string pvssLogPath = getPath(LOG_REL_PATH, "PVSS_II.log");
  string pvssLogDir = dirName(pvssLogPath);

  // Create directory if necessary
  if (!isdir(pvssLogDir))
  {
    if (!mkdir(pvssLogDir))
    {
      DebugN("ERROR: Could not create PVSS log directory: " + pvssLogDir);
      return false;
    }
  }

  file f = fopen(pvssLogPath, "a+");

  if (f == 0)
  {
    DebugN("ERROR: Could not open PVSS log file: " + pvssLogPath);
    return false;
  }

  fputs(formattedMsg, f);
  fclose(f);
  return true;
}

/// Writes log message to WinCC OA (DebugN)
/// @param formattedMsg Formatted log message
void writeToWinCCOA(string formattedMsg)
{
  if (!g_LogToWinCCOA)
    return; // Disabled

  DebugN(formattedMsg);
}

/// Internal log message implementation (receives pre-formatted string)
/// @param level Numeric log level of message
/// @param msg Log message (already formatted as string)
void logMessageInternal(int level, string msg)
{
  // 0. Read configuration if not done yet
  getLogConfigPara();

  // 1. Level filtering (early exit for performance)
  if (level < g_CurrentLogLevel)
    return;

  // 2. Generate timestamp
  string timestamp = generateTimestamp();

  // 3. Level string
  string levelStr = logLevelToString(level);

  // 4. Stack trace only if configured
  bool includeStackTrace = g_LogWithStackTrace;

  // 5. Format log messages for each destination separately
  string msgFile = formatForFile(timestamp, levelStr, msg, includeStackTrace);
  string msgPVSS = formatForPVSS(timestamp, levelStr, msg, includeStackTrace);
  string msgDebugN = formatForDebugN(timestamp, levelStr, msg);

  // 6. Write to configured destinations
  writeToFile(msgFile);
  writeToPVSS(msgPVSS);
  writeToWinCCOA(msgDebugN);
}

/// Public log message API with varargs support
/// Usage: logMessage(LOG_LEVEL_INFO, "Value:", iVal, "Status:", bStatus);
/// @param level Numeric log level of message
/// @param ... Variable arguments (any type) - will be concatenated to message string
void logMessage(int level, ...)
{
  string msg = "";
  int len;
  va_list parameters;

  len = va_start(parameters);

  for (int i = 1; i <= len; i++)
  {
    if (i > 1)
      msg += " ";

    msg += (string)parameters[i];
  }

  va_end(parameters);

  // Call internal implementation
  logMessageInternal(level, msg);
}