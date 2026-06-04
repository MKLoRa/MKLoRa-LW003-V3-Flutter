import 'package:flutter/material.dart';

import '../../../../../../ble/lw003v3.dart';
import '../../../../../../ui/widgets/ble_loading_overlay.dart';
import '../../../../../../ui/widgets/device_detail/settings_widgets.dart';
import '../../device_detail_utils.dart';

/// BXP-Button filter (native FilterBXPButtonActivity).
class FilterBxpButtonPage extends StatefulWidget {
  const FilterBxpButtonPage({super.key, required this.session});
  final Lw003V3DeviceSession session;

  @override
  State<FilterBxpButtonPage> createState() => _FilterBxpButtonPageState();
}

class _FilterBxpButtonPageState extends State<FilterBxpButtonPage> {
  bool _enable = false;
  bool _singlePress = false;
  bool _doublePress = false;
  bool _longPress = false;
  bool _abnormalInactivity = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    await runWithBleLoading(context, () async {
      final api = widget.session.protocol;
      final results = await Future.wait([
        api.readFilterBxpButtonEnable(),
        api.readFilterBxpButtonRules(),
      ]);
      if (!mounted) return;
      _enable = Lw003V3ParamHelpers.uint8(results[0].data) == 1;
      final rules = Lw003V3ParamHelpers.uint8(results[1].data);
      _singlePress = (rules & 0x01) != 0;
      _doublePress = (rules & 0x02) != 0;
      _longPress = (rules & 0x04) != 0;
      _abnormalInactivity = (rules & 0x08) != 0;
      setState(() {});
    });
  }

  int _encodeRules() {
    var rules = 0;
    if (_singlePress) rules |= 0x01;
    if (_doublePress) rules |= 0x02;
    if (_longPress) rules |= 0x04;
    if (_abnormalInactivity) rules |= 0x08;
    return rules;
  }

  Future<void> _save() async {
    await runWithBleLoading(context, () async {
      final api = widget.session.protocol;
      final ok = (await Future.wait([
        api.writeFilterBxpButtonRules([_encodeRules()]),
        api.writeFilterBxpButtonEnable([_enable ? 1 : 0]),
      ])).every((r) => r);
      if (mounted) await saveWithToast(context, () async => ok);
    });
  }

  @override
  Widget build(BuildContext context) {
    return DetailScaffold(
      title: 'BXP-Button Filter',
      showSave: true,
      onSave: _save,
      body: ListView(
        padding: const EdgeInsets.all(10),
        children: [
          SettingsCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SettingsSwitchRow(
                  label: 'BXP-Button',
                  value: _enable,
                  onChanged: (v) => setState(() => _enable = v),
                ),
                const SettingsDivider(),
                const Padding(
                  padding: EdgeInsets.only(top: 8, bottom: 4),
                  child: Text(
                    'Alarm Filter',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                  ),
                ),
                SettingsSwitchRow(
                  label: 'Single Press',
                  value: _singlePress,
                  onChanged: (v) => setState(() => _singlePress = v),
                ),
                const SettingsDivider(),
                SettingsSwitchRow(
                  label: 'Double Press',
                  value: _doublePress,
                  onChanged: (v) => setState(() => _doublePress = v),
                ),
                const SettingsDivider(),
                SettingsSwitchRow(
                  label: 'Long Press',
                  value: _longPress,
                  onChanged: (v) => setState(() => _longPress = v),
                ),
                const SettingsDivider(),
                SettingsSwitchRow(
                  label: 'Abnormal Inactivity',
                  value: _abnormalInactivity,
                  onChanged: (v) => setState(() => _abnormalInactivity = v),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
