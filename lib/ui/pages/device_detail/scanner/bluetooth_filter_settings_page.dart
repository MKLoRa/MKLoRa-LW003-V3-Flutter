import 'package:flutter/material.dart';

import '../../../../../ble/lw003v3.dart';
import '../../../../../ui/widgets/ble_loading_overlay.dart';
import '../../../../../ui/widgets/device_detail/bottom_picker_dialog.dart';
import '../../../theme/device_detail_theme.dart';
import '../../../../../ui/widgets/device_detail/settings_widgets.dart';
import '../device_detail_utils.dart';
import '../pos/filter/filter_adv_name_page.dart';
import '../pos/filter/filter_mac_page.dart';
import '../pos/filter/filter_raw_data_page.dart';

class BluetoothFilterSettingsPage extends StatefulWidget {
  const BluetoothFilterSettingsPage({super.key, required this.session});

  final Lw003V3DeviceSession session;

  @override
  State<BluetoothFilterSettingsPage> createState() =>
      _BluetoothFilterSettingsPageState();
}

class _BluetoothFilterSettingsPageState extends State<BluetoothFilterSettingsPage> {
  static String _rssiFilterTips(int rssi) =>
      '*The device will uplink valid ADV data with RSSI no less than ${rssi}dBm.';

  double _rssi = -127;
  int _relationshipIndex = 0;
  int _duplicateIndex = 0;
  int _phyIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    await runWithBleLoading(context, () async {
      final api = widget.session.protocol;
      final results = await Future.wait([
        api.readFilterRssi(),
        api.readFilterRelationship(),
        api.readFilterDuplicateData(),
        api.readFilterBleScanPhy(),
      ]);
      if (!mounted) return;
      setState(() {
        _rssi = Lw003V3ParamHelpers.byte0(results[0].data, defaultValue: -127).toDouble();
        _relationshipIndex =
            Lw003V3ParamHelpers.uint8(results[1].data).clamp(0, 6);
        _duplicateIndex = Lw003V3ParamHelpers.uint8(results[2].data)
            .clamp(0, Lw003V3OptionLists.duplicateDataFilters.length - 1);
        _phyIndex = Lw003V3ParamHelpers.uint8(results[3].data)
            .clamp(0, Lw003V3OptionLists.bleScanPhyTypes.length - 1);
      });
    });
  }

  Future<void> _saveCore() async {
    await runWithBleLoading(context, () async {
      final api = widget.session.protocol;
      final ok = (await Future.wait([
        api.writeFilterRssi([_rssi.round()]),
        api.writeFilterRelationship([_relationshipIndex]),
        api.writeFilterDuplicateData([_duplicateIndex]),
        api.writeFilterBleScanPhy([_phyIndex]),
      ])).every((r) => r);
      if (mounted) await saveWithToast(context, () async => ok);
    });
  }

  void _open(Widget page) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context) {
    return DetailScaffold(
      title: 'Bluetooth Filter Settings',
      showSave: true,
      onSave: _saveCore,
      body: ListView(
        padding: const EdgeInsets.all(10),
        children: [
          SettingsCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'RSSI Filter',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                        color: DeviceDetailTheme.textPrimary,
                      ),
                    ),
                    SizedBox(width: 15),
                    Text(
                      '(-127dBm~0dBm)',
                      style: TextStyle(
                        fontSize: 12,
                        color: Color(0xFFB3B3B3),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Slider(
                        value: _rssi,
                        min: -127,
                        max: 0,
                        divisions: 127,
                        onChanged: (v) => setState(() => _rssi = v),
                      ),
                    ),
                    SizedBox(
                      width: 70,
                      child: Text(
                        '${_rssi.round()}dBm',
                        textAlign: TextAlign.right,
                        style: const TextStyle(
                          fontSize: 15,
                          color: DeviceDetailTheme.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
                Text(
                  _rssiFilterTips(_rssi.round()),
                  style: const TextStyle(
                    fontSize: 12,
                    color: DeviceDetailTheme.textPrimary,
                  ),
                ),
              ],
            ),
          ),
          SettingsCard(
            child: SettingsLabelRow(
              label: 'Filter Relationship',
              child: BlueValueButton(
                text: Lw003V3OptionLists.filterRelationship[_relationshipIndex],
                onTap: () async {
                  final index = await showBottomPicker(
                    context: context,
                    options: Lw003V3OptionLists.filterRelationship,
                    selectedIndex: _relationshipIndex,
                  );
                  if (index != null) setState(() => _relationshipIndex = index);
                },
              ),
            ),
          ),
          SettingsCard(
            child: SettingsLabelRow(
              label: 'Duplicate Data Filter',
              child: BlueValueButton(
                text: Lw003V3OptionLists.duplicateDataFilters[_duplicateIndex],
                onTap: () async {
                  final index = await showBottomPicker(
                    context: context,
                    options: Lw003V3OptionLists.duplicateDataFilters,
                    selectedIndex: _duplicateIndex,
                  );
                  if (index != null) setState(() => _duplicateIndex = index);
                },
              ),
            ),
          ),
          SettingsCard(
            child: SettingsLabelRow(
              label: 'BLE Scan PHY',
              child: BlueValueButton(
                text: Lw003V3OptionLists.bleScanPhyTypes[_phyIndex],
                onTap: () async {
                  final index = await showBottomPicker(
                    context: context,
                    options: Lw003V3OptionLists.bleScanPhyTypes,
                    selectedIndex: _phyIndex,
                  );
                  if (index != null) setState(() => _phyIndex = index);
                },
              ),
            ),
          ),
          SettingsCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SettingsNavRow(
                  title: 'Filter by MAC',
                  onTap: () => _open(FilterMacPage(session: widget.session)),
                ),
                const SettingsDivider(),
                SettingsNavRow(
                  title: 'Filter by ADV Name',
                  onTap: () => _open(FilterAdvNamePage(session: widget.session)),
                ),
                const SettingsDivider(),
                SettingsNavRow(
                  title: 'Filter by Raw Data',
                  onTap: () => _open(FilterRawDataPage(session: widget.session)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
