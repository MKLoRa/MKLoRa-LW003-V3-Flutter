import 'package:flutter/material.dart';

import '../../../../../ble/lw003v3.dart';
import '../../../../../ui/widgets/ble_loading_overlay.dart';
import '../../../../../ui/widgets/device_detail/bottom_picker_dialog.dart';
import '../../../../../ui/widgets/device_detail/settings_widgets.dart';
import '../device_detail_utils.dart';
import '../pos/filter/filter_adv_name_page.dart';
import '../pos/filter/filter_bxp_ibeacon_page.dart';
import '../pos/filter/filter_ibeacon_page.dart';
import '../pos/filter/filter_mac_page.dart';
import '../pos/filter/filter_other_page.dart';
import '../pos/filter/filter_raw_data_page.dart';
import '../pos/filter/filter_tlm_page.dart';
import '../pos/filter/filter_uid_page.dart';
import '../pos/filter/filter_url_page.dart';

class BluetoothFilterSettingsPage extends StatefulWidget {
  const BluetoothFilterSettingsPage({super.key, required this.session});

  final Lw003V3DeviceSession session;

  @override
  State<BluetoothFilterSettingsPage> createState() =>
      _BluetoothFilterSettingsPageState();
}

class _BluetoothFilterSettingsPageState extends State<BluetoothFilterSettingsPage> {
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
                const Text(
                  'RSSI Filter',
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
                ),
                Slider(
                  value: _rssi,
                  min: -127,
                  max: -20,
                  divisions: 107,
                  label: '${_rssi.round()} dBm',
                  onChanged: (v) => setState(() => _rssi = v),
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
            child: SettingsNavRow(
              title: 'MAC Address Filter',
              onTap: () => _open(FilterMacPage(session: widget.session)),
            ),
          ),
          SettingsCard(
            child: SettingsNavRow(
              title: 'ADV Name Filter',
              onTap: () => _open(FilterAdvNamePage(session: widget.session)),
            ),
          ),
          SettingsCard(
            child: SettingsNavRow(
              title: 'Raw Data Filter',
              onTap: () => _open(FilterRawDataPage(session: widget.session)),
            ),
          ),
          SettingsCard(
            child: SettingsNavRow(
              title: 'iBeacon Filter',
              onTap: () => _open(FilterIbeaconPage(session: widget.session)),
            ),
          ),
          SettingsCard(
            child: SettingsNavRow(
              title: 'BXP iBeacon Filter',
              onTap: () => _open(FilterBxpIbeaconPage(session: widget.session)),
            ),
          ),
          SettingsCard(
            child: SettingsNavRow(
              title: 'Eddystone UID Filter',
              onTap: () => _open(FilterUidPage(session: widget.session)),
            ),
          ),
          SettingsCard(
            child: SettingsNavRow(
              title: 'Eddystone URL Filter',
              onTap: () => _open(FilterUrlPage(session: widget.session)),
            ),
          ),
          SettingsCard(
            child: SettingsNavRow(
              title: 'Eddystone TLM Filter',
              onTap: () => _open(FilterTlmPage(session: widget.session)),
            ),
          ),
          SettingsCard(
            child: SettingsNavRow(
              title: 'Unknown Filter',
              onTap: () => _open(FilterOtherPage(session: widget.session)),
            ),
          ),
        ],
      ),
    );
  }
}
