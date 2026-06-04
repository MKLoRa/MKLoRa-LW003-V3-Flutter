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
  final int batteryPercent;
  final int batteryVoltageMv;
  final bool passwordEnabled;
  final String temperature;
  final String humidity;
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
    required this.batteryPercent,
    required this.batteryVoltageMv,
    required this.passwordEnabled,
    required this.temperature,
    required this.humidity,
    required this.rawManufacturerData,
    this.lastScanMs = 0,
    this.scanIntervalMs = 0,
  });

  /// MAC from scan-response manufacturer data (6 bytes at offset 9), not [id].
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
    int? batteryPercent,
    int? batteryVoltageMv,
    bool? passwordEnabled,
    String? temperature,
    String? humidity,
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
      batteryPercent: batteryPercent ?? this.batteryPercent,
      batteryVoltageMv: batteryVoltageMv ?? this.batteryVoltageMv,
      passwordEnabled: passwordEnabled ?? this.passwordEnabled,
      temperature: temperature ?? this.temperature,
      humidity: humidity ?? this.humidity,
      rawManufacturerData: rawManufacturerData ?? this.rawManufacturerData,
      lastScanMs: lastScanMs ?? this.lastScanMs,
      scanIntervalMs: scanIntervalMs ?? this.scanIntervalMs,
    );
  }

  static bool _isLw003AdvUuid(Guid uuid) {
    return uuid.toString().toLowerCase().contains('aa0a');
  }

  static int? _deviceTypeFromServiceData(AdvertisementData adv) {
    for (final entry in adv.serviceData.entries) {
      if (_isLw003AdvUuid(entry.key) && entry.value.isNotEmpty) {
        return entry.value[0] & 0xFF;
      }
    }
    return null;
  }

  static List<int>? _manufacturerPayload(AdvertisementData adv) {
    if (adv.manufacturerData.isEmpty) {
      return null;
    }
    for (final data in adv.manufacturerData.values) {
      if (data.length >= 15) {
        return data.length == 15 ? data : data.sublist(0, 15);
      }
    }
    return null;
  }

  /// True when the packet carries LW003 service data (0xAA0A), even if scan response is absent.
  static bool isLw003Advertisement(ScanResult result) {
    return _deviceTypeFromServiceData(result.advertisementData) != null;
  }

  /// 15-byte manufacturer data (company ID excluded), MAC at bytes 9..14.
  static String macFromManufacturerData(List<int> data) {
    if (data.length < 15) {
      return '';
    }
    return data
        .sublist(9, 15)
        .map((b) => (b & 0xFF).toRadixString(16).padLeft(2, '0').toUpperCase())
        .join(':');
  }

  static int _int16(List<int> bytes) {
    if (bytes.length < 2) return 0;
    return ((bytes[0] & 0xFF) << 8) | (bytes[1] & 0xFF);
  }

  static int _int16Signed(List<int> bytes) {
    final value = _int16(bytes);
    if (value >= 0x8000) {
      return value - 0x10000;
    }
    return value;
  }

  static String _formatSensorValue(List<int> bytes, {required bool signed}) {
    if (bytes.length < 2) {
      return '';
    }
    final raw = signed ? _int16Signed(bytes) : _int16(bytes);
    if (raw == 0xFFFF) {
      return '';
    }
    return (raw * 0.01).toStringAsFixed(2);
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

    final txPower = mfg[0];
    final batteryPercent = mfg[1] & 0xFF;
    final batteryVoltageMv = _int16(mfg.sublist(2, 4));
    final passwordEnabled = mfg.length > 4 ? mfg[4] == 1 : false;
    final temp = _formatSensorValue(mfg.sublist(5, 7), signed: true);
    final humidity = _formatSensorValue(mfg.sublist(7, 9), signed: false);

    return BleDeviceInfo(
      id: result.device.remoteId,
      name: adv.advName.isNotEmpty ? adv.advName : result.device.advName,
      macAddress: macFromManufacturerData(mfg),
      rssi: result.rssi,
      txPowerLevel: txPower,
      deviceType: deviceType,
      batteryPercent: batteryPercent,
      batteryVoltageMv: batteryVoltageMv,
      passwordEnabled: passwordEnabled,
      temperature: temp,
      humidity: humidity,
      rawManufacturerData: mfg,
    );
  }
}
