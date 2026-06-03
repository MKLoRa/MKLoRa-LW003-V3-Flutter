# MKLoRa LW004-PB Flutter

Flutter client for LW004-PB V3 devices. Supports BLE scanning, connection, parameter read/write, disconnect notifications, LoRa configuration, positioning (BLE / GPS), device modes (periodic / timing / motion), auxiliary features (man-down, downlink positioning, alarm SOS/alert), beacon filter rules, debug log export, and Nordic DFU firmware updates on Android and iOS physical devices.

Native Android reference project: `LW004-PB_V3_Android`.

## Requirements

- Flutter SDK `^3.12.0`
- Android / iOS **physical device** (simulators do not support BLE)
- iOS: grant Bluetooth permission on first launch; run `pod install` in `ios/` when using CocoaPods

## Quick Start

```bash
flutter pub get
flutter run
```

The app opens on the scan page. Tap **CONNECT** on a device to connect and open the detail page.

---

## Project Structure

```
lib/
├── ble/                    # BLE connection and LW004-PB protocol layer
│   ├── lw004pb_ble_client.dart       # Connect, read/write frames, Notify handling
│   ├── lw004pb_protocol_api.dart     # Generic readParam / writeParam / writePacketParam
│   ├── lw004pb_protocol_named_api.dart  # Named helpers (readLoraMode, etc.)
│   ├── lw004pb_device_session.dart   # Session wrapper (connection + API entry)
│   ├── lw004pb_protocol_logger.dart  # Debug protocol logging
│   ├── lw004pb_data_codec.dart       # Payload encode/decode (filters, LoRa, etc.)
│   ├── lw004pb_param_key.dart        # Parameter keys (ParamsKeyEnum)
│   ├── lw004pb_debug_log_file.dart   # Debugger Mode log file persistence
│   └── lw004pb_disconnect_event.dart # Disconnect notify types and messages
├── dfu/                    # Nordic DFU upgrade
├── models/                 # Scan result models
├── viewmodels/             # Scan page ViewModel
└── ui/                     # Pages and widgets
packages/
└── nordic_dfu/             # Local fork with disableMtuRequest support
```

---

## 1. Scanning for Devices

Scanning is handled by `BleScanViewModel` via `flutter_blue_plus`, filtering LW004-PB advertisements by:

- Service Data UUID: `0000aa07-0000-1000-8000-00805f9b34fb`
- Parsed fields (aligned with native `BleDeviceInfo`):
  - `deviceType` at byte 0 of Service Data
  - `passwordEnabled` at manufacturer data byte 10
  - `batteryPercent` at manufacturer data byte 7
  - `batteryVoltageMv` at manufacturer data bytes 8–9
  - `workMode` at manufacturer data byte 11
  - MAC address from manufacturer data bytes 0–5 (scan response), not the BLE peripheral UUID
  - Scan interval derived from successive advertisement timestamps

### Usage in UI Code

```dart
final vm = BleScanViewModel();
await vm.init(context);                    // Start scanning
await vm.startScan(context: context, clearDevices: true);
vm.stopScan();

final devices = vm.filteredDevices;        // Sorted by RSSI
await vm.applyFilter(context: context, keyword: 'LW004', rssiDbm: -80);
```

### Scan Result Model

```dart
for (final device in vm.filteredDevices) {
  print(device.name);
  print(device.macAddress);       // From manufacturer data (6 bytes)
  print('${device.rssi}dBm');
  print('${device.batteryPercent}%');
  print(device.scanIntervalLabel);  // "<->N/A" or "<->1234ms"
  print(device.passwordEnabled);    // Whether a password is required
}
```

---

## 2. Connecting to a Device

Scanning stops before connecting. A GATT connection is established and the password is verified when required. Returns a `Lw004PbDeviceSession`.

```dart
import 'package:lw004pb_flutter/ble/lw004pb.dart';

// Pick a device from the scan list
final device = vm.filteredDevices.first;

// If device.passwordEnabled == true, prompt the user for a password first
final session = await vm.connectDevice(
  context: context,
  device: device,
  password: device.passwordEnabled ? '123456' : null,
);

// Or use the lower-level API directly
final session = await Lw004PbDeviceSession.connect(
  deviceInfo: device,
  password: '123456',
);
```

After a successful connection:

- `session.protocol` — parameter read/write API
- `session.deviceInfoApi` — standard Device Information characteristics (model, SN, firmware version, etc.)
- `session.client.disconnectEvents` — device-initiated disconnect notifications
- `session.client.logNotifyEvents` — debug log stream (AA02 notify)

