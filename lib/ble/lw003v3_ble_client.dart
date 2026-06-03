import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';

import 'lw003v3_constants.dart';
import 'lw003v3_data_codec.dart';
import 'lw003v3_disconnect_event.dart';
import 'lw003v3_protocol_codec.dart';
import 'lw003v3_protocol_logger.dart';

class Lw003V3BleClient {
  BluetoothDevice? _device;
  BluetoothCharacteristic? _passwordChar;
  BluetoothCharacteristic? _disconnectChar;
  BluetoothCharacteristic? _paramsChar;
  BluetoothCharacteristic? _logNotifyChar;
  BluetoothCharacteristic? _storageNotifyChar;
  BluetoothCharacteristic? _modelNumberChar;
  BluetoothCharacteristic? _serialNumberChar;
  BluetoothCharacteristic? _firmwareRevisionChar;
  BluetoothCharacteristic? _hardwareRevisionChar;
  BluetoothCharacteristic? _softwareRevisionChar;
  BluetoothCharacteristic? _manufacturerNameChar;

  final Map<String, StreamSubscription<List<int>>> _notifySubscriptions = {};
  final Map<String, Completer<List<int>>> _pendingRequests = {};
  final Map<String, List<List<int>>> _packetBuffers = {};
  final _disconnectController = StreamController<Lw003V3DisconnectEvent>.broadcast();
  final _logNotifyController = StreamController<String>.broadcast();
  final _storageNotifyController =
      StreamController<Lw003V3StorageNotifyParseResult>.broadcast();
  var _logNotifySubscribed = false;
  StreamSubscription<BluetoothConnectionState>? _connectionStateSubscription;
  Future<void> _requestChain = Future<void>.value();
  Lw003V3DisconnectEvent? _pendingDisconnectEvent;
  var _disconnectEventEmitted = false;

  Stream<Lw003V3DisconnectEvent> get disconnectEvents => _disconnectController.stream;

  Stream<String> get logNotifyEvents => _logNotifyController.stream;

  Stream<Lw003V3StorageNotifyParseResult> get storageNotifyEvents =>
      _storageNotifyController.stream;

  bool get isLogNotifyEnabled => _logNotifySubscribed;

  BluetoothDevice? get device => _device;
  bool get isConnected => _device?.isConnected ?? false;

  Future<void> connectWithRetry(BluetoothDevice device) async {
    _device = device;
    _pendingDisconnectEvent = null;
    _disconnectEventEmitted = false;
    final deadline = DateTime.now().add(Lw003V3ProtocolConstants.connectTotalTimeout);
    Object? lastError;

    for (var attempt = 0; attempt < Lw003V3ProtocolConstants.connectMaxAttempts; attempt++) {
      final remaining = deadline.difference(DateTime.now());
      if (remaining <= Duration.zero) {
        throw TimeoutException(
          'Connection timed out after ${Lw003V3ProtocolConstants.connectTotalTimeout.inSeconds}s',
        );
      }

      try {
        if (device.isConnected) {
          await device.disconnect();
        }
        await device.connect(
          timeout: remaining,
          autoConnect: false,
        );
        if (Platform.isAndroid) {
          await device.requestMtu(247);
        }
        await _discoverServices(device);
        await _enableNotifications();
        await Future<void>.delayed(const Duration(milliseconds: 500));
        _listenConnectionState(device);
        return;
      } catch (error) {
        lastError = error;
        debugPrint('LW003V3 connect attempt ${attempt + 1} failed: $error');
        if (attempt < Lw003V3ProtocolConstants.connectMaxAttempts - 1) {
          await Future<void>.delayed(
            const Duration(milliseconds: Lw003V3ProtocolConstants.connectRetryDelayMs),
          );
        }
      }
    }

    throw lastError ?? Exception('Connection failed');
  }

  Future<void> disconnect() async {
    await disableLogNotify();
    await _clearSubscriptions();
    final device = _device;
    _device = null;
    if (device != null && device.isConnected) {
      await device.disconnect();
    }
  }

