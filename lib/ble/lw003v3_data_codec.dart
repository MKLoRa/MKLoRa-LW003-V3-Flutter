import 'lw003v3_param_helpers.dart';

class Lw003V3PayloadConfig {
  const Lw003V3PayloadConfig({required this.confirmed, required this.retransIndex});

  final bool confirmed;
  final int retransIndex;

  static Lw003V3PayloadConfig fromBytes(List<int> data) {
    if (data.length < 2) {
      return const Lw003V3PayloadConfig(confirmed: false, retransIndex: 0);
    }
    return Lw003V3PayloadConfig(
      confirmed: data[0] == 1,
      retransIndex: (data[1] - 1).clamp(0, 3),
    );
  }

  List<int> toBytes() => [confirmed ? 1 : 0, retransIndex + 1];
}

class Lw003V3FilterRawDataSwitchState {
  const Lw003V3FilterRawDataSwitchState({
    required this.ibeacon,
    required this.uid,
    required this.url,
    required this.tlm,
    required this.bxpIbeacon,
    required this.bxpDevice,
    required this.bxpAcc,
    required this.bxpTh,
    required this.bxpButton,
    required this.bxpTag,
    required this.other,
  });

  final bool ibeacon;
  final bool uid;
  final bool url;
  final bool tlm;
  final bool bxpIbeacon;
  final bool bxpDevice;
  final bool bxpAcc;
  final bool bxpTh;
  final bool bxpButton;
  final bool bxpTag;
  final bool other;
}

class Lw003V3OtherDataBlock {
  Lw003V3OtherDataBlock({
    this.dataTypeHex = '',
    this.start = 1,
    this.end = 1,
  });

  String dataTypeHex;
  int start;
  int end;

  static List<Lw003V3OtherDataBlock> decodeList(List<int> data) {
    final blocks = <Lw003V3OtherDataBlock>[];
    for (var i = 0; i + 2 < data.length; i += 3) {
      final type = data[i] & 0xFF;
      blocks.add(
        Lw003V3OtherDataBlock(
          dataTypeHex: type == 0
              ? ''
              : type.toRadixString(16).padLeft(2, '0').toUpperCase(),
          start: data[i + 1] & 0xFF,
          end: data[i + 2] & 0xFF,
        ),
      );
    }
    return blocks;
  }

  List<int> toBytes() {
    final type = dataTypeHex.trim().isEmpty
        ? 0
        : int.parse(dataTypeHex.trim(), radix: 16);
    return [type & 0xFF, start & 0xFF, end & 0xFF];
  }

  static bool validateList(List<Lw003V3OtherDataBlock> blocks) {
    for (final block in blocks) {
      final typeText = block.dataTypeHex.trim();
      if (typeText.isNotEmpty) {
        final type = int.tryParse(typeText, radix: 16);
        if (type == null || type < 0 || type > 0xFF) {
          return false;
        }
      }
      if (block.start < 1 ||
          block.start > 29 ||
          block.end < 1 ||
          block.end > 29 ||
          block.end < block.start) {
        return false;
      }
    }
    return true;
  }

  static List<int> encodeList(List<Lw003V3OtherDataBlock> blocks) {
    final bytes = <int>[];
    for (final block in blocks) {
      bytes.addAll(block.toBytes());
    }
    return bytes;
  }
}

class Lw003V3TimePoint {
  Lw003V3TimePoint({required this.hour, required this.minute});

  int hour;
  int minute;

  int toMinutes() => hour * 60 + minute;

  static Lw003V3TimePoint fromMinutes(int value) {
    if (value == 0) {
      return Lw003V3TimePoint(hour: 0, minute: 0);
    }
    final hour = value ~/ 60;
    final minute = value % 60;
    return Lw003V3TimePoint(hour: hour == 24 ? 0 : hour, minute: minute);
  }
}

class Lw003V3TimeSegment {
  Lw003V3TimeSegment({
    required this.startHour,
    required this.startMinute,
    required this.endHour,
    required this.endMinute,
    required this.reportInterval,
  });

  int startHour;
  int startMinute;
  int endHour;
  int endMinute;
  int reportInterval;

  List<int> encode() {
    final start = startHour * 60 + startMinute;
    final end = endHour * 60 + endMinute;
    return [
      ...Lw003V3ParamHelpers.uint16Bytes(start),
      ...Lw003V3ParamHelpers.uint16Bytes(end),
      ...Lw003V3ParamHelpers.int32Bytes(reportInterval),
    ];
  }
}

class Lw003V3ExportRecord {
  Lw003V3ExportRecord({
    required this.timeLabel,
    required this.mac,
    required this.rssi,
    required this.deviceType,
    this.rawData = '',
  });

