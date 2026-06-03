import 'package:flutter/material.dart';

import '../../../../../ble/lw004pb.dart';
import '../../../../../ui/theme/device_detail_theme.dart';
import '../../../../../ui/widgets/ble_loading_overlay.dart';
import '../../../../../ui/widgets/device_detail/settings_widgets.dart';
import '../lora/lora_app_setting_page.dart';
import '../lora/lora_conn_setting_page.dart';
import '../pos/pos_ble_fix_page.dart';
import '../pos/pos_gps_l76c_fix_page.dart';

class LoRaTab extends StatefulWidget {
  const LoRaTab({super.key, required this.session});

  final Lw004PbDeviceSession session;

  @override
  State<LoRaTab> createState() => LoRaTabState();
}

class LoRaTabState extends State<LoRaTab> {
  String _status = '-';
  String _summary = '-';

  Future<void> load({bool showOverlay = true}) async {
    if (!widget.session.client.isConnected) return;
    await runWithBleLoading(
      context,
      () async {
        final api = widget.session.protocol;
        final region = await api.readLoraRegion();
        final mode = await api.readLoraMode();
        final status = await api.readLoraNetworkStatus();
        if (!mounted) return;
        setState(() {
          _status = Lw004PbParamHelpers.uint8(status.data) == 1 ? 'Connected' : 'Connecting';
          final regionIndex = Lw004PbParamHelpers.uint8(region.data);
          final modeIndex = Lw004PbParamHelpers.uint8(mode.data) - 1;
          final regionLabel = regionIndex >= 0 && regionIndex < Lw004PbOptionLists.loraRegions.length
              ? Lw004PbOptionLists.loraRegions[regionIndex]
              : 'EU868';
          final modeLabel = modeIndex >= 0 && modeIndex < Lw004PbOptionLists.loraUploadMode.length
              ? Lw004PbOptionLists.loraUploadMode[modeIndex]
              : 'OTAA';
          _summary = '$modeLabel/$regionLabel/ClassA';
        });
      },
      showOverlay: showOverlay,
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(10),
      children: [
        SettingsCard(
          margin: EdgeInsets.zero,
          child: SettingsLabelRow(
            label: 'LoRaWAN Status',
            child: Text(
              _status,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: DeviceDetailTheme.textPrimary,
              ),
            ),
          ),
        ),
        const SettingsDivider(),
        SettingsCard(
          child: SettingsNavRow(
            title: 'Connection Settings',
            trailing: _summary,
            onTap: () async {
              await Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => LoRaConnSettingPage(session: widget.session),
                ),
              );
              if (mounted && widget.session.client.isConnected) await load();
            },
          ),
        ),
        SettingsCard(
          child: SettingsNavRow(
            title: 'Application Settings',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => LoRaAppSettingPage(session: widget.session),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class PositionTab extends StatefulWidget {
  const PositionTab({super.key, required this.session});

  final Lw004PbDeviceSession session;

  @override
  State<PositionTab> createState() => PositionTabState();
}

class PositionTabState extends State<PositionTab> {
  Future<void> load({bool showOverlay = true}) async {}

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(10),
      children: [
        SettingsCard(
          child: SettingsNavRow(
            title: 'Bluetooth Fix',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => PosBleFixPage(session: widget.session),
              ),
            ),
          ),
        ),
        SettingsCard(
          child: SettingsNavRow(
            title: 'GPS Fix',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => PosGpsL76CFixPage(session: widget.session),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
