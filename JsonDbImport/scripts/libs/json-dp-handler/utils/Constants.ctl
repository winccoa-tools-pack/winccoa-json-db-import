// ============================================================================
// Constants.ctl - Gemeinsame Konstanten für JSON Importer
// ============================================================================
// Layer: Shared
// Beschreibung: Zentrale Definition aller Konstanten
// ============================================================================

#uses "CtrlPv2Admin"

// ----------------------------------------------------------------------------
// JSON Schema Version
// ----------------------------------------------------------------------------
const string JSON_SCHEMA_VERSION = "1.0";

// ----------------------------------------------------------------------------
// Config Type Konstanten (DPCONFIG_*)
// ----------------------------------------------------------------------------
// const int DPCONFIG_NONE = 0;
// const int DPCONFIG_GENERAL = 1;
const int DPCONFIG_ORIGINAL = 2;
const int DPCONFIG_PV_RANGE = 3;
const int DPCONFIG_ADDRESS = 4;
// const int DPCONFIG_ALERT_CLASS = 5;
const int DPCONFIG_ALERT_HDL = 6;
const int DPCONFIG_ARCHIVE = 16;
//const int DPCONFIG_DB_ARCHIVEINFO = 45;  // RDB Archive Config Type

// ----------------------------------------------------------------------------
// WinCC OA Element Type Konstanten (DPEL_*)
// Source: https://www.winccoa.com/documentation/WinCCOA/latest/en_US/Notes/data_types_for_dpes.html
// ----------------------------------------------------------------------------
// const int DPEL_STRUCT = 1;
// const int DPEL_DYN_CHAR = 3;
// const int DPEL_DYN_UINT = 4;
// const int DPEL_DYN_INT = 5;
// const int DPEL_DYN_FLOAT = 6;
// const int DPEL_DYN_BOOL = 7;
// const int DPEL_DYN_BIT32 = 8;
// const int DPEL_DYN_STRING = 9;
// const int DPEL_DYN_TIME = 10;
// const int DPEL_CHAR_STRUCT = 11;
// const int DPEL_UINT_STRUCT = 12;
// const int DPEL_INT_STRUCT = 13;
// const int DPEL_FLOAT_STRUCT = 14;
// const int DPEL_BOOL_STRUCT = 15;
// const int DPEL_BIT32_STRUCT = 16;
// const int DPEL_STRING_STRUCT = 17;
// const int DPEL_TIME_STRUCT = 18;
// const int DPEL_CHAR = 19;
// const int DPEL_UINT = 20;
// const int DPEL_INT = 21;
// const int DPEL_FLOAT = 22;
// const int DPEL_BOOL = 23;
// const int DPEL_BIT32 = 24;
// const int DPEL_STRING = 25;
// const int DPEL_TIME = 26;
// const int DPEL_DPID = 27;
// const int DPEL_DYN_DPID = 29;
// const int DPEL_TYPEREF = 41;
// const int DPEL_LANGSTRING = 42;
// const int DPEL_LANGSTRING_STRUCT = 43;
// const int DPEL_DYN_LANGSTRING = 44;
// const int DPEL_BLOB = 46;
// const int DPEL_BLOB_STRUCT = 47;
// const int DPEL_DYN_BLOB = 48;
// const int DPEL_LONG = 54;
// const int DPEL_LONG_STRUCT = 56;
// const int DPEL_ULONG = 58;
// const int DPEL_ULONG_STRUCT = 60;
// const int DPEL_BIT64 = 50;
// const int DPEL_BIT64_STRUCT = 52;
// const int DPEL_DYN_BIT64 = 51;
// const int DPEL_DYN_LONG = 55;
// const int DPEL_DYN_ULONG = 59;

// ----------------------------------------------------------------------------
// Error Codes
// ----------------------------------------------------------------------------
const int ERR_SUCCESS = 0;
const int ERR_FILE_NOT_FOUND = 1;
const int ERR_INVALID_JSON = 2;
const int ERR_SCHEMA_VALIDATION = 3;
const int ERR_TYPE_EXISTS = 4;
const int ERR_DP_EXISTS = 5;
const int ERR_CONFIG_FAILED = 6;
const int ERR_ROLLBACK_FAILED = 7;

// ----------------------------------------------------------------------------
// Master Datapoint Prefix
// ----------------------------------------------------------------------------
const string MASTER_DP_PREFIX = "_mp_";

// ----------------------------------------------------------------------------
// Config Names (für String-Zugriff)
// ----------------------------------------------------------------------------
const string CONFIG_COMMON = "_common";
const string CONFIG_LOCK = "_lock";
const string CONFIG_ORIGINAL = "_original";
const string CONFIG_GENERAL = "_general";
const string CONFIG_PV_RANGE = "_pv_range";
const string CONFIG_ARCHIVE = "_archive";
const string CONFIG_ALERT_CLASS = "_alert_class";
const string CONFIG_ALERT_HDL = "_alert_hdl";
const string CONFIG_ADDRESS = "_address";
