import 'dart:async';

import 'package:flutter/foundation.dart';

import 'lw003v3_ble_client.dart';
import 'lw003v3_data_codec.dart';

class Lw003V3ExportCoordinator extends ChangeNotifier {
  final records = <Lw003V3ExportRecord>[];
  int? totalSum;
  var isSyncing = false;
  var isStarted = false;
  int startDays = 0;

  StreamSubscription<Lw003V3StorageNotifyParseResult>? _subscription;

  void attach(Lw003V3BleClient client) {
    _subscription?.cancel();
    _subscription = client.storageNotifyEvents.listen(_onNotify);
  }

  void detach() {
    _subscription?.cancel();
    _subscription = null;
  }

  void resetSession() {
    records.clear();
    totalSum = null;
    isSyncing = false;
    isStarted = false;
    startDays = 0;
    notifyListeners();
  }

  void _onNotify(Lw003V3StorageNotifyParseResult result) {
    if (result.records != null) {
      records.addAll(result.records!);
    }
    if (result.totalSum != null) {
      totalSum = result.totalSum;
    }
    notifyListeners();
  }

  String buildExportText() {
    final buffer = StringBuffer();
    for (final record in records) {
      buffer.write(record.toLogBlock());
    }
    return buffer.toString();
  }
}
