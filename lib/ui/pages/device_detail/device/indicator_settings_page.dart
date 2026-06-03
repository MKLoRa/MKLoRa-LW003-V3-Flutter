import 'package:flutter/material.dart';

import '../../../../ble/lw003v3.dart';
import '../../../widgets/ble_loading_overlay.dart';
import '../../../widgets/device_detail/settings_widgets.dart';
import '../device_detail_utils.dart';

class IndicatorSettingsPage extends StatefulWidget {
  const IndicatorSettingsPage({super.key, required this.session});

  final Lw003V3DeviceSession session;

  @override
  State<IndicatorSettingsPage> createState() => _IndicatorSettingsPageState();
}

class _IndicatorSettingsPageState extends State<IndicatorSettingsPage> {
  var _lowPower = false;
  var _charging = false;
  var _bleBroadcast = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    await runWithBleLoading(context, () async {
      final result = await widget.session.protocol.readIndicatorStatus();
      if (!mounted) return;
      final value = Lw003V3ParamHelpers.uint8(result.data);
      setState(() {
        _lowPower = (value & 0x01) == 0x01;
        _charging = (value & 0x02) == 0x02;
        _bleBroadcast = (value & 0x04) == 0x04;
      });
    });
  }

  Future<void> _save() async {
    await runWithBleLoading(context, () async {
      final ok = await widget.session.protocol.writeIndicatorStatus([
        Lw003V3DataCodec.encodeLw003Indicator(
          lowPower: _lowPower,
          charging: _charging,
          bleBroadcast: _bleBroadcast,
        ),
      ]);
      if (mounted) await saveWithToast(context, () async => ok);
    });
  }

  @override
  Widget build(BuildContext context) {
    return DetailScaffold(
      title: 'Indicator Settings',
      showSave: true,
      onSave: _save,
      body: ListView(
        padding: const EdgeInsets.all(10),
        children: [
          SettingsCard(
            child: Column(
              children: [
                SettingsSwitchRow(
                  label: 'Low Power',
                  value: _lowPower,
                  onChanged: (v) => setState(() => _lowPower = v),
                ),
                const SizedBox(height: 12),
                SettingsSwitchRow(
                  label: 'Charging',
                  value: _charging,
                  onChanged: (v) => setState(() => _charging = v),
                ),
                const SizedBox(height: 12),
                SettingsSwitchRow(
                  label: 'Bluetooth Broadcast',
                  value: _bleBroadcast,
                  onChanged: (v) => setState(() => _bleBroadcast = v),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