Connection details (`Lw004PbBleClient.connectWithRetry`):

- Up to 5 retries, 50s total timeout
- Android requests MTU 247; iOS negotiates MTU automatically
- Waits 500ms after connect before sending protocol frames

---

## 3. Reading and Writing Protocol Parameters

Frame format: `ED [flag] [key] [len] [data...]`

- `flag=0x00` read, `flag=0x01` write, `flag=0x02` notify
- Responses arrive asynchronously via Notify characteristics
- Multi-packet read/write uses head `0xEE` and is reassembled automatically (e.g. Filter Name Rules)

Parameter keys follow native `ParamsKeyEnum` in `LW004-PB_V3_Android` (`lib/ble/lw004pb_param_key.dart`).

### 3.1 Named API (Recommended)

`Lw004PbProtocolNamedReadApi` / `Lw004PbProtocolNamedWriteApi` provide semantic methods for each parameter:

```dart
final api = session.protocol;

// Read LoRa mode (ABP=1, OTAA=2)
final mode = await api.readLoraMode();
print(Lw004PbParamHelpers.uint8(mode.data));   // Payload bytes
print(mode.raw);                             // Full response frame

// Read LoRa region
final region = await api.readLoraRegion();

// Read advertisement name
final advName = await api.readAdvName();
print(Lw004PbParamHelpers.bytesToString(advName.data));

// Write time zone (picker index → device byte)
final ok = await api.writeTimeZone([32]);
if (ok) print('write success');

// Write LoRa OTAA mode
await api.writeLoraMode([2]);

// Sync UTC time (called automatically when entering the detail page)
await api.syncTime();

// Trigger reboot (Connection Settings save requires reboot to take effect)
await api.writeRebootEmpty();
```

Integer payloads use **big-endian** byte order (`Lw004PbParamHelpers.int32Bytes`, `uint16Bytes`, `bytesToInt`), matching native `MokoUtils.toInt` / `toByteArray`.

### 3.2 Generic API

Read and write any parameter via `Lw004PbParamKey`:

```dart
// Read
final result = await api.readParam(Lw004PbParamKey.advTxPower);
final txPower = Lw004PbParamHelpers.uint8(result.data);

// Write heartbeat interval (4 bytes)
await api.writeParam(
  Lw004PbParamKey.heartbeatInterval,
  Lw004PbParamHelpers.int32Bytes(300),
);

// Packet write (Filter Name Rules and other large payloads)
await api.writePacketParam(Lw004PbParamKey.filterNameRules, data);
```

### 3.3 GATT Device Information

```dart
final info = session.deviceInfoApi;
final model = await info.readModelNumber();
final firmware = await info.readFirmwareRevision();
final serial = await info.readSerialNumber();
```

### 3.4 Return Values

| Type | Field | Description |
|------|-------|-------------|
| `Lw004PbParamResult` | `data` | Parsed payload bytes |
| | `raw` | Full frame returned by the device |
| | `key` | Parameter command byte |
| `writeParam` | returns `bool` | `true` when write ACK byte is `0x01` |

Common parsing helpers are in `Lw004PbParamHelpers`: `uint8`, `uint16`, `int32`, `bytesToInt`, `bytesToString`, `hexToBytes`, `formatMac`, etc.

---

## 4. Receiving Data (Notify)

Device responses and push data are delivered via BLE Notify. `Lw004PbBleClient` matches incoming frames to pending requests and completes the corresponding `Future`.

### 4.1 Protocol Responses (AA04 params)

Each `readParam` / `writeParam` call:

1. Writes a request frame to the params characteristic (TX)
2. Waits for a Notify response with the same `key` (RX)
3. Reassembles multi-packet responses when `head=0xEE`

You do not need to subscribe to the params characteristic manually — use the API directly.

### 4.2 Disconnect Notifications (AA01)

The device sends a disconnect notify frame before the BLE link drops. The client stores the type and emits a single event when the physical connection closes (aligned with native `DeviceInfoActivity`):

```dart
session.client.disconnectEvents.listen((event) {
  print('type=${event.type}');
  print(event.message);
  // type: 1=disconnected 2=3-min idle 3=password changed 4=reboot 5=factory reset
});
```

Example raw Notify frame:

```
ED 02 01 01 04   → type=4, device rebooted
```

The detail page handles this globally: on any sub-page, a dialog is shown and the user is returned to the scan page after confirming OK.

### 4.3 Debugger Mode (AA02 log notify)

