# MKLoRa LW003-B V3 Flutter

Flutter client for **LW003-B V3** Bluetooth-to-LoRaWAN gateway devices. Supports BLE scanning, connection, parameter read/write, disconnect notifications, LoRa configuration, scanner settings (timing / event / hybrid strategies, payload types, filter rules), general settings (BLE, T&H sampling, continuity transfer), device settings (local data sync, indicator, time zone, low power, ON/OFF, factory reset, power off), debug log export, decoder HTML export, and Nordic DFU firmware updates on Android and iOS physical devices.

Native Android reference project: `LW003-B_V3_Android`.  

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
├── ble/                    # BLE connection and LW003-B V3 protocol layer
│   ├── lw003v3_ble_client.dart       # Connect, read/write frames, Notify handling
│   ├── lw003v3_protocol_api.dart     # Generic readParam / writeParam / writePacketParam
│   ├── lw003v3_protocol_named_api.dart  # Named helpers (readLoraMode, etc.)
│   ├── lw003v3_device_session.dart   # Session wrapper (connection + API entry)
│   ├── lw003v3_protocol_logger.dart  # Debug protocol logging
│   ├── lw003v3_data_codec.dart       # Payload encode/decode (filters, LoRa, storage notify, etc.)
│   ├── lw003v3_param_key.dart        # Parameter keys (ParamsKeyEnum)
│   ├── lw003v3_export_data_store.dart # Local Data Sync in-memory cache
│   ├── lw003v3_tracked_file.dart     # tracked.txt for export / email share
│   ├── lw003v3_debug_log_file.dart   # Debugger Mode log file persistence
│   ├── lw003v3_disconnect_event.dart # Disconnect notify types and messages
│   └── lw003v3_share_guard.dart      # Suppress disconnect navigation during share
├── dfu/                    # Nordic DFU upgrade
├── models/                 # Scan result models
├── viewmodels/             # Scan page ViewModel
└── ui/                     # Pages and widgets
packages/
└── nordic_dfu/             # Local fork with disableMtuRequest support
```

---

## 1. Scanning for Devices

Scanning is handled by `BleScanViewModel` via `flutter_blue_plus`, filtering LW003-B V3 advertisements by:

- Service Data UUID: `0000aa0a-0000-1000-8000-00805f9b34fb`
- Parsed fields (aligned with native `BleDeviceInfo` / `AdvInfoAnalysisImpl`):
  - `deviceType` at byte 0 of Service Data
  - `passwordEnabled` at manufacturer data byte 4
  - `batteryPercent` at manufacturer data byte 1
  - `batteryVoltageMv` at manufacturer data bytes 2–3
  - `temperature` / `humidity` at manufacturer data bytes 5–8 (0.01 units)
  - MAC address from manufacturer data bytes 9–14 (scan response), not the BLE peripheral UUID
  - Scan interval derived from successive advertisement timestamps

### Usage in UI Code

```dart
final vm = BleScanViewModel();
await vm.init(context);                    // Start scanning
await vm.startScan(context: context, clearDevices: true);
vm.stopScan();

final devices = vm.filteredDevices;        // Sorted by RSSI
await vm.applyFilter(context: context, keyword: 'LW003', rssiDbm: -80);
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

Scanning stops before connecting. A GATT connection is established and the password is verified when required. Returns a `Lw003V3DeviceSession`.

```dart
import 'package:lw003v3_flutter/ble/lw003v3.dart';

// Pick a device from the scan list
final device = vm.filteredDevices.first;

// If device.passwordEnabled == true, prompt the user for a password first
final session = await vm.connectDevice(
  context: context,
  device: device,
  password: device.passwordEnabled ? '123456' : null,
);

// Or use the lower-level API directly
final session = await Lw003V3DeviceSession.connect(
  deviceInfo: device,
  password: '123456',
);
```

After a successful connection:

- `session.protocol` — parameter read/write API
- `session.deviceInfoApi` — standard Device Information characteristics (model, firmware version, etc.)
- `session.exportData` — in-memory cache for **Local Data Sync**
- `session.client.disconnectEvents` — device-initiated disconnect notifications
- `session.client.storageNotifyEvents` — tracked data stream (AA04 notify)
- `session.client.logNotifyEvents` — debug log stream (AA05 notify)

