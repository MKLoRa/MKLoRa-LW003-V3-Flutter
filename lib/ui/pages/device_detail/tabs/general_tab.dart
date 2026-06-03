import 'package:flutter/material.dart';

import '../../../../../ble/lw003v3.dart';
import '../../../../../ui/widgets/ble_loading_overlay.dart';
import '../../../../../ui/widgets/device_detail/settings_widgets.dart';
import '../general/ble_settings_page.dart';
import '../device/on_off_settings_page.dart';
import '../general/th_settings_page.dart';

class GeneralTab extends StatefulWidget {
  const GeneralTab({super.key, required this.session, required this.onSaveReady});

  final Lw003V3DeviceSession session;
  final void Function(Future<bool> Function() save) onSaveReady;

  @override
  State<GeneralTab> createState() => GeneralTabState();
}

class GeneralTabState extends State<GeneralTab> {
  bool _continuityTransfer = false;

  @override
  void initState() {
    super.initState();
    widget.onSaveReady(_save);
  }

  Future<void> load({bool showOverlay = true}) async {
    await runWithBleLoading(
      context,
      () async {
        final result = await widget.session.protocol.readContinuityTransferEnable();
        if (!mounted) return;
        setState(() {
          _continuityTransfer = Lw003V3ParamHelpers.uint8(result.data) == 1;
        });
      },
      showOverlay: showOverlay,
    );
  }

  Future<bool> _save() async {
    return widget.session.protocol
        .writeContinuityTransferEnable([_continuityTransfer ? 1 : 0]);
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(10),
      children: [
        SettingsCard(
          child: SettingsNavRow(
            title: 'BLE Settings',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => BleSettingsPage(session: widget.session),
              ),
            ),
          ),
        ),
        SettingsCard(
          child: SettingsNavRow(
            title: 'T&H Settings',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => ThSettingsPage(session: widget.session),
              ),
            ),
          ),
        ),
        SettingsCard(
          child: SettingsNavRow(
            title: 'On/Off Settings',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => OnOffSettingsPage(session: widget.session),
              ),
            ),
          ),
        ),
        SettingsCard(
          child: SettingsSwitchRow(
            label: 'Continuity Transfer Function',
            value: _continuityTransfer,
            onChanged: (v) => setState(() => _continuityTransfer = v),
          ),
        ),
      ],
    );
  }
}
