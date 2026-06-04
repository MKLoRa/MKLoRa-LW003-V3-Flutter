import 'package:flutter/material.dart';

import '../../../../../../ble/lw003v3.dart';
import '../../../../../../ui/widgets/ble_loading_overlay.dart';
import '../../../../../../ui/widgets/device_detail/settings_widgets.dart';
import '../../device_detail_utils.dart';
import 'filter_bxp_button_page.dart';
import 'filter_bxp_ibeacon_page.dart';
import 'filter_bxp_tag_page.dart';
import 'filter_ibeacon_page.dart';
import 'filter_other_page.dart';
import 'filter_tlm_page.dart';
import 'filter_uid_page.dart';
import 'filter_url_page.dart';

/// Filter by Raw Data — aligned with native FilterRawDataSwitchActivity (0x9A, 11 bytes).
class FilterRawDataPage extends StatefulWidget {
  const FilterRawDataPage({super.key, required this.session});
  final Lw003V3DeviceSession session;

  @override
  State<FilterRawDataPage> createState() => _FilterRawDataPageState();
}

class _FilterRawDataPageState extends State<FilterRawDataPage> {
  Lw003V3FilterRawDataSwitchState? _flags;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    await runWithBleLoading(context, () async {
      final data = (await widget.session.protocol.readFilterRawData()).data;
      if (!mounted) return;
      setState(() => _flags = Lw003V3DataCodec.decodeFilterRawDataSwitches(data));
    });
  }

  Future<void> _openSubPage(Widget page) async {
    await pushDetailPage(context, page);
    if (mounted) await _load();
  }

  Future<void> _toggleSwitch({
    required bool current,
    required Future<bool> Function(List<int> data) write,
  }) async {
    await runWithBleLoading(context, () async {
      final ok = await write([current ? 0 : 1]);
      if (!mounted) return;
      if (!ok) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Save failed')),
        );
        return;
      }
      await _load();
    });
  }

  String _onOff(bool value) => value ? 'ON' : 'OFF';

  Widget _navRow({
    required String title,
    required bool enabled,
    required VoidCallback onTap,
  }) {
    return SettingsNavRow(
      title: title,
      trailing: _onOff(enabled),
      onTap: onTap,
    );
  }

  @override
  Widget build(BuildContext context) {
    final session = widget.session;
    final flags = _flags;
    return DetailScaffold(
      title: 'Filter by Raw Data',
      body: ListView(
        padding: const EdgeInsets.all(10),
        children: [
          if (flags == null)
            const SettingsCard(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: Center(child: Text('Loading…')),
              ),
            )
          else
            SettingsCard(
              margin: EdgeInsets.zero,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _navRow(
                    title: 'iBeacon',
                    enabled: flags.ibeacon,
                    onTap: () => _openSubPage(FilterIbeaconPage(session: session)),
                  ),
                  const SettingsDivider(),
                  _navRow(
                    title: 'Eddystone-UID',
                    enabled: flags.uid,
                    onTap: () => _openSubPage(FilterUidPage(session: session)),
                  ),
                  const SettingsDivider(),
                  _navRow(
                    title: 'Eddystone-URL',
                    enabled: flags.url,
                    onTap: () => _openSubPage(FilterUrlPage(session: session)),
                  ),
                  const SettingsDivider(),
                  _navRow(
                    title: 'Eddystone-TLM',
                    enabled: flags.tlm,
                    onTap: () => _openSubPage(FilterTlmPage(session: session)),
                  ),
                  const SettingsDivider(),
                  _navRow(
                    title: 'BXP - iBeacon',
                    enabled: flags.bxpIbeacon,
                    onTap: () => _openSubPage(FilterBxpIbeaconPage(session: session)),
                  ),
                  const SettingsDivider(),
                  SettingsSwitchRow(
                    label: 'BXP - Device Info',
                    value: flags.bxpDevice,
                    onChanged: (_) => _toggleSwitch(
                      current: flags.bxpDevice,
                      write: session.protocol.writeFilterBxpDevice,
                    ),
                  ),
                  const SettingsDivider(),
                  SettingsSwitchRow(
                    label: 'BXP – ACC',
                    value: flags.bxpAcc,
                    onChanged: (_) => _toggleSwitch(
                      current: flags.bxpAcc,
                      write: session.protocol.writeFilterBxpAcc,
                    ),
                  ),
                  const SettingsDivider(),
                  SettingsSwitchRow(
                    label: 'BXP - T&H',
                    value: flags.bxpTh,
                    onChanged: (_) => _toggleSwitch(
                      current: flags.bxpTh,
                      write: session.protocol.writeFilterBxpTh,
                    ),
                  ),
                  const SettingsDivider(),
                  _navRow(
                    title: 'BXP - Button',
                    enabled: flags.bxpButton,
                    onTap: () => _openSubPage(FilterBxpButtonPage(session: session)),
                  ),
                  const SettingsDivider(),
                  _navRow(
                    title: 'BXP - Tag',
                    enabled: flags.bxpTag,
                    onTap: () => _openSubPage(FilterBxpTagPage(session: session)),
                  ),
                  const SettingsDivider(),
                  _navRow(
                    title: 'Other',
                    enabled: flags.other,
                    onTap: () => _openSubPage(FilterOtherPage(session: session)),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
