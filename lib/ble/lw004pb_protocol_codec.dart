import 'dart:convert';
import 'dart:typed_data';

import 'lw004pb_constants.dart';

class Lw004PbProtocolCodec {
  Lw004PbProtocolCodec._();

  static List<int> buildReadFrame({
    required int key,
    bool packet = false,
  }) {
    if (packet) {
      return [
        Lw004PbProtocolConstants.headPacket,
        Lw004PbProtocolConstants.flagRead,
        key,
        0x00,
      ];
    }
    return [
      Lw004PbProtocolConstants.headSingle,
      Lw004PbProtocolConstants.flagRead,
      key,
      0x00,
    ];
  }

  static List<int> buildWriteFrame({
    required int key,
    required List<int> data,
    bool packet = false,
    int packetCount = 1,
    int packetIndex = 0,
  }) {
    if (packet) {
      return [
        Lw004PbProtocolConstants.headPacket,
        Lw004PbProtocolConstants.flagWrite,
        key,
        packetCount,
        packetIndex,
        data.length,
        ...data,
      ];
    }
    return [
      Lw004PbProtocolConstants.headSingle,
      Lw004PbProtocolConstants.flagWrite,
      key,
      data.length,
      ...data,
    ];
  }

  static List<int> buildPasswordFrame(String password) {
    final passwordBytes = utf8.encode(password);
    return [
      Lw004PbProtocolConstants.headSingle,
      Lw004PbProtocolConstants.flagWrite,
      Lw004PbProtocolConstants.passwordCmd,
      passwordBytes.length,
      ...passwordBytes,
    ];
  }

  static bool isPasswordSuccess(List<int> value) {
    if (value.length < 5) {
      return false;
    }
    return value[0] == Lw004PbProtocolConstants.headSingle &&
        value[1] == Lw004PbProtocolConstants.flagWrite &&
        value[2] == Lw004PbProtocolConstants.passwordCmd &&
        value[3] == 0x01 &&
        value[4] == 0x01;
  }

  static bool isWriteAck(List<int> value, int key) {
    if (value.length < 5) {
      return false;
    }
    final cmd = value[2] & 0xFF;
    if (cmd != key) {
      return false;
    }
    if (value[0] == Lw004PbProtocolConstants.headSingle &&
        value[1] == Lw004PbProtocolConstants.flagWrite) {
      return value[3] == 0x01;
    }
    if (value[0] == Lw004PbProtocolConstants.headPacket &&
        value[1] == Lw004PbProtocolConstants.flagWrite) {
      return true;
    }
    return false;
  }

  static bool isWriteSuccess(List<int> value, int key) {
    if (!isWriteAck(value, key)) {
      return false;
    }
    return value[4] == 0x01;
  }

  static bool isPacketReadChunk(List<int> value) {
    return value.isNotEmpty &&
        value[0] == Lw004PbProtocolConstants.headPacket &&
        value.length >= 6 &&
        value[1] == Lw004PbProtocolConstants.flagRead;
  }

  static Lw004PbParsedFrame? parseReadResponse(List<int> value) {
    if (value.isEmpty) {
      return null;
    }
    final header = value[0];
    if (header == Lw004PbProtocolConstants.headSingle) {
      if (value.length < 4) {
        return null;
      }
      final key = value[2] & 0xFF;
      final length = value[3];
      if (value.length < 4 + length) {
        return null;
      }
      return Lw004PbParsedFrame(
        key: key,
        data: value.sublist(4, 4 + length),
      );
    }
    if (header == Lw004PbProtocolConstants.headPacket) {
      if (value.length < 6) {
        return null;
      }
      final key = value[2] & 0xFF;
      final length = value[5];
      if (value.length < 6 + length) {
        return null;
      }
      return Lw004PbParsedFrame(
        key: key,
        data: value.sublist(6, 6 + length),
        packetIndex: value[4],
        packetCount: value[3],
      );
    }
    return null;
  }

  static List<int> reassemblePacketResponses(List<List<int>> packets) {
    if (packets.isEmpty) {
      return const [];
    }
    final first = packets.first;
    if (first.isEmpty || first[0] != Lw004PbProtocolConstants.headPacket) {
      return const [];
    }
    final buffer = BytesBuilder();
    for (final packet in packets) {
      if (packet.length < 6) {
        continue;
      }
      final length = packet[5];
      buffer.add(packet.sublist(6, 6 + length));
    }
    final data = buffer.toBytes();
    final key = first[2] & 0xFF;
    return [
      Lw004PbProtocolConstants.headSingle,
      Lw004PbProtocolConstants.flagRead,
      key,
      data.length,
      ...data,
    ];
  }
}

class Lw004PbParsedFrame {
  const Lw004PbParsedFrame({
    required this.key,
    required this.data,
    this.packetIndex,
    this.packetCount,
  });

  final int key;
  final List<int> data;
  final int? packetIndex;
  final int? packetCount;
}