Log notify text is exposed on `session.client.logNotifyEvents`:

```dart
await session.client.enableLogNotify();
session.client.logNotifyEvents.listen((chunk) {
  buffer.write(chunk);
});
await session.client.disableLogNotify();
```

UI flow (Device tab → System Information → **Debugger Mode**, aligned with native `LogDataActivity`):

1. **Sync** — enable log notify and append incoming text to a buffer; button becomes **Stop**
2. **Stop** — disable log notify and save buffer to `{appDocuments}/LW004PB/logs/{mac}/{timestamp}.txt`
3. **Export** — share selected log files via the system share sheet

Hidden entry: double-tap the blank area at the bottom of System Information within 500ms to open **Selftest Interface** (reads Selftest Status and PCBA Status).

---

## 5. Disconnecting

### Manual Disconnect

```dart
await session.disconnect();
// or
await vm.disconnectDevice();
await vm.onReturnedFromDetail(context);  // Disconnect + clear list and rescan
```

### Unexpected Disconnect

When the device sends a disconnect Notify or the BLE link drops, `disconnectEvents` emits an event. The detail page flow:

1. Pop any sub-pages (e.g. Connection Settings)
2. Show a dialog (OK only) with the disconnect reason
3. Call `session.disconnect()`
4. `popUntil` back to the scan page
5. Scan page restarts scanning

Disconnect events are ignored during DFU to avoid false dialogs.

---

## 6. DFU Firmware Update

UI entry: **Device tab → System Information → DFU**

Flow (`Lw004PbDfuService` + local `packages/nordic_dfu`):

1. User selects a `.zip` firmware package
2. MAC address is saved; current GATT connection is closed
3. DFU progress dialog is shown
4. Nordic DFU starts (Android uses chip MAC; iOS uses CoreBluetooth peripheral UUID)
5. Success: shows *Update firmware successfully! Please reconnect the device.* and returns to the scan page
6. Failure: error shown via SnackBar

### Code Example

```dart
import 'package:lw004pb_flutter/dfu/lw004pb_dfu_coordinator.dart';
import 'package:lw004pb_flutter/dfu/lw004pb_dfu_service.dart';
import 'package:lw004pb_flutter/dfu/lw004pb_dfu_utils.dart';

final address = lw004pbDfuDeviceAddress(
  deviceInfo: device,
  chipMac: macFromProtocol,
);

Lw004PbDfuCoordinator.begin(mac: address);
await session.disconnect();

await Lw004PbDfuService.start(
  address: address,
  filePath: '/path/to/firmware.zip',
  onStatus: (status) => print(status),    // Connecting..., Progress:45%
  onProgress: (percent) => print('$percent%'),
);

Lw004PbDfuCoordinator.end();
// Rescan and reconnect after the update completes
```

Notes:

- Firmware package must be a **ZIP** file
- Do not rely on the original GATT session during DFU; the device reboots when done
- Android DFU sets `disableMtuRequest: true` (via local `nordic_dfu` fork) to match native `SystemInfoActivity`
- On iOS, disable Swift Package Manager in `pubspec.yaml` to use the CocoaPods NordicDFU build

---

## 7. Debug Protocol Logging

In debug builds, the console prints all TX/RX frames for protocol inspection:

```
[LW004PB TX] params | READ loraRegion (0x80) | frame=ED 00 80 00
[LW004PB RX] params | loraRegion (0x80) | frame=ED 00 80 01 05 | data=05
```

Disable logging:

```dart
Lw004PbProtocolLogger.enabled = false;
```

---

## 8. Permissions

| Platform | Permissions |
|----------|-------------|
| Android | `BLUETOOTH_SCAN`, `BLUETOOTH_CONNECT`, location (required for scanning) |
| iOS | `NSBluetoothAlwaysUsageDescription` (configured in Info.plist) |

---

## 9. Typical Flow

```
Scan page
  └─ startScan → device list (Service Data AA07, MAC from manufacturer data)
  └─ connectDevice → Lw004PbDeviceSession
       └─ Detail page (LoRa / Position / General / Device tabs)
            ├─ protocol.readXxx / writeXxx
            ├─ logNotifyEvents → Debugger Mode log files
            ├─ disconnectEvents → dialog → back to scan page
            └─ DFU → pick zip → upgrade → back to scan page and reconnect
```

---

## Repository

- GitHub: [MKLoRa/MKLoRa-LW004-PB-Flutter](https://github.com/MKLoRa/MKLoRa-LW004-PB-Flutter)