  Future<bool> verifyPassword(String password) async {
    final characteristic = _requireCharacteristic(_passwordChar, 'password');
    final response = await _sendFrame(
      characteristic: characteristic,
      payload: Lw003V3ProtocolCodec.buildPasswordFrame(password),
      key: Lw003V3ProtocolConstants.passwordCmd,
      matcher: Lw003V3ProtocolCodec.isPasswordSuccess,
    );
    return Lw003V3ProtocolCodec.isPasswordSuccess(response);
  }

  Future<Lw003V3ParamResult> readParam({
    required int key,
    Lw003V3ParamChannel channel = Lw003V3ParamChannel.runtime,
    bool packet = false,
  }) async {
    final characteristic = _characteristicForChannel(channel);
    final response = await _sendFrame(
      characteristic: characteristic,
      payload: Lw003V3ProtocolCodec.buildReadFrame(key: key, packet: packet),
      key: key,
    );
    final parsed = Lw003V3ProtocolCodec.parseReadResponse(response);
    if (parsed == null) {
      throw Lw003V3ProtocolException(
        'Invalid read response for 0x${key.toRadixString(16)}',
      );
    }
    return Lw003V3ParamResult(
      key: parsed.key,
      data: parsed.data,
      raw: response,
    );
  }

  Future<bool> writeParam({
    required int key,
    required List<int> data,
    Lw003V3ParamChannel channel = Lw003V3ParamChannel.runtime,
    bool packet = false,
    int packetCount = 1,
    int packetIndex = 0,
  }) async {
    final characteristic = _characteristicForChannel(channel);
    final response = await _sendFrame(
      characteristic: characteristic,
      payload: Lw003V3ProtocolCodec.buildWriteFrame(
        key: key,
        data: data,
        packet: packet,
        packetCount: packetCount,
        packetIndex: packetIndex,
      ),
      key: key,
      matcher: (value) => Lw003V3ProtocolCodec.isWriteAck(value, key),
    );
    return Lw003V3ProtocolCodec.isWriteSuccess(response, key);
  }

  /// Writes a parameter using the 0xEE packet frame (required by filter name rules).
  Future<bool> writePacketParam({
    required int key,
    required List<int> data,
    Lw003V3ParamChannel channel = Lw003V3ParamChannel.runtime,
  }) async {
    final maxLen = Lw003V3ProtocolConstants.packetDataMaxLength;
    final packetCount = data.isEmpty ? 1 : (data.length + maxLen - 1) ~/ maxLen;
    var offset = 0;
    for (var index = 0; index < packetCount; index++) {
      final remaining = data.length - offset;
      final chunkLen = data.isEmpty
          ? 0
          : remaining <= maxLen
              ? remaining
              : maxLen;
      final chunk = chunkLen == 0 ? const <int>[] : data.sublist(offset, offset + chunkLen);
      final ok = await writeParam(
        key: key,
        data: chunk,
        channel: channel,
        packet: true,
        packetCount: packetCount,
        packetIndex: index,
      );
      if (!ok) {
        return false;
      }
      offset += chunkLen;
    }
    return true;
  }

  Future<String> readDeviceInfoString(
    BluetoothCharacteristic characteristic, {
    required String name,
  }) async {
    final value = await characteristic.read();
    Lw003V3ProtocolLogger.logGattRead(name: name, value: value);
    return String.fromCharCodes(value.where((b) => b != 0)).trim();
  }