Connection details (`Lw003V3BleClient.connectWithRetry`):

- Up to 5 retries, 50s total timeout
- Android requests MTU 247; iOS negotiates MTU automatically
- Waits 500ms after connect before sending protocol frames

---

## 3. Reading and Writing Protocol Parameters

Frame format: `ED [flag] [key] [len] [data...]`

- `flag=0x00` read, `flag=0x01` write, `flag=0x02` notify
- Responses arrive asynchronously via Notify characteristics
- Multi-packet read/write uses head `0xEE` and is reassembled automatically (e.g. Filter Name Rules, Raw Data filter blocks)

Parameter keys follow native `ParamsKeyEnum` in `LW003-B_V3_Android` (`lib/ble/lw003v3_param_key.dart`).

### 3.1 Named API (Recommended)

`Lw003V3ProtocolNamedReadApi` / `Lw003V3ProtocolNamedWriteApi` provide semantic methods for each parameter:

```dart
final api = session.protocol;

// Read LoRa mode (ABP=1, OTAA=2)
final mode = await api.readLoraMode();
print(Lw003V3ParamHelpers.uint8(mode.data));

// Read LoRa region
final region = await api.readLoraRegion();

// Read advertisement name
final advName = await api.readAdvName();
print(Lw003V3ParamHelpers.bytesToString(advName.data));

// Write time zone (picker index → device bytes)
final ok = await api.writeTimeZone(Lw003V3ParamHelpers.timeZoneBytesFromIndex(24));
if (ok) print('write success');

// Write LoRa OTAA mode
await api.writeLoraMode([2]);

// Sync UTC time (called automatically when entering the detail page)
await api.syncTime();

// Local Data Sync: start read + enable sync
await api.startStorageDataRead(7);
await api.setStorageSyncEnabled(true);
```

Integer payloads use **big-endian** byte order (`Lw003V3ParamHelpers.int32Bytes`, `uint16Bytes`, `bytesToInt`), matching native `MokoUtils.toInt` / `toByteArray`.

### 3.2 Generic API

Read and write any parameter via `Lw003V3ParamKey`:

```dart
// Read
final result = await api.readParam(Lw003V3ParamKey.advTxPower);
final txPower = Lw003V3ParamHelpers.uint8(result.data);

// Write heartbeat interval (4 bytes)
await api.writeParam(
  Lw003V3ParamKey.heartbeatInterval,
  Lw003V3ParamHelpers.int32Bytes(300),
);

// Packet write (Filter Name Rules and other large payloads)
await api.writePacketParam(Lw003V3ParamKey.filterNameRules, data);
```

### 3.3 GATT Device Information

```dart
final info = session.deviceInfoApi;
final model = await info.readModelNumber();
final firmware = await info.readFirmwareRevision();
final software = await info.readSoftwareRevision();
```

### 3.4 Return Values

| Type | Field | Description |
|------|-------|-------------|
| `Lw003V3ParamResult` | `data` | Parsed payload bytes |
| | `raw` | Full frame returned by the device |
| | `key` | Parameter command byte |
| `writeParam` | returns `bool` | `true` when write ACK byte is `0x01` |

Common parsing helpers are in `Lw003V3ParamHelpers`: `uint8`, `uint16`, `int32`, `bytesToInt`, `bytesToString`, `hexToBytes`, `formatMac`, `timeZoneIndexFromBytes`, etc.

---

## 4. Receiving Data (Notify)

Device responses and push data are delivered via BLE Notify. `Lw003V3BleClient` matches incoming frames to pending requests and completes the corresponding `Future`.

### 4.1 Protocol Responses (AA02 params)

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

The detail page handles this globally: on the root detail page, a dialog is shown and the user is returned to the scan page after confirming OK. On sub-pages (e.g. Local Data Sync, Debugger Mode), navigation stays on the current page; disconnect during email share is deferred via `Lw003V3ShareGuard`.

### 4.3 Local Data Sync (AA04 storage notify)

Storage notify records are parsed in `Lw003V3DataCodec` and exposed on `session.client.storageNotifyEvents`:

```dart
session.client.storageNotifyEvents.listen((event) {
  if (event.records != null) {
    store.appendRecords(event.records!, insertAtHead: store.startTimeDays == 65535);
  }
  if (event.totalSum != null) {
    store.totalSum = event.totalSum;
  }
});
```

