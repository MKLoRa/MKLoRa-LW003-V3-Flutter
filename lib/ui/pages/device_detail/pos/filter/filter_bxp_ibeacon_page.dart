import 'package:flutter/material.dart';

import '../../../../../../ble/lw004pb_data_codec.dart';
import '../../../../../../ble/lw004pb_device_session.dart';
import '../../../../../../ble/lw004pb_param_helpers.dart';
import '../../../../../../ble/lw004pb_protocol_named_api.dart';
import '../../../../../../ui/widgets/ble_loading_overlay.dart';
import '../../../../../../ui/widgets/device_detail/settings_widgets.dart';
import '../../device_detail_utils.dart';

/// MKiBeacon filter — LW004 keys 0x61–0x64 (native FilterMKIBeaconActivity).
class FilterBxpIbeaconPage extends StatefulWidget {
  const FilterBxpIbeaconPage({super.key, required this.session});
  final Lw004PbDeviceSession session;

  @override
  State<FilterBxpIbeaconPage> createState() => _FilterBxpIbeaconPageState();
}

class _FilterBxpIbeaconPageState extends State<FilterBxpIbeaconPage> {
  bool _enable = false;
  final _uuid = TextEditingController();
  final _majorMin = TextEditingController();
  final _majorMax = TextEditingController();
  final _minorMin = TextEditingController();
  final _minorMax = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    await runWithBleLoading(context, () async {
      final api = widget.session.protocol;
      final results = await Future.wait([
        api.readFilterMkIbeaconEnable(),
        api.readFilterMkIbeaconUuid(),
        api.readFilterMkIbeaconMajorRange(),
        api.readFilterMkIbeaconMinorRange(),
      ]);
      if (!mounted) return;
      _enable = Lw004PbParamHelpers.uint8(results[0].data) == 1;
      _uuid.text = Lw004PbParamHelpers.bytesToHex(results[1].data);
      _majorMin.clear();
      _majorMax.clear();
      _minorMin.clear();
      _minorMax.clear();
      final major = Lw004PbDataCodec.decodeIbeaconRange(results[2].data);
      if (major != null) {
        _majorMin.text = '${major.min}';
        _majorMax.text = '${major.max}';
      }
      final minor = Lw004PbDataCodec.decodeIbeaconRange(results[3].data);
      if (minor != null) {
        _minorMin.text = '${minor.min}';
        _minorMax.text = '${minor.max}';
      }
      setState(() {});
    });
  }

  List<int> _encodeRange(String minStr, String maxStr) {
    if (minStr.isEmpty && maxStr.isEmpty) {
      return Lw004PbDataCodec.encodeIbeaconRange(enabled: false, min: 0, max: 0);
    }
    return Lw004PbDataCodec.encodeIbeaconRange(
      enabled: true,
      min: int.parse(minStr),
      max: int.parse(maxStr),
    );
  }

  bool _validateRange(TextEditingController minC, TextEditingController maxC) {
    final minStr = minC.text.trim();
    final maxStr = maxC.text.trim();
    if (minStr.isEmpty && maxStr.isEmpty) return true;
    if (minStr.isEmpty || maxStr.isEmpty) return false;
    final min = int.tryParse(minStr);
    final max = int.tryParse(maxStr);
    if (min == null || max == null || min > 65535 || max > 65535 || max < min) return false;
    return true;
  }

  bool _validate() {
    final uuid = _uuid.text.trim();
    if (uuid.isNotEmpty && uuid.length % 2 != 0) return false;
    return _validateRange(_majorMin, _majorMax) && _validateRange(_minorMin, _minorMax);
  }

  Future<void> _save() async {
    if (!_validate()) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Para error!')));
      return;
    }
    await runWithBleLoading(context, () async {
      final api = widget.session.protocol;
      final majorMinStr = _majorMin.text.trim();
      final majorMaxStr = _majorMax.text.trim();
      final minorMinStr = _minorMin.text.trim();
      final minorMaxStr = _minorMax.text.trim();
      final okUuid = await api.writeFilterMkIbeaconUuid(Lw004PbParamHelpers.hexToBytes(_uuid.text.trim()));
      final okMajor = await api.writeFilterMkIbeaconMajorRange(_encodeRange(majorMinStr, majorMaxStr));
      final okMinor = await api.writeFilterMkIbeaconMinorRange(_encodeRange(minorMinStr, minorMaxStr));
      final okEnable = await api.writeFilterMkIbeaconEnable([_enable ? 1 : 0]);
      if (mounted) await saveWithToast(context, () async => okUuid && okMajor && okMinor && okEnable);
    });
  }

  @override
  void dispose() {
    _uuid.dispose();
    _majorMin.dispose();
    _majorMax.dispose();
    _minorMin.dispose();
    _minorMax.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DetailScaffold(
      title: 'MKiBeacon',
      showSave: true,
      onSave: _save,
      body: ListView(
        padding: const EdgeInsets.all(10),
        children: [
          SettingsCard(child: SettingsSwitchRow(label: 'Enable', value: _enable, onChanged: (v) => setState(() => _enable = v))),
          SettingsCard(child: SettingsLabelRow(label: 'UUID', child: Expanded(child: SettingsHexField(controller: _uuid, hint: 'Hex UUID')))),
          SettingsCard(child: SettingsLabelRow(label: 'Major Min', child: SettingsTextField(controller: _majorMin, hint: '0~65535'))),
          SettingsCard(child: SettingsLabelRow(label: 'Major Max', child: SettingsTextField(controller: _majorMax, hint: '0~65535'))),
          SettingsCard(child: SettingsLabelRow(label: 'Minor Min', child: SettingsTextField(controller: _minorMin, hint: '0~65535'))),
          SettingsCard(child: SettingsLabelRow(label: 'Minor Max', child: SettingsTextField(controller: _minorMax, hint: '0~65535'))),
        ],
      ),
    );
  }
}
