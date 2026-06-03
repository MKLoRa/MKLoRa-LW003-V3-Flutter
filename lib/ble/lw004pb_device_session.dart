import 'package:flutter_blue_plus/flutter_blue_plus.dart';

import '../models/ble_device_info.dart';
import 'lw004pb_ble_client.dart';
import 'lw004pb_protocol_api.dart';

class Lw004PbDeviceSession {
  Lw004PbDeviceSession._({
    required this.deviceInfo,
    required this.client,
    required this.protocol,
    required this.deviceInfoApi,
  });

  final BleDeviceInfo deviceInfo;
  final Lw004PbBleClient client;
  final Lw004PbProtocolApi protocol;
  final Lw004PbDeviceInfoApi deviceInfoApi;

  static Lw004PbDeviceSession? _active;

  static Lw004PbDeviceSession? get active => _active;

  static Future<Lw004PbDeviceSession> connect({
    required BleDeviceInfo deviceInfo,
    String? password,
  }) async {
    final bluetoothDevice = BluetoothDevice.fromId(deviceInfo.id.str);
    final client = Lw004PbBleClient();

    await client.connectWithRetry(bluetoothDevice);

    if (password != null && password.isNotEmpty) {
      final verified = await client.verifyPassword(password);
      if (!verified) {
        await client.disconnect();
        throw Lw004PbProtocolException('Password verification failed');
      }
    }

    final session = Lw004PbDeviceSession._(
      deviceInfo: deviceInfo,
      client: client,
      protocol: Lw004PbProtocolApi(client),
      deviceInfoApi: Lw004PbDeviceInfoApi(client),
    );
    _active = session;
    return session;
  }

  Future<void> disconnect() async {
    await client.disconnect();
    clearActiveIfMatches(this);
  }

  static void clearActiveIfMatches(Lw004PbDeviceSession session) {
    if (_active == session) {
      _active = null;
    }
  }
}
