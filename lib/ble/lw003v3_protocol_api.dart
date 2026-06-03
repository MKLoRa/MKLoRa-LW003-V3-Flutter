import 'lw003v3_ble_client.dart';
import 'lw003v3_param_key.dart';

class Lw003V3ProtocolApi {
  Lw003V3ProtocolApi(this._client);

  final Lw003V3BleClient _client;

  Lw003V3BleClient get client => _client;

  Future<bool> verifyPassword(String password) {
    return _client.verifyPassword(password);
  }

  Future<Lw003V3ParamResult> readParam(
    Lw003V3ParamKey key, {
    Lw003V3ParamChannel channel = Lw003V3ParamChannel.runtime,
    bool packet = false,
  }) {
    if (!key.canRead) {
      throw Lw003V3ProtocolException('Parameter ${key.name} is write-only');
    }
    return _client.readParam(
      key: key.key,
      channel: channel,
      packet: packet,
    );
  }

  Future<bool> writeParam(
    Lw003V3ParamKey key,
    List<int> data, {
    Lw003V3ParamChannel channel = Lw003V3ParamChannel.runtime,
    bool packet = false,
    int packetCount = 1,
    int packetIndex = 0,
  }) {
    if (!key.canWrite) {
      throw Lw003V3ProtocolException('Parameter ${key.name} is read-only');
    }
    return _client.writeParam(
      key: key.key,
      data: data,
      channel: channel,
      packet: packet,
      packetCount: packetCount,
      packetIndex: packetIndex,
    );
  }

  Future<bool> writePacketParam(
    Lw003V3ParamKey key,
    List<int> data, {
    Lw003V3ParamChannel channel = Lw003V3ParamChannel.runtime,
  }) {
    if (!key.canWrite) {
      throw Lw003V3ProtocolException('Parameter ${key.name} is read-only');
    }
    return _client.writePacketParam(
      key: key.key,
      data: data,
      channel: channel,
    );
  }
}

class Lw003V3DeviceInfoApi {
  Lw003V3DeviceInfoApi(this._client);

  final Lw003V3BleClient _client;

  Future<String> readModelNumber() => _client.readModelNumber();
  Future<String> readSerialNumber() => _client.readSerialNumber();
  Future<String> readFirmwareRevision() => _client.readFirmwareRevision();
  Future<String> readHardwareRevision() => _client.readHardwareRevision();
  Future<String> readSoftwareRevision() => _client.readSoftwareRevision();
  Future<String> readManufacturerName() => _client.readManufacturerName();
}
