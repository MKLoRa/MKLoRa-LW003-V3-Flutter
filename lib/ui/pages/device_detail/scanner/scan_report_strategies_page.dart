import 'package:flutter/material.dart';

import '../../../../../ble/lw003v3.dart';
import '../../../../../ui/widgets/ble_loading_overlay.dart';
import '../../../../../ui/widgets/device_detail/bottom_picker_dialog.dart';
import '../../../../../ui/widgets/device_detail/settings_widgets.dart';
import '../device_detail_utils.dart';
import 'scan_strategy_config_pages.dart';

class ScanReportStrategiesPage extends StatefulWidget {
  const ScanReportStrategiesPage({super.key, required this.session});

  final Lw003V3DeviceSession session;

  @override
  State<ScanReportStrategiesPage> createState() => _ScanReportStrategiesPageState();
}

class _ScanReportStrategiesPageState extends State<ScanReportStrategiesPage> {
  int _strategyIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    await runWithBleLoading(context, () async {
      final result = await widget.session.protocol.readScanReportStrategies();
      if (!mounted) return;
      setState(() {
        _strategyIndex = Lw003V3ParamHelpers.uint8(result.data)
            .clamp(0, Lw003V3OptionLists.scanReportStrategies.length - 1);
      });
    });
  }

  Future<void> _pickStrategy() async {
    final index = await showBottomPicker(
      context: context,
      options: Lw003V3OptionLists.scanReportStrategies,
      selectedIndex: _strategyIndex,
    );
    if (index == null || !mounted) return;
    setState(() => _strategyIndex = index);
    await runWithBleLoading(context, () async {
      final ok = await widget.session.protocol.writeScanReportStrategies([index]);
      if (mounted) await saveWithToast(context, () async => ok);
      if (mounted && ok) await _load();
    });
  }

  void _open(Widget page) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context) {
    final session = widget.session;
    return DetailScaffold(
      title: 'Scan Report Strategies',
      body: ListView(
        padding: const EdgeInsets.all(10),
        children: [
          SettingsCard(
            child: SettingsLabelRow(
              label: 'Strategy',
              child: BlueValueButton(
                text: Lw003V3OptionLists.scanReportStrategies[_strategyIndex],
                onTap: _pickStrategy,
              ),
            ),
          ),
          SettingsCard(
            child: SettingsNavRow(
              title: 'Timing Scan & Immediately Report',
              onTap: () => _open(TimingScanImmediatelyReportPage(session: session)),
            ),
          ),
          SettingsCard(
            child: SettingsNavRow(
              title: 'Periodic Scan & Immediately Report',
              onTap: () => _open(PeriodicScanImmediatelyReportPage(session: session)),
            ),
          ),
          SettingsCard(
            child: SettingsNavRow(
              title: 'Scan Always & Periodic Report',
              onTap: () => _open(ScanAlwaysPeriodicReportPage(session: session)),
            ),
          ),
          SettingsCard(
            child: SettingsNavRow(
              title: 'Periodic Scan & Periodic Report',
              onTap: () => _open(PeriodicScanPeriodicReportPage(session: session)),
            ),
          ),
          SettingsCard(
            child: SettingsNavRow(
              title: 'Scan Always & Timing Report',
              onTap: () => _open(ScanAlwaysTimingReportPage(session: session)),
            ),
          ),
          SettingsCard(
            child: SettingsNavRow(
              title: 'Timing Scan & Timing Report',
              onTap: () => _open(TimingScanTimingReportPage(session: session)),
            ),
          ),
          SettingsCard(
            child: SettingsNavRow(
              title: 'Periodic Scan & Timing Report',
              onTap: () => _open(PeriodicScanTimingReportPage(session: session)),
            ),
          ),
        ],
      ),
    );
  }
}
