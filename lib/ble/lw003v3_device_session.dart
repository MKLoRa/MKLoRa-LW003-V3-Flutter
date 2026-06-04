import 'package:flutter_blue_plus/flutter_blue_plus.dart';

import '../models/ble_device_info.dart';
import 'lw003v3_ble_client.dart';
import 'lw003v3_export_data_store.dart';
import 'lw003v3_protocol_api.dart';

class Lw003V3DeviceSession {
  Lw003V3DeviceSession._({
    required this.deviceInfo,
    required this.client,
    required this.protocol,
    required this.deviceInfoApi,
  });

  final BleDeviceInfo deviceInfo;
  final Lw003V3BleClient client;
  final Lw003V3ProtocolApi protocol;
  final Lw003V3DeviceInfoApi deviceInfoApi;
  final Lw003V3ExportDataStore exportData = Lw003V3ExportDataStore();

  static Lw003V3DeviceSession? _active;

  static Lw003V3DeviceSession? get active => _active;

  static Future<Lw003V3DeviceSession> connect({
    required BleDeviceInfo deviceInfo,
    String? password,
  }) async {
    final bluetoothDevice = BluetoothDevice.fromId(deviceInfo.id.str);
    final client = Lw003V3BleClient();

    await client.connectWithRetry(bluetoothDevice);

    if (password != null && password.isNotEmpty) {
      final verified = await client.verifyPassword(password);
      if (!verified) {
        await client.disconnect();
        throw Lw003V3ProtocolException('Password verification failed');
      }
    }

    final session = Lw003V3DeviceSession._(
      deviceInfo: deviceInfo,
      client: client,
      protocol: Lw003V3ProtocolApi(client),
      deviceInfoApi: Lw003V3DeviceInfoApi(client),
    );
    _active = session;
    return session;
  }

  Future<void> disconnect() async {
    await client.disconnect();
    clearActiveIfMatches(this);
  }

  static void clearActiveIfMatches(Lw003V3DeviceSession session) {
    if (_active == session) {
      _active = null;
    }
  }
}
