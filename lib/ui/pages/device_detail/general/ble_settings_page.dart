import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:lw003v3_flutter/ble/lw003v3_device_session.dart';
import 'package:lw003v3_flutter/ble/lw003v3_option_lists.dart';
import 'package:lw003v3_flutter/ble/lw003v3_param_helpers.dart';
import 'package:lw003v3_flutter/ble/lw003v3_protocol_named_api.dart';
import 'package:lw003v3_flutter/ui/widgets/ble_change_password_dialog.dart';
import 'package:lw003v3_flutter/ui/widgets/ble_loading_overlay.dart';
import 'package:lw003v3_flutter/ui/widgets/device_detail/settings_widgets.dart';

import '../device_detail_utils.dart';

class BleSettingsPage extends StatefulWidget {
  const BleSettingsPage({super.key, required this.session});
  final Lw003V3DeviceSession session;

  @override
  State<BleSettingsPage> createState() => _BleSettingsPageState();
}

class _BleSettingsPageState extends State<BleSettingsPage> {
  final _advName = TextEditingController();
  final _interval = TextEditingController();
  final _timeout = TextEditingController();
  bool _eventNotify = false;
  bool _passwordVerify = false;
  bool _passwordVerifyOnDevice = false;
  int _txPowerIndex = 6;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    await runWithBleLoading(context, () async {
      final api = widget.session.protocol;
      final results = await Future.wait([
        api.readAdvName(),
        api.readAdvInterval(),
        api.readAdvTxPower(),
        api.readAdvTimeout(),
        api.readBleEventNotifyEnable(),
        api.readPasswordVerifyEnable(),
      ]);
      if (!mounted) return;
      _advName.text = Lw003V3ParamHelpers.bytesToString(results[0].data);
      _interval.text = Lw003V3ParamHelpers.uint8(results[1].data).toString();
      final txPower = Lw003V3ParamHelpers.byte0(results[2].data);
      _txPowerIndex = Lw003V3OptionLists.txPowerLevels.indexOf(txPower);
      if (_txPowerIndex < 0) _txPowerIndex = 6;
      _timeout.text = Lw003V3ParamHelpers.uint8(results[3].data).toString();
      _eventNotify = Lw003V3ParamHelpers.uint8(results[4].data) == 1;
      _passwordVerify = Lw003V3ParamHelpers.uint8(results[5].data) == 1;
      _passwordVerifyOnDevice = _passwordVerify;
      setState(() {});
    });
  }

  bool _validate() {
    final interval = int.tryParse(_interval.text.trim());
    if (interval == null || interval < 1 || interval > 100) return false;
    final timeout = int.tryParse(_timeout.text.trim());
    return timeout != null && timeout >= 1 && timeout <= 60;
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
    await runWithBleLoading(context, () async {
      final api = widget.session.protocol;
      final interval = int.parse(_interval.text.trim());
      final ok = (await Future.wait([
        api.writeAdvName(utf8.encode(_advName.text)),
        api.writeAdvInterval([interval]),
        api.writeAdvTxPower([Lw003V3OptionLists.txPowerLevels[_txPowerIndex]]),
        api.writeAdvTimeout([int.parse(_timeout.text.trim())]),
        api.writeBleEventNotifyEnable([_eventNotify ? 1 : 0]),
        api.writePasswordVerifyEnable([_passwordVerify ? 1 : 0]),
      ])).every((r) => r);
      if (mounted) await saveWithToast(context, () async => ok);
    });
  }

  Future<void> _changePassword() async {
    if (!_passwordVerifyOnDevice && !_passwordVerify) {
      return;
    }
    final password = await showBleChangePasswordDialog(context: context);
    if (password == null || !mounted) return;
    await runWithBleLoading(context, () async {
      final ok = await widget.session.protocol.changePassword(utf8.encode(password));
      if (mounted) await saveWithToast(context, () async => ok);
    });
  }

  @override
  void dispose() {
    _advName.dispose();
    _interval.dispose();
    _timeout.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DetailScaffold(
      title: 'BLE Settings',
      showSave: true,
      onSave: _save,
      body: ListView(
        padding: const EdgeInsets.all(10),
        children: [
          SettingsCard(
            child: SettingsLabelRow(
              label: 'ADV Name',
              child: Expanded(
                child: TextField(
                  controller: _advName,
                  maxLength: 16,
                  inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[ -~]'))],
                  decoration: const InputDecoration(
                    counterText: '',
                    border: UnderlineInputBorder(),
                    isDense: true,
                  ),
                ),
              ),
            ),
          ),
          SettingsCard(
            child: SettingsLabelRow(
              label: 'ADV Interval',
              child: SettingsTextField(controller: _interval, hint: '1~100', suffix: '100ms'),
            ),
          ),
          SettingsCard(
            child: SettingsLabelRow(
              label: 'Broadcast Timeout',
              child: SettingsTextField(controller: _timeout, hint: '1~60', suffix: 'Mins'),
            ),
          ),
          SettingsCard(
            child: SettingsSwitchRow(
              label: 'Bluetooth Event Notify',
              value: _eventNotify,
              onChanged: (v) => setState(() => _eventNotify = v),
            ),
          ),
          SettingsCard(
            child: SettingsSliderRow(
              label: 'TX Power',
              value: _txPowerIndex.toDouble(),
              min: 0,
              max: (Lw003V3OptionLists.txPowerLevels.length - 1).toDouble(),
              suffix: '${Lw003V3OptionLists.txPowerLevels[_txPowerIndex]}dBm',
              onChanged: (v) => setState(() => _txPowerIndex = v.round()),
            ),
          ),
          SettingsCard(
            child: SettingsSwitchRow(
              label: 'Password Verify',
              value: _passwordVerify,
              onChanged: (v) => setState(() => _passwordVerify = v),
            ),
          ),
          if (_passwordVerify)
            SettingsCard(child: SettingsNavRow(title: 'Change Password', onTap: _changePassword)),
        ],
      ),
    );
  }
}