  Future<String> readModelNumber() => readDeviceInfoString(
        _requireCharacteristic(_modelNumberChar, 'model number'),
        name: 'modelNumber',
      );
  Future<String> readSerialNumber() => readDeviceInfoString(
        _requireCharacteristic(_serialNumberChar, 'serial number'),
        name: 'serialNumber',
      );
  Future<String> readFirmwareRevision() => readDeviceInfoString(
        _requireCharacteristic(_firmwareRevisionChar, 'firmware revision'),
        name: 'firmwareRevision',
      );
  Future<String> readHardwareRevision() => readDeviceInfoString(
        _requireCharacteristic(_hardwareRevisionChar, 'hardware revision'),
        name: 'hardwareRevision',
      );
  Future<String> readSoftwareRevision() => readDeviceInfoString(
        _requireCharacteristic(_softwareRevisionChar, 'software revision'),
        name: 'softwareRevision',
      );
  Future<String> readManufacturerName() => readDeviceInfoString(
        _requireCharacteristic(_manufacturerNameChar, 'manufacturer name'),
        name: 'manufacturerName',
      );

  Future<void> enableLogNotify() async {
    final characteristic = _logNotifyChar;
    if (characteristic == null) {
      throw Lw003V3ProtocolException('Log notify characteristic unavailable');
    }
    if (_logNotifySubscribed) {
      return;
    }
    await characteristic.setNotifyValue(true);
    await _notifySubscriptions['log']?.cancel();
    _notifySubscriptions['log'] = characteristic.onValueReceived.listen(
      (value) => _handleNotification('log', value),
    );
    _logNotifySubscribed = true;
  }

  Future<void> disableLogNotify() async {
    final characteristic = _logNotifyChar;
    if (characteristic == null || !_logNotifySubscribed) {
      return;
    }
    await _notifySubscriptions['log']?.cancel();
    _notifySubscriptions.remove('log');
    await characteristic.setNotifyValue(false);
    _logNotifySubscribed = false;
  }

  Future<void> _discoverServices(BluetoothDevice device) async {
    final services = await device.discoverServices();
    final deviceInfo = _findService(services, Lw003V3Uuids.deviceInfoService);
    final custom = _findService(services, Lw003V3Uuids.customService);

    if (deviceInfo == null) {
      throw Lw003V3ProtocolException('Device Information Service not found');
    }
    if (custom == null) {
      throw Lw003V3ProtocolException('Custom service 0xAA00 not found');
    }

    _modelNumberChar = _findCharacteristic(deviceInfo, Lw003V3Uuids.modelNumber);
    _serialNumberChar = _findCharacteristic(deviceInfo, Lw003V3Uuids.serialNumber);
    _firmwareRevisionChar = _findCharacteristic(deviceInfo, Lw003V3Uuids.firmwareRevision);
    _hardwareRevisionChar = _findCharacteristic(deviceInfo, Lw003V3Uuids.hardwareRevision);
    _softwareRevisionChar = _findCharacteristic(deviceInfo, Lw003V3Uuids.softwareRevision);
    _manufacturerNameChar = _findCharacteristic(deviceInfo, Lw003V3Uuids.manufacturerName);

    _passwordChar = _findCharacteristic(custom, Lw003V3Uuids.password);
    _disconnectChar = _findCharacteristic(custom, Lw003V3Uuids.disconnectNotify);
    _paramsChar = _findCharacteristic(custom, Lw003V3Uuids.params);
    _logNotifyChar = _findCharacteristic(custom, Lw003V3Uuids.logNotify);
    _storageNotifyChar = _findCharacteristic(custom, Lw003V3Uuids.storageDataNotify);

    if (_passwordChar == null || _paramsChar == null || _disconnectChar == null) {
      throw Lw003V3ProtocolException('Required custom characteristics not found');
    }
  }

  Future<void> _enableNotifications() async {
    await _subscribeCharacteristic(_passwordChar!, 'password');
    await _subscribeCharacteristic(_disconnectChar!, 'disconnect');
    await _subscribeCharacteristic(_paramsChar!, 'params');
    if (_storageNotifyChar != null) {
      await _subscribeCharacteristic(_storageNotifyChar!, 'storage');
    }
  }

  Future<void> _subscribeCharacteristic(
    BluetoothCharacteristic characteristic,
    String channelKey,
  ) async {
    await characteristic.setNotifyValue(true);
    await _notifySubscriptions[channelKey]?.cancel();
    _notifySubscriptions[channelKey] = characteristic.onValueReceived.listen(
      (value) => _handleNotification(channelKey, value),
    );
  }

