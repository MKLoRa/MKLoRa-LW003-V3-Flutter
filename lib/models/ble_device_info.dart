import 'package:flutter_blue_plus/flutter_blue_plus.dart';

String hexString(List<int> data) {
  return data
      .map((b) => b.toRadixString(16).padLeft(2, '0').toUpperCase())
      .join(' ');
}

class BleDeviceInfo {
  final DeviceIdentifier id;
  final String name;
  final String macAddress;
  final int rssi;
  final int? txPowerLevel;
  final int deviceType;
  final int workMode;
  final int batteryPercent;
  final int batteryVoltageMv;
  final bool passwordEnabled;
  final List<int> rawManufacturerData;
  final int lastScanMs;
  final int scanIntervalMs;

  BleDeviceInfo({
    required this.id,
    required this.name,
    required this.macAddress,
    required this.rssi,
    required this.txPowerLevel,
    required this.deviceType,
    required this.workMode,
    required this.batteryPercent,
    required this.batteryVoltageMv,
    required this.passwordEnabled,
    required this.rawManufacturerData,
    this.lastScanMs = 0,
    this.scanIntervalMs = 0,
  });

  /// MAC from scan-response manufacturer data (6 bytes), not [id] / CoreBluetooth UUID.
  String get advMacAddress =>
      macAddress.isNotEmpty ? macAddress : macFromManufacturerData(rawManufacturerData);

  String get scanIntervalLabel =>
      scanIntervalMs == 0 ? '<->N/A' : '<->${scanIntervalMs}ms';

  BleDeviceInfo copyWith({
    DeviceIdentifier? id,
    String? name,
    String? macAddress,
    int? rssi,
    int? txPowerLevel,
    int? deviceType,
    int? workMode,
    int? batteryPercent,
    int? batteryVoltageMv,
    bool? passwordEnabled,
    List<int>? rawManufacturerData,
    int? lastScanMs,
    int? scanIntervalMs,
  }) {
    return BleDeviceInfo(
      id: id ?? this.id,
      name: name ?? this.name,
      macAddress: macAddress ?? this.macAddress,
      rssi: rssi ?? this.rssi,
      txPowerLevel: txPowerLevel ?? this.txPowerLevel,
      deviceType: deviceType ?? this.deviceType,
      workMode: workMode ?? this.workMode,
      batteryPercent: batteryPercent ?? this.batteryPercent,
      batteryVoltageMv: batteryVoltageMv ?? this.batteryVoltageMv,
      passwordEnabled: passwordEnabled ?? this.passwordEnabled,
      rawManufacturerData: rawManufacturerData ?? this.rawManufacturerData,
      lastScanMs: lastScanMs ?? this.lastScanMs,
      scanIntervalMs: scanIntervalMs ?? this.scanIntervalMs,
    );
  }

  static bool _isLw004AdvUuid(Guid uuid) {
    return uuid.toString().toLowerCase().contains('aa07');
  }

  static int? _deviceTypeFromServiceData(AdvertisementData adv) {
    for (final entry in adv.serviceData.entries) {
      if (_isLw004AdvUuid(entry.key) && entry.value.isNotEmpty) {
        return entry.value[0] & 0xFF;
      }
    }
    return null;
  }

  static List<int>? _manufacturerPayload(AdvertisementData adv) {
    if (adv.manufacturerData.isEmpty) {
      return null;
    }
    final data = adv.manufacturerData.values.first;
    if (data.length < 11) {
      return null;
    }
    return data;
  }

  /// Parses the 6-byte MAC from manufacturer specific data (scan response).
  /// Layout (13 bytes, company ID excluded): MAC[0..5], TxPower[6], Battery[7], Voltage[8..9], Verify[10], ...
  static String macFromManufacturerData(List<int> data) {
    if (data.length < 6) {
      return '';
    }
    return data
        .sublist(0, 6)
        .map((b) => (b & 0xFF).toRadixString(16).padLeft(2, '0').toUpperCase())
        .join(':');
  }

  static BleDeviceInfo? fromScanResult(ScanResult result) {
    final adv = result.advertisementData;
    final deviceType = _deviceTypeFromServiceData(adv);
    if (deviceType == null) {
      return null;
    }

    final mfg = _manufacturerPayload(adv);
    if (mfg == null) {
      return null;
    }

    final txPower = mfg.length > 6 ? mfg[6] : adv.txPowerLevel;
    final batteryPercent = mfg.length > 7 ? mfg[7] & 0xFF : 0;
    final batteryVoltageMv = mfg.length > 9
        ? ((mfg[8] & 0xFF) << 8) | (mfg[9] & 0xFF)
        : 0;
    final passwordEnabled = mfg.length > 10 ? mfg[10] == 1 : false;
    final workMode = mfg.length > 11 ? mfg[11] & 0xFF : 0;

    return BleDeviceInfo(
      id: result.device.remoteId,
      name: adv.advName.isNotEmpty ? adv.advName : result.device.advName,
      macAddress: macFromManufacturerData(mfg),
      rssi: result.rssi,
      txPowerLevel: txPower,
      deviceType: deviceType,
      workMode: workMode,
      batteryPercent: batteryPercent,
      batteryVoltageMv: batteryVoltageMv,
      passwordEnabled: passwordEnabled,
      rawManufacturerData: mfg,
    );
  }
}
