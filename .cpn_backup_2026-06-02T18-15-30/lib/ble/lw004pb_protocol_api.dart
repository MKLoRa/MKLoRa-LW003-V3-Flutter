import 'lw004pb_ble_client.dart';
import 'lw004pb_param_key.dart';

class Lw004PbProtocolApi {
  Lw004PbProtocolApi(this._client);

  final Lw004PbBleClient _client;

  Lw004PbBleClient get client => _client;

  Future<bool> verifyPassword(String password) {
    return _client.verifyPassword(password);
  }

  Future<Lw004PbParamResult> readParam(
    Lw004PbParamKey key, {
    Lw004PbParamChannel channel = Lw004PbParamChannel.runtime,
    bool packet = false,
  }) {
    if (!key.canRead) {
      throw Lw004PbProtocolException('Parameter ${key.name} is write-only');
    }
    return _client.readParam(
      key: key.key,
      channel: channel,
      packet: packet,
    );
  }

  Future<bool> writeParam(
    Lw004PbParamKey key,
    List<int> data, {
    Lw004PbParamChannel channel = Lw004PbParamChannel.runtime,
    bool packet = false,
    int packetCount = 1,
    int packetIndex = 0,
  }) {
    if (!key.canWrite) {
      throw Lw004PbProtocolException('Parameter ${key.name} is read-only');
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
    Lw004PbParamKey key,
    List<int> data, {
    Lw004PbParamChannel channel = Lw004PbParamChannel.runtime,
  }) {
    if (!key.canWrite) {
      throw Lw004PbProtocolException('Parameter ${key.name} is read-only');
    }
    return _client.writePacketParam(
      key: key.key,
      data: data,
      channel: channel,
    );
  }
}

class Lw004PbDeviceInfoApi {
  Lw004PbDeviceInfoApi(this._client);

  final Lw004PbBleClient _client;

  Future<String> readModelNumber() => _client.readModelNumber();
  Future<String> readSerialNumber() => _client.readSerialNumber();
  Future<String> readFirmwareRevision() => _client.readFirmwareRevision();
  Future<String> readHardwareRevision() => _client.readHardwareRevision();
  Future<String> readSoftwareRevision() => _client.readSoftwareRevision();
  Future<String> readManufacturerName() => _client.readManufacturerName();
}
