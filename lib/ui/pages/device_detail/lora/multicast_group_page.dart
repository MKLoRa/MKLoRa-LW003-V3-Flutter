import 'package:flutter/material.dart';

import '../../../../ble/lw003v3.dart';
import '../../../widgets/ble_loading_overlay.dart';
import '../../../widgets/device_detail/settings_widgets.dart';
import '../device_detail_utils.dart';

class MulticastGroupPage extends StatefulWidget {
  const MulticastGroupPage({super.key, required this.session});

  final Lw003V3DeviceSession session;

  @override
  State<MulticastGroupPage> createState() => _MulticastGroupPageState();
}

class _MulticastGroupPageState extends State<MulticastGroupPage> {
  var _enabled = false;
  final _addr = TextEditingController();
  final _appSkey = TextEditingController();
  final _nwkSkey = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    await runWithBleLoading(context, () async {
      final api = widget.session.protocol;
      final results = await Future.wait([
        api.readMulticastGroupEnable(),
        api.readMulticastGroupAddr(),
        api.readMulticastAppSkey(),
        api.readMulticastNwkSkey(),
      ]);
      if (!mounted) return;
      setState(() {
        _enabled = Lw003V3ParamHelpers.uint8(results[0].data) == 1;
        _addr.text = Lw003V3ParamHelpers.bytesToHex(results[1].data);
        _appSkey.text = Lw003V3ParamHelpers.bytesToHex(results[2].data);
        _nwkSkey.text = Lw003V3ParamHelpers.bytesToHex(results[3].data);
      });
    });
  }

  Future<void> _save() async {
    final addr = Lw003V3ParamHelpers.hexToBytes(_addr.text);
    final app = Lw003V3ParamHelpers.hexToBytes(_appSkey.text);
    final nwk = Lw003V3ParamHelpers.hexToBytes(_nwkSkey.text);
    if (_enabled && (addr.length != 4 || app.length != 16 || nwk.length != 16)) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Addr=4 bytes, App/Nwk SKey=16 bytes hex')),
        );
      }
      return;
    }
    await runWithBleLoading(context, () async {
      final api = widget.session.protocol;
      final ok = (await Future.wait([
        api.writeMulticastGroupAddr(addr),
        api.writeMulticastAppSkey(app),
        api.writeMulticastNwkSkey(nwk),
        api.writeMulticastGroupEnable([_enabled ? 1 : 0]),
      ])).every((r) => r);
      if (mounted) await saveWithToast(context, () async => ok);
    });
  }

  @override
  void dispose() {
    _addr.dispose();
    _appSkey.dispose();
    _nwkSkey.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DetailScaffold(
      title: 'Multicast Group',
      showSave: true,
      onSave: _save,
      body: ListView(
        padding: const EdgeInsets.all(10),
        children: [
          SettingsCard(
            child: SettingsSwitchRow(
              label: 'Multicast Group Enable',
              value: _enabled,
              onChanged: (v) => setState(() => _enabled = v),
            ),
          ),
          if (_enabled) ...[
            SettingsCard(
              child: SettingsLabelRow(
                label: 'Multicast Addr',
                child: SettingsTextField(controller: _addr, hint: '4-byte hex'),
              ),
            ),
            SettingsCard(
              child: SettingsLabelRow(
                label: 'App SKey',
                child: SettingsTextField(controller: _appSkey, hint: '16-byte hex'),
              ),
            ),
            SettingsCard(
              child: SettingsLabelRow(
                label: 'Nwk SKey',
                child: SettingsTextField(controller: _nwkSkey, hint: '16-byte hex'),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
