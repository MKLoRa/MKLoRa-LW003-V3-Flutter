import 'lw003v3_data_codec.dart';

/// In-memory export cache (mirrors native LoRaLW003V3MokoSupport.exportDatas).
class Lw003V3ExportDataStore {
  final List<Lw003V3ExportRecord> records = [];
  final StringBuffer exportText = StringBuffer();
  int startTimeDays = 0;
  int? totalSum;

  void clear() {
    records.clear();
    exportText.clear();
    startTimeDays = 0;
    totalSum = null;
  }

  void appendRecords(List<Lw003V3ExportRecord> batch, {required bool insertAtHead}) {
    final formattedBatch = batch.map(_formatRecord).toList();
    if (insertAtHead) {
      for (var i = batch.length - 1; i >= 0; i--) {
        records.insert(0, batch[i]);
      }
      final previous = exportText.toString();
      exportText
        ..clear()
        ..write(formattedBatch.join())
        ..write(previous);
    } else {
      records.addAll(batch);
      for (final formatted in formattedBatch) {
        exportText.write(formatted);
      }
    }
  }

  String _formatRecord(Lw003V3ExportRecord record) {
    final buffer = StringBuffer('Time:${record.timeLabel}\n');
    if (record.rawData.isNotEmpty) {
      buffer.writeln('Raw Data:${record.rawData}');
    }
    buffer.writeln();
    return buffer.toString();
  }
}
