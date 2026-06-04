import 'package:flutter/material.dart';

import '../../../../../ble/lw003v3.dart';
import '../../../../../ui/widgets/ble_loading_overlay.dart';
import '../../../../../ui/widgets/device_detail/bottom_picker_dialog.dart';
import '../../../../../ui/widgets/device_detail/settings_widgets.dart';
import '../scanner/bluetooth_filter_settings_page.dart';
import '../scanner/payload_content_selection_page.dart';
import '../scanner/scan_report_strategies_page.dart';

class ScannerTab extends StatefulWidget {
  const ScannerTab({super.key, required this.session});

  final Lw003V3DeviceSession session;

  @override
  State<ScannerTab> createState() => ScannerTabState();
}

class ScannerTabState extends State<ScannerTab> {
  static const _dataRetentionTips =
      '*Data retention strategy when the report interval isn\'t enough to upload all the data for the current reporting cycle';

  final _heartbeatController = TextEditingController();
  int _retentionIndex = 0;
  int _maxLengthIndex = 0;

  Future<void> load({bool showOverlay = true}) async {
    await runWithBleLoading(
      context,
      () async {
        final api = widget.session.protocol;
        final heartbeat = await api.readHeartbeatInterval();
        final retention = await api.readDataRetentionStrategy();
        final maxLength = await api.readReportDataMaxLength();
        if (!mounted) return;
        setState(() {
          _heartbeatController.text =
              Lw003V3ParamHelpers.bytesToInt(heartbeat.data).toString();
          _retentionIndex = Lw003V3ParamHelpers.uint8(retention.data)
              .clamp(0, Lw003V3OptionLists.dataRetentionStrategies.length - 1);
          _maxLengthIndex = Lw003V3ParamHelpers.uint8(maxLength.data)
              .clamp(0, Lw003V3OptionLists.reportDataMaxLengths.length - 1);
        });
      },
      showOverlay: showOverlay,
    );
  }

  Future<bool> save() async {
    final text = _heartbeatController.text.trim();
    final value = int.tryParse(text);
    if (value == null || value < 1 || value > 14400) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Heartbeat interval must be 1~14400')),
        );
      }
      return false;
    }
    final results = await Future.wait([
      widget.session.protocol.writeHeartbeatInterval(Lw003V3ParamHelpers.uint16Bytes(value)),
      widget.session.protocol.writeDataRetentionStrategy([_retentionIndex]),
      widget.session.protocol.writeReportDataMaxLength([_maxLengthIndex]),
    ]);
    return results.every((r) => r);
  }

  Future<void> _pickRetention() async {
    final index = await showBottomPicker(
      context: context,
      options: Lw003V3OptionLists.dataRetentionStrategies,
      selectedIndex: _retentionIndex,
    );
    if (index != null) setState(() => _retentionIndex = index);
  }

  Future<void> _pickMaxLength() async {
    final index = await showBottomPicker(
      context: context,
      options: Lw003V3OptionLists.reportDataMaxLengths,
      selectedIndex: _maxLengthIndex,
    );
    if (index != null) setState(() => _maxLengthIndex = index);
  }

  @override
  void dispose() {
    _heartbeatController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(10),
      children: [
        SettingsCard(
          child: SettingsNavRow(
            title: 'Scan Report Strategies',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => ScanReportStrategiesPage(session: widget.session),
              ),
            ),
          ),
        ),
        SettingsCard(
          child: SettingsNavRow(
            title: 'Payload Content Selection',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => PayloadContentSelectionPage(session: widget.session),
              ),
            ),
          ),
        ),
        SettingsCard(
          child: SettingsNavRow(
            title: 'Bluetooth Filter Settings',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => BluetoothFilterSettingsPage(session: widget.session),
              ),
            ),
          ),
        ),
        SettingsCard(
          child: SettingsLabelRow(
            label: 'Heartbeat Interval',
            child: SettingsTextField(
              controller: _heartbeatController,
              hint: '1~14400',
              maxLength: 5,
              suffix: 'Min',
            ),
          ),
        ),
        SettingsCard(
          child: SettingsLabelRow(
            label: 'Report Data Max Length',
            child: BlueValueButton(
              text: Lw003V3OptionLists.reportDataMaxLengths[_maxLengthIndex],
              onTap: _pickMaxLength,
            ),
          ),
        ),
        SettingsCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SettingsLabelRow(
                label: 'Data Retention Strategy',
                child: BlueValueButton(
                  text: Lw003V3OptionLists.dataRetentionStrategies[_retentionIndex],
                  onTap: _pickRetention,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                _dataRetentionTips,
                style: TextStyle(
                  fontSize: 12,
                  color: Color(0xFF333333),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
