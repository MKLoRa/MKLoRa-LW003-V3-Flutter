import 'package:flutter/material.dart';

import '../../../../../ble/lw003v3.dart';
import '../../../../../ui/widgets/ble_loading_overlay.dart';
import '../../../../../ui/widgets/device_detail/settings_widgets.dart';
import '../device_detail_utils.dart';

class ThSettingsPage extends StatefulWidget {
  const ThSettingsPage({super.key, required this.session});

  final Lw003V3DeviceSession session;

  @override
  State<ThSettingsPage> createState() => _ThSettingsPageState();
}

class _ThSettingsPageState extends State<ThSettingsPage> {
  bool _enabled = true;
  final _intervalController = TextEditingController(text: '1');

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    await runWithBleLoading(context, () async {
      final api = widget.session.protocol;
      final enable = await api.readThSampleEnable();
      final rate = await api.readThSampleRate();
      if (!mounted) return;
      setState(() {
        _enabled = Lw003V3ParamHelpers.uint8(enable.data) == 1;
        _intervalController.text = Lw003V3ParamHelpers.uint8(rate.data).toString();
      });
    });
  }

  Future<void> _save() async {
    final interval = int.tryParse(_intervalController.text.trim());
    if (interval == null || interval < 1 || interval > 10) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Sampling interval must be 1~10')),
        );
      }
      return;
    }
    await runWithBleLoading(context, () async {
      final api = widget.session.protocol;
      final ok = (await Future.wait([
        api.writeThSampleEnable([_enabled ? 1 : 0]),
        api.writeThSampleRate([interval]),
      ])).every((r) => r);
      if (mounted) await saveWithToast(context, () async => ok);
    });
  }

  @override
  void dispose() {
    _intervalController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DetailScaffold(
      title: 'T&H Settings',
      showSave: true,
      onSave: _save,
      body: ListView(
        padding: const EdgeInsets.all(10),
        children: [
          SettingsCard(
            child: SettingsSwitchRow(
              label: 'T&H Sampling',
              value: _enabled,
              onChanged: (v) => setState(() => _enabled = v),
            ),
          ),
          SettingsCard(
            child: SettingsLabelRow(
              label: 'Sampling Interval',
              child: SettingsTextField(
                controller: _intervalController,
                hint: '1~10',
                maxLength: 2,
                suffix: 'Min',
              ),
            ),
          ),
        ],
      ),
    );
  }
}
