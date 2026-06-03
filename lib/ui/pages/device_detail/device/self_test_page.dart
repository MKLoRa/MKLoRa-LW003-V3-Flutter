import 'package:flutter/material.dart';

import '../../../../../ble/lw003v3.dart';
import '../../../../../ui/theme/device_detail_theme.dart';
import '../../../../../ui/widgets/ble_loading_overlay.dart';
import '../../../../../ui/widgets/device_detail/settings_widgets.dart';

class SelfTestPage extends StatefulWidget {
  const SelfTestPage({super.key, required this.session});

  final Lw003V3DeviceSession session;

  @override
  State<SelfTestPage> createState() => _SelfTestPageState();
}

class _SelfTestPageState extends State<SelfTestPage> {
  int? _selftestStatus;
  int? _pcbaStatus;

  static const _labelStyle = TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w600,
    color: DeviceDetailTheme.textPrimary,
  );

  static const _valueStyle = TextStyle(
    fontSize: 15,
    color: DeviceDetailTheme.textPrimary,
  );

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Future<void>.delayed(const Duration(milliseconds: 500), _load);
    });
  }

  Future<void> _load() async {
    if (!mounted) return;
    await runWithBleLoading(context, () async {
      final api = widget.session.protocol;
      final results = await Future.wait([
        api.readSelftestStatus(),
        api.readPcbaStatus(),
      ]);
      if (!mounted) return;
      setState(() {
        _selftestStatus = Lw003V3ParamHelpers.uint8(results[0].data);
        _pcbaStatus = Lw003V3ParamHelpers.uint8(results[1].data);
      });
    });
  }

  Widget _selftestStatusValue(String text) {
    return Padding(
      padding: const EdgeInsets.only(left: 20),
      child: SizedBox(
        height: 40,
        child: Align(
          alignment: Alignment.centerLeft,
          child: Text(text, style: _valueStyle),
        ),
      ),
    );
  }

  Widget _buildSelftestCard() {
    final status = _selftestStatus;
    return SettingsCard(
      child: status == 0
          ? Row(
              children: [
                const Text('Selftest Status:', style: _labelStyle),
                const SizedBox(width: 20),
                SizedBox(
                  height: 40,
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text('$status', style: _valueStyle),
                  ),
                ),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(
                  height: 40,
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text('Selftest Status:', style: _labelStyle),
                  ),
                ),
                if (status == 1)
                  _selftestStatusValue('1')
                else if (status == 2)
                  _selftestStatusValue('2')
                else if (status != null) ...[
                  _selftestStatusValue('1'),
                  _selftestStatusValue('2'),
                ],
              ],
            ),
    );
  }

  Widget _buildPcbaCard() {
    return SettingsCard(
      child: Row(
        children: [
          const Text('PCBA Status:', style: _labelStyle),
          const SizedBox(width: 20),
          SizedBox(
            height: 40,
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                _pcbaStatus?.toString() ?? '-',
                style: _valueStyle,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return DetailScaffold(
      title: 'Selftest Interface',
      body: ListView(
        padding: const EdgeInsets.all(10),
        children: [
          _buildSelftestCard(),
          _buildPcbaCard(),
        ],
      ),
    );
  }
}