  final String timeLabel;
  final String mac;
  final int rssi;
  final String deviceType;
  final String rawData;

  String toLogBlock() {
    final buffer = StringBuffer()
      ..writeln('Time:$timeLabel')
      ..writeln('Mac Address:$mac')
      ..writeln('RSSI:${rssi}dBm')
      ..writeln('Device Type:$deviceType');
    if (rawData.isNotEmpty) {
      buffer.writeln('Raw Data:$rawData');
    }
    buffer.writeln();
    return buffer.toString();
  }
}

class Lw003V3StorageNotifyParseResult {
  const Lw003V3StorageNotifyParseResult({this.records, this.totalSum});

  final List<Lw003V3ExportRecord>? records;
  final int? totalSum;
}

class Lw003V3DataCodec {
  Lw003V3DataCodec._();

  /// LW003 scan/report time points: 10-minute slots; 144 = 00:00 (native).
  static List<int> encodeScanTimePoints(List<Lw003V3TimePoint> points) {
    final bytes = <int>[];
    for (final point in points) {
      if (point.hour == 0 && point.minute == 0) {
        bytes.add(144);
      } else {
        bytes.add((point.hour * 60 + point.minute) ~/ 10);
      }
    }
    return bytes;
  }

  static List<Lw003V3TimePoint> decodeScanTimePoints(List<int> data) {
    final points = <Lw003V3TimePoint>[];
    for (final slot in data) {
      if (slot == 144) {
        points.add(Lw003V3TimePoint(hour: 0, minute: 0));
        continue;
      }
      final totalMinutes = (slot & 0xFF) * 10;
      var hour = totalMinutes ~/ 60;
      final minute = totalMinutes % 60;
      if (hour == 24) {
        hour = 0;
      }
      points.add(Lw003V3TimePoint(hour: hour, minute: minute));
    }
    return points;
  }

  static List<int> encodePayloadFlag(int flag, int byteCount) {
    if (byteCount <= 1) {
      return [flag & 0xFF];
    }
    final bytes = <int>[];
    for (var shift = (byteCount - 1) * 8; shift >= 0; shift -= 8) {
      bytes.add((flag >> shift) & 0xFF);
    }
    return bytes;
  }

  static int decodePayloadFlag(List<int> data) => Lw003V3ParamHelpers.bytesToInt(data);

  static int encodeLw003Indicator({
    required bool lowPower,
    required bool charging,
    required bool bleBroadcast,
  }) =>
      (lowPower ? 1 : 0) | (charging ? 2 : 0) | (bleBroadcast ? 4 : 0);

  /// Timing mode report points: one byte per point, 15-minute slots (legacy).
  static List<int> encodeTimePoints(List<Lw003V3TimePoint> points) {
    final bytes = <int>[];
    for (final point in points) {
      if (point.hour == 0 && point.minute == 0) {
        bytes.add(96);
      } else {
        bytes.add((point.hour * 60 + point.minute) ~/ 15);
      }
    }
    return bytes;
  }

  static List<Lw003V3TimePoint> decodeTimePoints(List<int> data) {
    final points = <Lw003V3TimePoint>[];
    for (final slot in data) {
      final totalMinutes = (slot & 0xFF) * 15;
      var hour = totalMinutes ~/ 60;
      final minute = totalMinutes % 60;
      if (hour == 24) {
        hour = 0;
      }
      points.add(Lw003V3TimePoint(hour: hour, minute: minute));
    }
    return points;
  }

  static List<int> encodeTimeSegments(List<Lw003V3TimeSegment> segments) {
    final bytes = <int>[];
    for (final segment in segments) {
      bytes.addAll(segment.encode());
    }
    return bytes;
  }

  static List<Lw003V3TimeSegment> decodeTimeSegments(List<int> data) {
    final segments = <Lw003V3TimeSegment>[];
    for (var i = 0; i + 7 < data.length; i += 8) {
      final start = Lw003V3ParamHelpers.uint16(data.sublist(i, i + 2));
      final end = Lw003V3ParamHelpers.uint16(data.sublist(i + 2, i + 4));
      final interval = Lw003V3ParamHelpers.int32(data.sublist(i + 4, i + 8));
      final startPoint = Lw003V3TimePoint.fromMinutes(start);
      final endPoint = Lw003V3TimePoint.fromMinutes(end);
      segments.add(
        Lw003V3TimeSegment(
          startHour: startPoint.hour,
          startMinute: startPoint.minute,
          endHour: endPoint.hour,
          endMinute: endPoint.minute,
          reportInterval: interval,
        ),
      );
    }
    return segments;
  }

