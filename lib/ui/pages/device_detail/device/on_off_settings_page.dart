import 'package:flutter/material.dart';

import '../../../../../ble/lw003v3_device_session.dart';
import '../../../../../ble/lw003v3_option_lists.dart';
import '../../../../../ble/lw003v3_param_helpers.dart';
import '../../../../../ble/lw003v3_protocol_named_api.dart';
import '../../../../../ui/widgets/ble_loading_overlay.dart';
import '../../../../../ui/widgets/device_detail/bottom_picker_dialog.dart';
import '../../../../../ui/widgets/device_detail/settings_widgets.dart';
import '../device_detail_utils.dart';

class OnOffSettingsPage extends StatefulWidget {
  const OnOffSettingsPage({super.key, required this.session});
  final Lw003V3DeviceSession session;

  @override
  State<OnOffSettingsPage> createState() => _OnOffSettingsPageState();
}

class _OnOffSettingsPageState extends State<OnOffSettingsPage> {
  static const _defaultModeTips =
      '*Default Operating mode after the device is repowered';

  bool _shutdownPayload = false;
  bool _offByButton = false;
  int _defaultModeIndex = 2;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    await runWithBleLoading(context, () async {
      final api = widget.session.protocol;
      final results = await Future.wait([
        api.readOffByButton(),
        api.readShutdownPayloadEnable(),
        api.readDefaultMode(),
      ]);
      if (!mounted) return;
      setState(() {
        _offByButton = Lw003V3ParamHelpers.uint8(results[0].data) == 1;
        _shutdownPayload = Lw003V3ParamHelpers.uint8(results[1].data) == 1;
        _defaultModeIndex = Lw003V3ParamHelpers
            .uint8(results[2].data)
            .clamp(0, Lw003V3OptionLists.defaultOperatingModes.length - 1);
      });
    });
  }

  Future<void> _save() async {
    await runWithBleLoading(context, () async {
      final api = widget.session.protocol;
      final ok = (await Future.wait([
        api.writeOffByButton([_offByButton ? 1 : 0]),
        api.writeShutdownPayloadEnable([_shutdownPayload ? 1 : 0]),
        api.writeDefaultMode([_defaultModeIndex]),
      ])).every((r) => r);
      if (mounted) await saveWithToast(context, () async => ok);
    });
  }

  Future<void> _pickDefaultMode() async {
    final index = await showBottomPicker(
      context: context,
      options: Lw003V3OptionLists.defaultOperatingModes,
      selectedIndex: _defaultModeIndex,
    );
    if (index != null) setState(() => _defaultModeIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    return DetailScaffold(
      title: 'ON/OFF Settings',
      showSave: true,
      onSave: _save,
      body: ListView(
        padding: const EdgeInsets.all(10),
        children: [
          SettingsCard(
            margin: EdgeInsets.zero,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SettingsSwitchRow(
                  label: 'OFF By Button',
                  value: _offByButton,
                  onChanged: (v) => setState(() => _offByButton = v),
                ),
                const SettingsDivider(),
                SettingsSwitchRow(
                  label: 'Shut-Down Payload',
                  value: _shutdownPayload,
                  onChanged: (v) => setState(() => _shutdownPayload = v),
                ),
                const SettingsDivider(),
                SettingsLabelRow(
                  label: 'Default Mode',
                  child: BlueValueButton(
                    text: Lw003V3OptionLists.defaultOperatingModes[_defaultModeIndex],
                    onTap: _pickDefaultMode,
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  _defaultModeTips,
                  style: TextStyle(
                    fontSize: 12,
                    color: Color(0xFF333333),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