UI flow (**Device tab → Local Data Sync**, aligned with native `ExportDataActivity`):

1. Enter days (1~65535) and tap **Start** — clears cache, writes `tracked.txt`, calls `startStorageDataRead`
2. **Sync** / **Stop** — `setStorageSyncEnabled(true/false)`; sync icon rotates while active
3. List shows **Time** and **Raw Data** per record
4. **Empty** / **Export** — clear device storage or share `tracked.txt` via the system share sheet
5. Back while syncing stops sync first, then pops the page

### 4.4 Debugger Mode (AA05 log notify)

Log notify text is exposed on `session.client.logNotifyEvents`:

```dart
await session.client.enableLogNotify();
session.client.logNotifyEvents.listen((chunk) {
  buffer.write(chunk);
});
await session.client.disableLogNotify();
```

UI flow (**Device tab → Device Information → Debugger Mode**, aligned with native `LogDataActivity`):

1. **Start** — enable log notify and append incoming text to a buffer; button becomes **Stop**
2. **Stop** — disable log notify and save buffer to `{appDocuments}/LW003V3/logs/{mac}/{timestamp}.txt`
3. **Export** — merge selected logs into `tracked.txt` and share via the system share sheet

Hidden entry: double-tap the blank area at the bottom of **Device Information** within 500ms to open **Self Test** (reads Selftest Status and PCBA Status).

**Decoder Export** (Device Information): builds `assets/decoder/decoder.html` with live filter flags from the device, then shares the HTML file.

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

1. Show a dialog (OK only) with the disconnect reason (`useRootNavigator: true` on root detail)
2. Call `session.disconnect()`
3. If the detail page is the current route, `popUntil` back to the scan page
4. Scan page restarts scanning

Disconnect events are ignored during DFU and while `Lw003V3ShareGuard` is active (e.g. user is in the mail app after export).

---

## 6. DFU Firmware Update

UI entry: **Device tab → Device Information → DFU**

Flow (`Lw003V3DfuService` + local `packages/nordic_dfu`):

1. User selects a `.zip` firmware package
2. MAC address is saved; current GATT connection is closed
3. DFU progress dialog is shown
4. Nordic DFU starts (Android uses chip MAC; iOS uses CoreBluetooth peripheral UUID)
5. Success: shows *Update Firmware* and returns to the scan page
6. Failure: error shown via SnackBar

### Code Example

```dart
import 'package:lw003v3_flutter/dfu/lw003v3_dfu_coordinator.dart';
import 'package:lw003v3_flutter/dfu/lw003v3_dfu_service.dart';
import 'package:lw003v3_flutter/dfu/lw003v3_dfu_utils.dart';

final address = lw003v3DfuDeviceAddress(
  deviceInfo: device,
  chipMac: macFromProtocol,
);

Lw003V3DfuCoordinator.begin(mac: address);
await session.disconnect();

await Lw003V3DfuService.start(
  address: address,
  filePath: '/path/to/firmware.zip',
  onStatus: (status) => print(status),    // Connecting..., Progress:45%
  onProgress: (percent) => print('$percent%'),
);

Lw003V3DfuCoordinator.end();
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
[LW003V3 TX] params | READ loraRegion (0x80) | frame=ED 00 80 00
[LW003V3 RX] params | loraRegion (0x80) | frame=ED 00 80 01 05 | data=05
```

Disable logging:

```dart
Lw003V3ProtocolLogger.enabled = false;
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
  └─ startScan → device list (Service Data AA0A, MAC from manufacturer data)
  └─ connectDevice → Lw003V3DeviceSession
       └─ Detail page (LoRa / Scanner / General / Device tabs)
            ├─ protocol.readXxx / writeXxx
            ├─ storageNotifyEvents → Local Data Sync
            ├─ logNotifyEvents → Debugger Mode log files
            ├─ disconnectEvents → dialog → back to scan page (when on root detail)
            ├─ ShareGuard → keep sub-page during email export return
            └─ DFU → pick zip → upgrade → back to scan page and reconnect
```

---

## Repository

- GitHub: [MKLoRa/MKLoRa-LW003-V3-Flutter](https://github.com/MKLoRa/MKLoRa-LW003-V3-Flutter)