  /// Raw-data type switches (0x9A), aligned with native FilterRawDataSwitchActivity.
  static Lw003V3FilterRawDataSwitchState? decodeFilterRawDataSwitches(List<int> data) {
    if (data.length >= 11) {
      return Lw003V3FilterRawDataSwitchState(
        ibeacon: data[0] == 1,
        uid: data[1] == 1,
        url: data[2] == 1,
        tlm: data[3] == 1,
        bxpIbeacon: data[4] == 1,
        bxpDevice: data[5] == 1,
        bxpAcc: data[6] == 1,
        bxpTh: data[7] == 1,
        bxpButton: data[8] == 1,
        bxpTag: data[9] == 1,
        other: data[10] == 1,
      );
    }
    if (data.length >= 9) {
      return Lw003V3FilterRawDataSwitchState(
        other: data[0] == 1,
        ibeacon: data[1] == 1,
        uid: data[2] == 1,
        url: data[3] == 1,
        tlm: data[4] == 1,
        bxpAcc: data[5] == 1,
        bxpTh: data[6] == 1,
        bxpIbeacon: data[7] == 1,
        bxpDevice: false,
        bxpButton: false,
        bxpTag: false,
      );
    }
    return null;
  }

  static List<String> decodeMacRules(List<int> data) {
    final rules = <String>[];
    var index = 0;
    while (index < data.length) {
      final length = data[index];
      index++;
      if (index + length > data.length) break;
      rules.add(Lw003V3ParamHelpers.bytesToHex(data.sublist(index, index + length)));
      index += length;
    }
    return rules;
  }

  static List<int> encodeMacRules(List<String> macs) {
    final bytes = <int>[];
    for (final mac in macs) {
      final macBytes = Lw003V3ParamHelpers.hexToBytes(mac);
      if (macBytes.isEmpty) continue;
      bytes.add(macBytes.length);
      bytes.addAll(macBytes);
    }
    return bytes;
  }

  static List<String> decodeNameRules(List<int> data) {
    final rules = <String>[];
    var index = 0;
    while (index < data.length) {
      final length = data[index] & 0xFF;
      index++;
      if (index + length > data.length) break;
      rules.add(String.fromCharCodes(data.sublist(index, index + length)));
      index += length;
    }
    return rules;
  }

  static List<int> encodeNameRules(List<String> names) {
    final bytes = <int>[];
    for (final name in names) {
      final nameBytes = name.codeUnits;
      if (nameBytes.isEmpty) continue;
      bytes.add(nameBytes.length);
      bytes.addAll(nameBytes);
    }
    return bytes;
  }

  /// iBeacon / MKiBeacon major or minor range: [enable, min u16, max u16].
  static List<int> encodeIbeaconRange({
    required bool enabled,
    required int min,
    required int max,
  }) {
    return [
      enabled ? 1 : 0,
      ...Lw003V3ParamHelpers.uint16Bytes(min),
      ...Lw003V3ParamHelpers.uint16Bytes(max),
    ];
  }

  static ({int min, int max})? decodeIbeaconRange(List<int> data) {
    if (data.length < 5 || Lw003V3ParamHelpers.uint8(data) != 1) {
      return null;
    }
    return (
      min: Lw003V3ParamHelpers.uint16(data, offset: 1),
      max: Lw003V3ParamHelpers.uint16(data, offset: 3),
    );
  }

  /// LW003V3 indicator bitmask (2 bytes), aligned with native IndicatorSettingsActivity.
  static int encodeIndicator({
    required bool deviceState,
    required bool lowPower,
    required bool charging,
    required bool fullCharge,
    required bool bleConnection,
    required bool networkCheck,
    required bool fix,
    required bool fixSuccess,
    required bool fixFail,
  }) {
    return (deviceState ? 1 : 0) |
        (lowPower ? 2 : 0) |
        (charging ? 4 : 0) |
        (fullCharge ? 8 : 0) |
        (bleConnection ? 16 : 0) |
        (networkCheck ? 32 : 0) |
        (fix ? 64 : 0) |
        (fixSuccess ? 128 : 0) |
        (fixFail ? 256 : 0);
  }

  static Map<String, bool> decodeIndicator(int value) {
    return {
      'deviceState': (value & 1) == 1,
      'lowPower': (value & 2) == 2,
      'charging': (value & 4) == 4,
      'fullCharge': (value & 8) == 8,
      'bleConnection': (value & 16) == 16,
      'networkCheck': (value & 32) == 32,
      'fix': (value & 64) == 64,
      'fixSuccess': (value & 128) == 128,
      'fixFail': (value & 256) == 256,
    };
  }

  static Map<String, bool> decodeSelftestStatus(int value) {
    return {
      'ok': value == 0,
      'gpsFail': (value & 0x01) == 0x01,
      'axisFail': (value & 0x02) == 0x02,
      'flashFail': (value & 0x04) == 0x04,
    };
  }

