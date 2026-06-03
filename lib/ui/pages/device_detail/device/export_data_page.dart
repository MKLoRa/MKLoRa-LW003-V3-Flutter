import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../ble/lw003v3.dart';
import '../../../widgets/ble_loading_overlay.dart';
import '../../../widgets/common_confirm_dialog.dart';
import '../../../widgets/device_detail/settings_widgets.dart';
class ExportDataPage extends StatefulWidget {
  const ExportDataPage({super.key, required this.session});

  final Lw003V3DeviceSession session;

  @override
  State<ExportDataPage> createState() => _ExportDataPageState();
}

class _ExportDataPageState extends State<ExportDataPage> {
  final _daysController = TextEditingController();
  late final Lw003V3ExportCoordinator _export;

  @override
  void initState() {
    super.initState();
    _export = widget.session.exportCoordinator;
    _export.addListener(_refresh);
    if (_export.startDays > 0) {
      _daysController.text = _export.startDays.toString();
    }
  }

  void _refresh() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _export.removeListener(_refresh);
    _daysController.dispose();
    super.dispose();
  }

  Future<void> _start() async {
    final days = int.tryParse(_daysController.text.trim());
    if (days == null || days < 1 || days > 65535) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Days must be 1~65535')),
        );
      }
      return;
    }
    await runWithBleLoading(context, () async {
      _export.resetSession();
      _export.startDays = days;
      final ok = await widget.session.protocol.writeReadStorageData(
        Lw003V3ParamHelpers.uint16Bytes(days),
      );
      if (ok) {
        _export.isStarted = true;
        _export.isSyncing = true;
        await widget.session.protocol.writeSyncEnable([1]);
      }
      _refresh();
      if (mounted && !ok) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Failed')));
      }
    });
  }

  Future<void> _toggleSync() async {
    if (!_export.isStarted) return;
    await runWithBleLoading(context, () async {
      final enable = !_export.isSyncing;
      final ok = await widget.session.protocol.writeSyncEnable([enable ? 1 : 0]);
      if (ok) {
        _export.isSyncing = enable;
      }
      _refresh();
    });
  }

  Future<void> _empty() async {
    final ok = await showCommonConfirmDialog(
      context: context,
      message: 'Are you sure to empty the saved tracked datas?',
    );
    if (!ok || !mounted) return;
    await runWithBleLoading(context, () async {
      final cleared = await widget.session.protocol.writeClearStorageData();
      if (cleared) {
        _export.resetSession();
      }
      _refresh();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(cleared ? 'Empty success!' : 'Failed')),
        );
      }
    });
  }

  Future<void> _shareExport() async {
    final text = _export.buildExportText();
    if (text.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No data to export')),
        );
      }
      return;
    }
    await SharePlus.instance.share(ShareParams(text: text, subject: 'Tracked Log'));
  }

  @override
  Widget build(BuildContext context) {
    final sumLabel = _export.totalSum == null ? 'Sum:N/A' : 'Sum:${_export.totalSum}';
    return DetailScaffold(
      title: 'Export Data',
      body: ListView(
        padding: const EdgeInsets.all(10),
        children: [
          SettingsCard(
            child: SettingsLabelRow(
              label: 'Read Last N Days',
              child: IgnorePointer(
                ignoring: _export.isStarted,
                child: SettingsTextField(
                  controller: _daysController,
                  hint: '1~65535',
                ),
              ),
            ),
          ),
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: _export.isStarted ? null : _start,
                  child: const Text('Start'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ElevatedButton(
                  onPressed: _export.isStarted ? _toggleSync : null,
                  child: Text(_export.isSyncing ? 'Stop' : 'Sync'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text('$sumLabel  Count:${_export.records.length}'),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: _export.records.isEmpty ? null : _empty,
                  child: const Text('Empty'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton(
                  onPressed: _export.records.isEmpty ? null : _shareExport,
                  child: const Text('Export'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ..._export.records.map(
            (r) => SettingsCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(r.timeLabel, style: const TextStyle(fontWeight: FontWeight.w600)),
                  Text('MAC: ${r.mac}'),
                  Text('RSSI: ${r.rssi}dBm  Type: ${r.deviceType}'),
                  if (r.rawData.isNotEmpty) Text('Raw: ${r.rawData}'),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
