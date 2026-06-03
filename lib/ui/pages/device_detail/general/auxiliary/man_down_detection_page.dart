import 'package:flutter/material.dart';

import '../../../../../../ble/lw004pb_device_session.dart';
import '../../../../../../ble/lw004pb_option_lists.dart';
import '../../../../../../ble/lw004pb_param_helpers.dart';
import '../../../../../../ble/lw004pb_protocol_named_api.dart';
import '../../../../../../ui/widgets/ble_loading_overlay.dart';
import '../../../../../../ui/widgets/device_detail/bottom_picker_dialog.dart';
import '../../../../../../ui/widgets/device_detail/settings_widgets.dart';
import '../../device_detail_utils.dart';

class ManDownDetectionPage extends StatefulWidget {
  const ManDownDetectionPage({super.key, required this.session});
  final Lw004PbDeviceSession session;

  @override
  State<ManDownDetectionPage> createState() => _ManDownDetectionPageState();
}

class _ManDownDetectionPageState extends State<ManDownDetectionPage> {
  bool _detection = false;
  bool _notifyStart = false;
  bool _notifyEnd = false;
  int _strategyIndex = 0;
  final _timeout = TextEditingController();
  final _reportInterval = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    await runWithBleLoading(context, () async {
      final api = widget.session.protocol;
      final results = await Future.wait([
        api.readManDownDetectionEnable(),
        api.readManDownDetectionTimeout(),
        api.readManDownPosStrategy(),
        api.readManDownReportInterval(),
        api.readManDownStartEventNotifyEnable(),
        api.readManDownEndEventNotifyEnable(),
      ]);
      if (!mounted) return;
      _detection = Lw004PbParamHelpers.uint8(results[0].data) == 1;
      _timeout.text = Lw004PbParamHelpers.uint8(results[1].data).toString();
      _strategyIndex =
          Lw004PbParamHelpers.uint8(results[2].data).clamp(0, Lw004PbOptionLists.posStrategy3.length - 1);
      _reportInterval.text = Lw004PbParamHelpers.uint16(results[3].data).toString();
      _notifyStart = Lw004PbParamHelpers.uint8(results[4].data) == 1;
      _notifyEnd = Lw004PbParamHelpers.uint8(results[5].data) == 1;
      setState(() {});
    });
  }

  bool _validate() {
    final timeout = int.tryParse(_timeout.text.trim());
    if (timeout == null || timeout < 1 || timeout > 120) return false;
    final interval = int.tryParse(_reportInterval.text.trim());
    return interval != null && interval >= 10 && interval <= 600;
  }

  Future<void> _save() async {
    if (!_validate()) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Para error!')),
        );
      }
      return;
    }
    final timeout = int.parse(_timeout.text.trim());
    final interval = int.parse(_reportInterval.text.trim());
    await runWithBleLoading(context, () async {
      final api = widget.session.protocol;
      final okTimeout = await api.writeManDownDetectionTimeout([timeout]);
      final okInterval = await api.writeManDownReportInterval(Lw004PbParamHelpers.uint16Bytes(interval));
      final okStrategy = await api.writeManDownPosStrategy([_strategyIndex]);
      final okStart = await api.writeManDownStartEventNotifyEnable([_notifyStart ? 1 : 0]);
      final okEnd = await api.writeManDownEndEventNotifyEnable([_notifyEnd ? 1 : 0]);
      final okEnable = await api.writeManDownDetectionEnable([_detection ? 1 : 0]);
      if (mounted) {
        await saveWithToast(
          context,
          () async => okTimeout && okInterval && okStrategy && okStart && okEnd && okEnable,
        );
      }
    });
  }

  Future<void> _pickStrategy() async {
    final index = await showBottomPicker(
      context: context,
      options: Lw004PbOptionLists.posStrategy3,
      selectedIndex: _strategyIndex,
    );
    if (index != null) setState(() => _strategyIndex = index);
  }

  @override
  void dispose() {
    _timeout.dispose();
    _reportInterval.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DetailScaffold(
      title: 'Man Down Detection',
      showSave: true,
      onSave: _save,
      body: ListView(
        padding: const EdgeInsets.all(10),
        children: [
          SettingsCard(
            child: Column(
              children: [
                SettingsSwitchRow(
                  label: 'Man Down Detection',
                  value: _detection,
                  onChanged: (v) => setState(() => _detection = v),
                ),
                SettingsLabelRow(
                  label: 'Detection Timeout',
                  child: SettingsTextField(
                    controller: _timeout,
                    hint: '1~120',
                    suffix: 'Mins',
                  ),
                ),
                const SettingsDivider(),
                SettingsLabelRow(
                  label: 'Positioning Strategy',
                  child: BlueValueButton(
                    text: Lw004PbOptionLists.posStrategy3[_strategyIndex],
                    onTap: _pickStrategy,
                  ),
                ),
                SettingsLabelRow(
                  label: 'Report Interval',
                  child: SettingsTextField(
                    controller: _reportInterval,
                    hint: '10~600',
                    suffix: 's',
                  ),
                ),
              ],
            ),
          ),
          SettingsCard(
            child: Column(
              children: [
                SettingsSwitchRow(
                  label: 'Notify Event On Man Down Start',
                  value: _notifyStart,
                  onChanged: (v) => setState(() => _notifyStart = v),
                ),
                SettingsSwitchRow(
                  label: 'Notify Event On Man Down End',
                  value: _notifyEnd,
                  onChanged: (v) => setState(() => _notifyEnd = v),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
