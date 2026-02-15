# JSON Schema für dpType + Instances Import

## Konzept
Eine JSON-Datei repräsentiert genau **einen Datenpunkttyp** mit:
- dpType Definition (Struktur + Elemente)
- Optional: Master-Datenpunkt (Vorlage mit Default-Configs)
- N Instanzen (konkrete Datenpunkte mit individuellen Configs)

Dies bildet exakt das WinCC OA Para-Konzept ab.

## Schema Struktur

```json
{
  "version": "1.0",
  "description": "Optional: Beschreibung der JSON-Datei",
  
  "dpType": {
    "name": "TypeName",
    "description": "Optional: Beschreibung des dpTypes",
    "createMasterDp": true,
    "masterDpName": "_TypeName",
    
    "elements": [
      {
        "name": "ElementName",
        "type": "DPEL_TYPE",
        "defaultConfigs": {
          "_configName": {
            "key": "value"
          }
        }
      }
    ]
  },
  
  "instances": [
    {
      "name": "InstanceName",
      "description": "Optional: Beschreibung der Instanz",
      "configs": {
        "ElementName": {
          "_configName": {
            "key": "value"
          }
        }
      }
    }
  ]
}
```

## Felder im Detail

### Root Level
- `version` (string, required): Schema-Version (aktuell "1.0")
- `description` (string, optional): Beschreibung der Datei
- `dpType` (object, required): dpType Definition
- `instances` (array, optional): Liste von Instanzen

### dpType Object
- `name` (string, required): Name des dpTypes (z.B. "Motor")
- `description` (string, optional): Beschreibung des Types
- `createMasterDp` (bool, required): Soll Master-DP erstellt werden?
- `masterDpName` (string, optional): Name des Master-DP (nur wenn createMasterDp=true)
- `elements` (array, required): Liste der Elemente

### dpType.elements[] Object
- `name` (string, required): Name des Elements (z.B. "Speed")
- `type` (string, required): Elementtyp (DPEL_INT, DPEL_FLOAT, DPEL_BOOL, DPEL_STRING, etc.)
- `defaultConfigs` (object, optional): Default-Konfigurationen für Master-DP
  - Config-Name als Key (z.B. "_original", "_alert_hdl")
  - Config-Daten als Value (mapping)

### instances[] Object
- `name` (string, required): Name der Instanz (z.B. "Motor001")
- `description` (string, optional): Beschreibung der Instanz
- `configs` (object, optional): Element-spezifische Konfigurationen
  - Element-Name als Key (z.B. "Speed", "Status")
  - Config-Objekt als Value:
    - Config-Name als Key (z.B. "_original")
    - Config-Daten als Value

## Beispiel: Motor mit 3 Instanzen

```json
{
  "version": "1.0",
  "description": "Motor type with speed sensor and status",
  
  "dpType": {
    "name": "Motor",
    "description": "Standard motor type",
    "createMasterDp": true,
    "masterDpName": "_Motor",
    
    "elements": [
      {
        "name": "Speed",
        "type": "DPEL_FLOAT",
        "defaultConfigs": {
          "_original": {
            "_value": 0.0
          }
        }
      },
      {
        "name": "Status",
        "type": "DPEL_INT",
        "defaultConfigs": {
          "_original": {
            "_value": 0
          }
        }
      },
      {
        "name": "Running",
        "type": "DPEL_BOOL",
        "defaultConfigs": {
          "_original": {
            "_value": false
          }
        }
      },
      {
        "name": "Temperature",
        "type": "DPEL_FLOAT",
        "defaultConfigs": {
          "_original": {
            "_value": 0.0
          }
        }
      }
    ]
  },
  
  "instances": [
    {
      "name": "Motor001",
      "description": "Production line motor 1",
      "configs": {
        "Speed": {
          "_original": {
            "_value": 1500.0
          }
        },
        "Status": {
          "_original": {
            "_value": 1
          }
        },
        "Running": {
          "_original": {
            "_value": true
          }
        },
        "Temperature": {
          "_original": {
            "_value": 45.2
          }
        }
      }
    },
    {
      "name": "Motor002",
      "description": "Production line motor 2",
      "configs": {
        "Speed": {
          "_original": {
            "_value": 1800.0
          }
        },
        "Status": {
          "_original": {
            "_value": 1
          }
        },
        "Running": {
          "_original": {
            "_value": true
          }
        },
        "Temperature": {
          "_original": {
            "_value": 52.8
          }
        }
      }
    },
    {
      "name": "Motor003",
      "description": "Warehouse motor",
      "configs": {
        "Speed": {
          "_original": {
            "_value": 1200.0
          }
        },
        "Status": {
          "_original": {
            "_value": 0
          }
        },
        "Running": {
          "_original": {
            "_value": false
          }
        },
        "Temperature": {
          "_original": {
            "_value": 25.0
          }
        }
      }
    }
  ]
}
```

## Beispiel: Type OHNE Master-DP

```json
{
  "version": "1.0",
  "description": "Sensor type without master DP",
  
  "dpType": {
    "name": "TempSensor",
    "createMasterDp": false,
    
    "elements": [
      {
        "name": "Value",
        "type": "DPEL_FLOAT"
      },
      {
        "name": "Quality",
        "type": "DPEL_INT"
      }
    ]
  },
  
  "instances": [
    {
      "name": "Sensor001",
      "configs": {
        "Value": {
          "_original": {
            "_value": 22.5
          }
        }
      }
    }
  ]
}
```

## Validierungsregeln

1. **Root Level:**
   - `version` muss vorhanden sein
   - `dpType` muss vorhanden sein
   - `instances` ist optional (kann leeres Array sein)

2. **dpType:**
   - `name` muss vorhanden sein und darf nicht leer sein
   - `createMasterDp` muss boolean sein
   - Wenn `createMasterDp=true`, sollte `masterDpName` gesetzt sein
   - `elements` muss Array mit mindestens 1 Element sein

3. **dpType.elements[]:**
   - `name` muss vorhanden sein
   - `type` muss gültiger DPEL_* Typ sein
   - `defaultConfigs` ist optional

4. **instances[]:**
   - `name` muss vorhanden sein und eindeutig innerhalb instances
   - `configs` ist optional
   - Config-Element-Namen müssen in dpType.elements existieren