  void _handleNotification(String channelKey, List<int> value) {
    if (value.isEmpty) {
      return;
    }

    if (channelKey == 'disconnect') {
      Lw003V3ProtocolLogger.logDisconnectNotify(value);
      final event = Lw003V3DisconnectEvent.fromNotificationBytes(value);
      if (event != null) {
        _pendingDisconnectEvent = event;
        if (!_disconnectEventEmitted && !isConnected) {
          _emitDisconnectEvent();
        }
      }
      return;
    }

    if (channelKey == 'storage') {
      Lw003V3ProtocolLogger.logRx(channel: channelKey, payload: value);
      final parsed = Lw003V3DataCodec.parseStorageNotify(value);
      if (parsed != null) {
        _storageNotifyController.add(parsed);
      }
      return;
    }

    if (channelKey == 'log') {
      Lw003V3ProtocolLogger.logRx(channel: channelKey, payload: value);
      if (value.isNotEmpty) {
        _logNotifyController.add(String.fromCharCodes(value));
      }
      return;
    }

    if (value[0] == Lw003V3ProtocolConstants.headPacket) {
      final requestKey = _requestKeyFromPacket(value);
      if (value.length >= 5 && value[1] == Lw003V3ProtocolConstants.flagWrite) {
        Lw003V3ProtocolLogger.logRx(channel: channelKey, payload: value);
        _completeRequest(requestKey, value);
        return;
      }
      if (!Lw003V3ProtocolCodec.isPacketReadChunk(value)) {
        return;
      }
      Lw003V3ProtocolLogger.logRx(channel: channelKey, payload: value, partialPacket: true);
      _packetBuffers.putIfAbsent(requestKey, () => []).add(value);
      final packets = _packetBuffers[requestKey]!;
      final expectedCount = value[3];
      if (packets.length >= expectedCount) {
        final merged = Lw003V3ProtocolCodec.reassemblePacketResponses(packets);
        _packetBuffers.remove(requestKey);
        Lw003V3ProtocolLogger.logRx(channel: channelKey, payload: merged);
        _completeRequest(requestKey, merged);
      }
      return;
    }

    Lw003V3ProtocolLogger.logRx(channel: channelKey, payload: value);
    final requestKey = _requestKeyFromFrame(value);
    _completeRequest(requestKey, value);
  }

  Future<List<int>> _sendFrame({
    required BluetoothCharacteristic characteristic,
    required List<int> payload,
    required int key,
    bool Function(List<int> value)? matcher,
  }) {
    return _enqueueRequest(() async {
      final requestKey = _requestKey(key);
      final completer = Completer<List<int>>();
      _pendingRequests[requestKey] = completer;

      try {
        Lw003V3ProtocolLogger.logTx(
          channel: _channelNameForCharacteristic(characteristic),
          key: key,
          payload: payload,
        );
        final withoutResponse = _shouldWriteWithoutResponse(characteristic);
        await characteristic.write(payload, withoutResponse: withoutResponse);
        final response = await completer.future.timeout(
          Lw003V3ProtocolConstants.requestTimeout,
          onTimeout: () {
            Lw003V3ProtocolLogger.logError('Request timeout for $requestKey');
            throw Lw003V3ProtocolTimeoutException(requestKey);
          },
        );
        if (matcher != null && !matcher(response)) {
          Lw003V3ProtocolLogger.logError('Unexpected response for $requestKey');
          throw Lw003V3ProtocolException('Unexpected response for $requestKey');
        }
        return response;
      } finally {
        _pendingRequests.remove(requestKey);
        _packetBuffers.remove(requestKey);
      }
    });
  }

  Future<T> _enqueueRequest<T>(Future<T> Function() action) {
    final task = _requestChain.then((_) => action());
    _requestChain = task.then((_) {}, onError: (_) {});
    return task;
  }

