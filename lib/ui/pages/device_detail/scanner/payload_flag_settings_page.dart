import 'package:flutter/material.dart';

import '../../../../ble/lw003v3.dart';
import '../../../widgets/ble_loading_overlay.dart';
import '../../../widgets/device_detail/settings_widgets.dart';
import '../device_detail_utils.dart';

class PayloadFlagSettingsPage extends StatefulWidget {
  const PayloadFlagSettingsPage({super.key, required this.session, required this.def});

  final Lw003V3DeviceSession session;
  final Lw003V3PayloadContentDef def;

  @override
  State<PayloadFlagSettingsPage> createState() => _PayloadFlagSettingsPageState();
}

class _PayloadFlagSettingsPageState extends State<PayloadFlagSettingsPage> {
  final _selected = <int, bool>{};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    await runWithBleLoading(context, () async {
      final result = await widget.session.protocol.readPayloadParam(widget.def.key);
      if (!mounted) return;
      final flag = Lw003V3DataCodec.decodePayloadFlag(result.data);
      setState(() {
        for (final option in widget.def.options) {
          _selected[option.mask] = (flag & option.mask) == option.mask;
        }
      });
    });
  }

  int _buildFlag() {
    var flag = 0;
    for (final entry in _selected.entries) {
      if (entry.value) {
        flag |= entry.key;
      }
    }
    return flag;
  }

  Future<void> _save() async {
    await runWithBleLoading(context, () async {
      final ok = await widget.session.protocol.writePayloadParam(
        widget.def.key,
        Lw003V3DataCodec.encodePayloadFlag(_buildFlag(), widget.def.byteCount),
      );
      if (mounted) await saveWithToast(context, () async => ok);
    });
  }

  @override
  Widget build(BuildContext context) {
    return DetailScaffold(
      title: widget.def.title,
      showSave: true,
      onSave: _save,
      body: ListView(
        padding: const EdgeInsets.all(10),
        children: [
          SettingsCard(
            child: Column(
              children: [
                for (final option in widget.def.options) ...[
                  SettingsSwitchRow(
                    label: option.label,
                    value: _selected[option.mask] ?? false,
                    onChanged: (v) => setState(() => _selected[option.mask] = v),
                  ),
                  if (option != widget.def.options.last) const SizedBox(height: 12),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