  static Map<String, int>? decodeBatteryInfo(List<int> data) {
    if (data.length < 36) {
      return null;
    }
    int readField(int offset) =>
        Lw003V3ParamHelpers.bytesToInt(data.sublist(offset, offset + 4));
    return {
      'runtime': readField(0),
      'advTimes': readField(4),
      'flashTimes': readField(8),
      'axisDuration': readField(12),
      'bleFixDuration': readField(16),
      'wifiFixDuration': readField(20),
      'gpsFixDuration': readField(24),
      'loraTransmissionTimes': readField(28),
      'loraPower': readField(32),
    };
  }

  static String _timeZoneLabel(int timezone) {
    if (timezone < 0) {
      if (timezone % 2 == 0) {
        return 'UTC${timezone ~/ 2}:00';
      }
      return timezone < -1 ? 'UTC${(timezone + 1) ~/ 2}:30' : 'UTC-00:30';
    }
    if (timezone == 0) {
      return 'UTC';
    }
    if (timezone % 2 == 0) {
      return 'UTC+${timezone ~/ 2}:00';
    }
    return 'UTC+${(timezone - 1) ~/ 2}:30';
  }

  static int _timezoneOffsetMinutes(int timezone) {
    if (timezone == 0) return 0;
    if (timezone % 2 == 0) return (timezone ~/ 2) * 60;
    if (timezone > 0) return ((timezone - 1) ~/ 2) * 60 + 30;
    if (timezone < -1) return ((timezone + 1) ~/ 2) * 60 - 30;
    return -30;
  }

  static String _formatExportTime(int timestampSec, int timezone) {
    final utc = DateTime.fromMillisecondsSinceEpoch(timestampSec * 1000, isUtc: true);
    final local = utc.add(Duration(minutes: _timezoneOffsetMinutes(timezone)));
    final y = local.year.toString().padLeft(4, '0');
    final m = local.month.toString().padLeft(2, '0');
    final d = local.day.toString().padLeft(2, '0');
    final h = local.hour.toString().padLeft(2, '0');
    final min = local.minute.toString().padLeft(2, '0');
    final s = local.second.toString().padLeft(2, '0');
    return '$y-$m-$d $h:$min:$s ${_timeZoneLabel(timezone)}';
  }

  static Lw003V3StorageNotifyParseResult? parseStorageNotify(List<int> value) {
    if (value.length < 5 || value[0] != 0xED || value[1] != 0x02) {
      return null;
    }
    final cmd = value[2] & 0xFF;
    if (cmd != 0x01) {
      return null;
    }
    final dataCount = value[4] & 0xFF;
    if (dataCount > 0) {
      final records = <Lw003V3ExportRecord>[];
      var index = 5;
      while (index < value.length) {
        final dataLength = value[index] & 0xFF;
        index++;
        if (index >= value.length) break;
        final type = value[index] & 0xFF;
        index++;
        if (index + 5 > value.length) break;
        final timeBytes = value.sublist(index, index + 5);
        index += 5;
        if (index + 6 > value.length) break;
        final macBytes = value.sublist(index, index + 6);
        index += 6;
        if (index >= value.length) break;
        final rssi = Lw003V3ParamHelpers.byte0([value[index]]);
        index++;
        var rawData = '';
        if (dataLength > 13 && index + dataLength - 13 <= value.length) {
          rawData = Lw003V3ParamHelpers.bytesToHex(
            value.sublist(index, index + dataLength - 13),
          );
          index += dataLength - 13;
        }
        final timestamp = Lw003V3ParamHelpers.bytesToInt(timeBytes.sublist(0, 4));
        final timezone = Lw003V3ParamHelpers.byte0([timeBytes[4]]);
        records.add(
          Lw003V3ExportRecord(
            timeLabel: _formatExportTime(timestamp, timezone),
            mac: Lw003V3ParamHelpers.formatMac(macBytes),
            rssi: rssi,
            deviceType: type.toString(),
            rawData: rawData,
          ),
        );
      }
      return Lw003V3StorageNotifyParseResult(records: records);
    }
    if (value.length > 5) {
      final sum = Lw003V3ParamHelpers.bytesToInt(value.sublist(5));
      return Lw003V3StorageNotifyParseResult(totalSum: sum);
    }
    return null;
  }

  static List<int> encodeLoraUplinkStrategy({
    required bool adr,
    required int dr1,
    required int dr2,
  }) =>
      [adr ? 1 : 0, 1, dr1, dr2];

  static List<int> encodeAccCondition(int threshold, int duration) => [threshold, duration];
}