  bool _shouldWriteWithoutResponse(BluetoothCharacteristic characteristic) {
    final properties = characteristic.properties;
    if (properties.write) {
      return false;
    }
    return properties.writeWithoutResponse;
  }

  void _completeRequest(String requestKey, List<int> value) {
    final completer = _pendingRequests[requestKey];
    if (completer != null && !completer.isCompleted) {
      completer.complete(value);
    }
  }

  BluetoothCharacteristic _characteristicForChannel(Lw003V3ParamChannel channel) {
    return _requireCharacteristic(_paramsChar, 'params');
  }

  BluetoothService? _findService(List<BluetoothService> services, String uuid) {
    final target = Guid(uuid);
    for (final service in services) {
      if (service.uuid == target) {
        return service;
      }
    }
    return null;
  }

  BluetoothCharacteristic? _findCharacteristic(
    BluetoothService service,
    String uuid,
  ) {
    final target = Guid(uuid);
    for (final characteristic in service.characteristics) {
      if (characteristic.uuid == target) {
        return characteristic;
      }
    }
    return null;
  }

  BluetoothCharacteristic _requireCharacteristic(
    BluetoothCharacteristic? characteristic,
    String name,
  ) {
    if (characteristic == null) {
      throw Lw003V3ProtocolException('$name characteristic unavailable');
    }
    return characteristic;
  }

  String _channelNameForCharacteristic(BluetoothCharacteristic characteristic) {
    if (identical(characteristic, _passwordChar)) return 'password';
    if (identical(characteristic, _paramsChar)) return 'params';
    if (identical(characteristic, _logNotifyChar)) return 'log';
    if (identical(characteristic, _storageNotifyChar)) return 'storage';
    return characteristic.uuid.toString();
  }

  String _requestKey(int key) => key.toRadixString(16);

  String _requestKeyFromFrame(List<int> value) {
    if (value.length < 3) {
      return 'unknown';
    }
    return _requestKey(value[2] & 0xFF);
  }

  String _requestKeyFromPacket(List<int> value) {
    if (value.length < 3) {
      return 'unknown';
    }
    return _requestKey(value[2] & 0xFF);
  }

  void _listenConnectionState(BluetoothDevice device) {
    _connectionStateSubscription?.cancel();
    _connectionStateSubscription = device.connectionState.listen((state) {
      if (state == BluetoothConnectionState.disconnected) {
        _emitDisconnectEvent();
      }
    });
  }

  void _emitDisconnectEvent() {
    if (_disconnectEventEmitted) {
      return;
    }
    _disconnectEventEmitted = true;
    final event = _pendingDisconnectEvent ?? Lw003V3DisconnectEvent.generic;
    _pendingDisconnectEvent = null;
    _disconnectController.add(event);
  }

  Future<void> _clearSubscriptions() async {
    await _connectionStateSubscription?.cancel();
    _connectionStateSubscription = null;
    for (final subscription in _notifySubscriptions.values) {
      await subscription.cancel();
    }
    _notifySubscriptions.clear();
    for (final completer in _pendingRequests.values) {
      if (!completer.isCompleted) {
        completer.completeError(
          Lw003V3ProtocolException('Connection closed'),
        );
      }
    }
    _pendingRequests.clear();
    _packetBuffers.clear();
  }
}

enum Lw003V3ParamChannel {
  runtime,
}

class Lw003V3ParamResult {
  const Lw003V3ParamResult({
    required this.key,
    required this.data,
    required this.raw,
  });

  final int key;
  final List<int> data;
  final List<int> raw;
}

class Lw003V3ProtocolException implements Exception {
  Lw003V3ProtocolException(this.message);

  final String message;

  @override
  String toString() => 'Lw003V3ProtocolException: $message';
}

class Lw003V3ProtocolTimeoutException extends TimeoutException {
  Lw003V3ProtocolTimeoutException(String requestKey)
      : super(requestKey, Lw003V3ProtocolConstants.requestTimeout);

  static const userMessage = 'Failed';
}
