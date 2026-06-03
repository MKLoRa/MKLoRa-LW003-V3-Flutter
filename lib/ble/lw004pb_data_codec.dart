import 'lw004pb_param_helpers.dart';

class Lw004PbPayloadConfig {
  const Lw004PbPayloadConfig({required this.confirmed, required this.retransIndex});

  final bool confirmed;
  final int retransIndex;

  static Lw004PbPayloadConfig fromBytes(List<int> data) {
    if (data.length < 2) {
      return const Lw004PbPayloadConfig(confirmed: false, retransIndex: 0);
    }
    return Lw004PbPayloadConfig(
      confirmed: data[0] == 1,
      retransIndex: (data[1] - 1).clamp(0, 3),
    );
  }

  List<int> toBytes() => [confirmed ? 1 : 0, retransIndex + 1];
}

class Lw004PbTimePoint {
  Lw004PbTimePoint({required this.hour, required this.minute});

  int hour;
  int minute;

  int toMinutes() => hour * 60 + minute;

  static Lw004PbTimePoint fromMinutes(int value) {
    if (value == 0) {
      return Lw004PbTimePoint(hour: 0, minute: 0);
    }
    final hour = value ~/ 60;
    final minute = value % 60;
    return Lw004PbTimePoint(hour: hour == 24 ? 0 : hour, minute: minute);
  }
}

class Lw004PbTimeSegment {
  Lw004PbTimeSegment({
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
      ...Lw004PbParamHelpers.uint16Bytes(start),
      ...Lw004PbParamHelpers.uint16Bytes(end),
      ...Lw004PbParamHelpers.int32Bytes(reportInterval),
    ];
  }
}

class Lw004PbExportRecord {
  Lw004PbExportRecord({required this.rawData, DateTime? time}) : time = time ?? DateTime.now();

  final DateTime time;
  final String rawData;
}

class Lw004PbStorageNotifyParseResult {
  const Lw004PbStorageNotifyParseResult({this.records, this.totalSum});

  final List<Lw004PbExportRecord>? records;
  final int? totalSum;
}

class Lw004PbDataCodec {
  Lw004PbDataCodec._();

  /// Timing mode report points: one byte per point, 15-minute slots (native setTimePosReportPoints).
  static List<int> encodeTimePoints(List<Lw004PbTimePoint> points) {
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

  static List<Lw004PbTimePoint> decodeTimePoints(List<int> data) {
    final points = <Lw004PbTimePoint>[];
    for (final slot in data) {
      final totalMinutes = (slot & 0xFF) * 15;
      var hour = totalMinutes ~/ 60;
      final minute = totalMinutes % 60;
      if (hour == 24) {
        hour = 0;
      }
      points.add(Lw004PbTimePoint(hour: hour, minute: minute));
    }
    return points;
  }

  static List<int> encodeTimeSegments(List<Lw004PbTimeSegment> segments) {
    final bytes = <int>[];
    for (final segment in segments) {
      bytes.addAll(segment.encode());
    }
    return bytes;
  }

  static List<Lw004PbTimeSegment> decodeTimeSegments(List<int> data) {
    final segments = <Lw004PbTimeSegment>[];
    for (var i = 0; i + 7 < data.length; i += 8) {
      final start = Lw004PbParamHelpers.uint16(data.sublist(i, i + 2));
      final end = Lw004PbParamHelpers.uint16(data.sublist(i + 2, i + 4));
      final interval = Lw004PbParamHelpers.int32(data.sublist(i + 4, i + 8));
      final startPoint = Lw004PbTimePoint.fromMinutes(start);
      final endPoint = Lw004PbTimePoint.fromMinutes(end);
      segments.add(
        Lw004PbTimeSegment(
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

  static List<String> decodeMacRules(List<int> data) {
    final rules = <String>[];
    var index = 0;
    while (index < data.length) {
      final length = data[index];
      index++;
      if (index + length > data.length) break;
      rules.add(Lw004PbParamHelpers.bytesToHex(data.sublist(index, index + length)));
      index += length;
    }
    return rules;
  }

  static List<int> encodeMacRules(List<String> macs) {
    final bytes = <int>[];
    for (final mac in macs) {
      final macBytes = Lw004PbParamHelpers.hexToBytes(mac);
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
      ...Lw004PbParamHelpers.uint16Bytes(min),
      ...Lw004PbParamHelpers.uint16Bytes(max),
    ];
  }

  static ({int min, int max})? decodeIbeaconRange(List<int> data) {
    if (data.length < 5 || Lw004PbParamHelpers.uint8(data) != 1) {
      return null;
    }
    return (
      min: Lw004PbParamHelpers.uint16(data, offset: 1),
      max: Lw004PbParamHelpers.uint16(data, offset: 3),
    );
  }

  /// LW004PB indicator bitmask (2 bytes), aligned with native IndicatorSettingsActivity.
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
        Lw004PbParamHelpers.bytesToInt(data.sublist(offset, offset + 4));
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

  static Lw004PbStorageNotifyParseResult? parseStorageNotify(List<int> value) {
    if (value.length < 5 || value[0] != 0xED || value[1] != 0x02) {
      return null;
    }
    final cmd = value[2] & 0xFF;
    if (cmd != 0x01) {
      return null;
    }
    final dataCount = value[4] & 0xFF;
    if (dataCount > 0) {
      final notifyTime = DateTime.now();
      final records = <Lw004PbExportRecord>[];
      var index = 5;
      while (index < value.length) {
        final dataLength = value[index] & 0xFF;
        index++;
        var rawData = '';
        if (dataLength > 0 && index + dataLength <= value.length) {
          rawData = Lw004PbParamHelpers.bytesToHex(
            value.sublist(index, index + dataLength),
          );
          index += dataLength;
        }
        records.add(Lw004PbExportRecord(rawData: rawData, time: notifyTime));
      }
      return Lw004PbStorageNotifyParseResult(records: records);
    }
    if (value.length > 5) {
      var sum = 0;
      for (var i = 5; i < value.length; i++) {
        sum = (sum << 8) | (value[i] & 0xFF);
      }
      return Lw004PbStorageNotifyParseResult(totalSum: sum);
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
