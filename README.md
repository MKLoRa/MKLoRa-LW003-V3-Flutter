# MKLoRa LW003-B V3 Flutter

Flutter client for **LW003-B V3** Bluetooth-to-LoRaWAN gateway devices. Supports BLE scanning, connection, parameter read/write, disconnect notifications, LoRa configuration, scan report strategies, Bluetooth filter rules, T&H sampling settings, debug log export, and Nordic DFU firmware updates on Android and iOS.

Native Android reference: `LW003-B_V3_Android`  
Protocol reference: `LW003_V3协议文档_v3.6.md`

## Scanning

- Service Data UUID: `0000aa0a-0000-1000-8000-00805f9b34fb`
- Manufacturer data: 15 bytes (MAC at bytes 9–14 in scan response) for iOS-compatible display and DFU addressing on Android

## BLE layer (`lib/ble/`)

| File | Role |
|------|------|
| `lw003v3_ble_client.dart` | GATT connect, framed read/write, notify |
| `lw003v3_param_key.dart` | `ParamsKeyEnum` (LW003-B V3.6) |
| `lw003v3_protocol_named_api.dart` | Named read/write helpers |
| `lw003v3_device_session.dart` | Session entry after connect + password |

## Package name

`lw003v3_flutter`
