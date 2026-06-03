import 'package:flutter/material.dart';

import '../../../../../../ble/lw003v3_data_codec.dart';
import '../../../../../../ble/lw003v3_device_session.dart';
import '../../../../../../ble/lw003v3_param_helpers.dart';
import '../../../../../../ble/lw003v3_protocol_named_api.dart';
import '../../../../../../ui/theme/device_detail_theme.dart';
import '../../../../../../ui/widgets/ble_loading_overlay.dart';
import '../../../../../../ui/widgets/device_detail/settings_widgets.dart';
import '../../device_detail_utils.dart';

/// MKiBeacon&ACC filter — aligned with native FilterMKIBeaconAccActivity.
class FilterMkIbeaconAccPage extends StatefulWidget {
  const FilterMkIbeaconAccPage({super.key, required this.session});
  final Lw003V3DeviceSession session;

  @override
  State<FilterMkIbeaconAccPage> createState() => _FilterMkIbeaconAccPageState();
}

class _FilterMkIbeaconAccPageState extends State<FilterMkIbeaconAccPage> {
  bool _enable = false;
  final _uuid = TextEditingController();
  final _majorMin = TextEditingController();
  final _majorMax = TextEditingController();
  final _minorMin = TextEditingController();
  final _minorMax = TextEditingController();

  static const _sectionStyle = TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w600,
    color: DeviceDetailTheme.textPrimary,
  );

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    await runWithBleLoading(context, () async {
      final api = widget.session.protocol;
      final results = await Future.wait([
        api.readFilterMkIbeaconAccEnable(),
        api.readFilterMkIbeaconAccUuid(),
        api.readFilterMkIbeaconAccMajorRange(),
        api.readFilterMkIbeaconAccMinorRange(),
      ]);
      if (!mounted) return;
      _enable = Lw003V3ParamHelpers.uint8(results[0].data) == 1;
      _uuid.text = Lw003V3ParamHelpers.bytesToHex(results[1].data);
      _majorMin.clear();
      _majorMax.clear();
      _minorMin.clear();
      _minorMax.clear();
      final major = Lw003V3DataCodec.decodeIbeaconRange(results[2].data);
      if (major != null) {
        _majorMin.text = '${major.min}';
        _majorMax.text = '${major.max}';
      }
      final minor = Lw003V3DataCodec.decodeIbeaconRange(results[3].data);
      if (minor != null) {
        _minorMin.text = '${minor.min}';
        _minorMax.text = '${minor.max}';
      }
      setState(() {});
    });
  }

  List<int> _encodeRange(String minStr, String maxStr) {
    if (minStr.isEmpty && maxStr.isEmpty) {
      return Lw003V3DataCodec.encodeIbeaconRange(enabled: false, min: 0, max: 0);
    }
    return Lw003V3DataCodec.encodeIbeaconRange(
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
      final okUuid = await api.writeFilterMkIbeaconAccUuid(Lw003V3ParamHelpers.hexToBytes(_uuid.text.trim()));
      final okMajor = await api.writeFilterMkIbeaconAccMajorRange(_encodeRange(majorMinStr, majorMaxStr));
      final okMinor = await api.writeFilterMkIbeaconAccMinorRange(_encodeRange(minorMinStr, minorMaxStr));
      final okEnable = await api.writeFilterMkIbeaconAccEnable([_enable ? 1 : 0]);
      if (mounted) await saveWithToast(context, () async => okUuid && okMajor && okMinor && okEnable);
    });
  }

  Widget _minMaxRow(TextEditingController minC, TextEditingController maxC) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const Text('Min', style: _sectionStyle),
        const SizedBox(width: 12),
        Expanded(child: SettingsTextField(controller: minC, hint: '0~65535', maxLength: 5)),
        const SizedBox(width: 12),
        const Text('~ Max', style: _sectionStyle),
        const SizedBox(width: 12),
        Expanded(child: SettingsTextField(controller: maxC, hint: '0~65535', maxLength: 5)),
      ],
    );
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
      title: 'Filter by Raw Data',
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
                  label: 'MKiBeacon&ACC',
                  value: _enable,
                  onChanged: (v) => setState(() => _enable = v),
                ),
                const SettingsDivider(),
                const Text('MKiBeacon&ACC UUID', style: _sectionStyle),
                const SizedBox(height: 10),
                SettingsHexField(controller: _uuid, hint: '0~16 Bytes', maxLength: 32),
                const SettingsDivider(),
                const Text('MKiBeacon&ACC Major', style: _sectionStyle),
                const SizedBox(height: 10),
                _minMaxRow(_majorMin, _majorMax),
                const SettingsDivider(),
                const Text('MKiBeacon&ACC Minor', style: _sectionStyle),
                const SizedBox(height: 10),
                _minMaxRow(_minorMin, _minorMax),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
