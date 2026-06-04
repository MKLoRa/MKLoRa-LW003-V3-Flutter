import 'package:flutter/material.dart';

import '../../../theme/device_detail_theme.dart';
import '../../../../../ble/lw003v3.dart';
import '../../../../../ui/widgets/ble_loading_overlay.dart';
import '../../../../../ui/widgets/common_confirm_dialog.dart';
import '../../../../../ui/widgets/device_detail/bottom_picker_dialog.dart';
import '../../../../../ui/widgets/device_detail/settings_widgets.dart';
import '../../../../../viewmodels/ble_scan_view_model.dart';
import '../device/export_data_page.dart';
import '../device/indicator_settings_page.dart';
import '../device/system_info_page.dart';

class DeviceTab extends StatefulWidget {
  const DeviceTab({super.key, required this.session, required this.onSaveReady});

  final Lw003V3DeviceSession session;
  final void Function(Future<bool> Function() save) onSaveReady;

  @override
  State<DeviceTab> createState() => DeviceTabState();
}

class DeviceTabState extends State<DeviceTab> {
  static String _lowPowerPromptTips(String percent) =>
      '*When the battery is less than or equal to $percent, the red LED will flash once every 30 seconds.';

  int _timeZoneIndex = 24;
  bool _lowPowerPayload = true;
  int _lowPowerPercentIndex = 0;

  @override
  void initState() {
    super.initState();
    widget.onSaveReady(_save);
  }

  Future<void> reload({bool showOverlay = true}) async {
    await runWithBleLoading(
      context,
      () async {
        final api = widget.session.protocol;
        final timeZone = await api.readTimeZone();
        final payload = await api.readLowPowerPayloadEnable();
        final lowPowerPercent = await api.readLowPowerPercent();
        if (!mounted) return;
        setState(() {
          _timeZoneIndex = Lw003V3ParamHelpers.timeZoneIndexFromBytes(timeZone.data);
          _lowPowerPayload = Lw003V3ParamHelpers.uint8(payload.data) == 1;
          _lowPowerPercentIndex =
              Lw003V3ParamHelpers.uint8(lowPowerPercent.data).clamp(0, 4);
        });
      },
      showOverlay: showOverlay,
    );
  }

  Future<bool> _save() async {
    final api = widget.session.protocol;
    final results = await Future.wait([
      api.writeTimeZone(Lw003V3ParamHelpers.timeZoneBytesFromIndex(_timeZoneIndex)),
      api.writeLowPowerPayloadEnable([_lowPowerPayload ? 1 : 0]),
      api.writeLowPowerPercent([_lowPowerPercentIndex]),
    ]);
    return results.every((r) => r);
  }

  Future<void> _pickLowPowerPrompt() async {
    final index = await showBottomPicker(
      context: context,
      options: Lw003V3OptionLists.lowPowerPercents,
      selectedIndex: _lowPowerPercentIndex,
    );
    if (index != null) setState(() => _lowPowerPercentIndex = index);
  }

  Future<void> _pickTimeZone() async {
    final zones = Lw003V3OptionLists.timeZones();
    final index = await showBottomPicker(
      context: context,
      options: zones,
      selectedIndex: _timeZoneIndex,
    );
    if (index != null) setState(() => _timeZoneIndex = index);
  }

  Future<void> _factoryReset() async {
    final ok = await showCommonConfirmDialog(
      context: context,
      title: 'Factory Reset!',
      message: 'After factory reset,all the data will be reseted to the factory values.',
      confirmText: 'OK',
      actionColor: BleScanViewModel.titleBarColor,
    );
    if (!ok || !mounted) return;
    await runWithBleLoading(context, () => widget.session.protocol.writeResetEmpty());
  }

  Future<void> _powerOff() async {
    final ok = await showCommonConfirmDialog(
      context: context,
      title: 'Warning!',
      message:
          'Are you sure to turn off the device? Please make sure the device has a button to turn on!',
      confirmText: 'OK',
      actionColor: BleScanViewModel.titleBarColor,
    );
    if (!ok || !mounted) return;
    await runWithBleLoading(
      context,
      () => widget.session.protocol.writeCloseEmpty(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final zones = Lw003V3OptionLists.timeZones();
    final lowPowerPercent = Lw003V3OptionLists.lowPowerPercents[_lowPowerPercentIndex];
    return ListView(
      padding: const EdgeInsets.all(10),
      children: [
        SettingsCard(
          child: SettingsNavRow(
            title: 'Local Data Sync',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => ExportDataPage(session: widget.session),
              ),
            ),
          ),
        ),
        SettingsCard(
          child: SettingsNavRow(
            title: 'Indicator Settings',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => IndicatorSettingsPage(session: widget.session),
              ),
            ),
          ),
        ),
        SettingsCard(
          child: SettingsLabelRow(
            label: 'Current Time Zone',
            child: BlueValueButton(
              text: zones[_timeZoneIndex.clamp(0, zones.length - 1)],
              onTap: _pickTimeZone,
            ),
          ),
        ),
        SettingsCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SettingsSwitchRow(
                label: 'Low Power Payload',
                value: _lowPowerPayload,
                onChanged: (v) => setState(() => _lowPowerPayload = v),
              ),
              const SettingsDivider(),
              SettingsLabelRow(
                label: 'Low Power Prompt',
                child: BlueValueButton(
                  text: lowPowerPercent,
                  onTap: _pickLowPowerPrompt,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                _lowPowerPromptTips(lowPowerPercent),
                style: const TextStyle(
                  fontSize: 12,
                  color: Color(0xFF333333),
                ),
              ),
            ],
          ),
        ),
        SettingsCard(
          child: SettingsNavRow(
            title: 'Device Information',
            onTap: () async {
              final result = await Navigator.of(context).push<SystemInfoDfuResult>(
                MaterialPageRoute(
                  builder: (_) => SystemInfoPage(session: widget.session),
                ),
              );
              if (!context.mounted) return;
              if (result == SystemInfoDfuResult.success ||
                  result == SystemInfoDfuResult.failed) {
                Navigator.of(context).pop(true);
              }
            },
          ),
        ),
        SettingsCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SettingsNavRow(
                title: 'Factory Reset',
                onTap: _factoryReset,
              ),
              const SettingsDivider(),
              InkWell(
                onTap: _powerOff,
                child: Padding(
                  padding: const EdgeInsets.only(top: 10, bottom: 4),
                  child: Row(
                    children: [
                      const Text(
                        'Power Off',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: DeviceDetailTheme.textPrimary,
                        ),
                      ),
                      const Spacer(),
                      const Icon(
                        Icons.power_settings_new,
                        color: DeviceDetailTheme.textSecondary,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
