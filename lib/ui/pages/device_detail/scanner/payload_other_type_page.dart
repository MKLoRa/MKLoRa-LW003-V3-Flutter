import 'package:flutter/material.dart';

import '../../../../ble/lw003v3.dart';
import '../../../widgets/ble_loading_overlay.dart';
import '../../../widgets/device_detail/settings_widgets.dart';
import '../device_detail_utils.dart';
class PayloadOtherTypePage extends StatefulWidget {
  const PayloadOtherTypePage({super.key, required this.session});

  final Lw003V3DeviceSession session;

  @override
  State<PayloadOtherTypePage> createState() => _PayloadOtherTypePageState();
}

class _PayloadOtherTypePageState extends State<PayloadOtherTypePage> {
  final _selected = <int, bool>{};
  final _blocks = <String>[];
  final _blockInput = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    await runWithBleLoading(context, () async {
      final api = widget.session.protocol;
      final content = await api.readPayloadParam(Lw003V3ParamKey.payloadOtherContent);
      final blocks = await api.readPayloadOtherDataBlock();
      if (!mounted) return;
      final flag = Lw003V3DataCodec.decodePayloadFlag(content.data);
      for (final option in Lw003V3PayloadDefs.otherType.options) {
        _selected[option.mask] = (flag & option.mask) == option.mask;
      }
      _blocks..clear()..addAll(_decodeBlocks(blocks.data));
      setState(() {});
    });
  }

  List<String> _decodeBlocks(List<int> data) {
    final blocks = <String>[];
    var index = 0;
    while (index < data.length) {
      final length = data[index] & 0xFF;
      index++;
      if (index + length > data.length) break;
      blocks.add(Lw003V3ParamHelpers.bytesToHex(data.sublist(index, index + length)));
      index += length;
    }
    return blocks;
  }

  List<int> _encodeBlocks() {
    final bytes = <int>[];
    for (final block in _blocks) {
      final raw = Lw003V3ParamHelpers.hexToBytes(block);
      if (raw.isEmpty) continue;
      bytes.add(raw.length);
      bytes.addAll(raw);
    }
    return bytes;
  }

  int _buildFlag() {
    var flag = 0;
    for (final entry in _selected.entries) {
      if (entry.value) flag |= entry.key;
    }
    return flag;
  }

  Future<void> _save() async {
    await runWithBleLoading(context, () async {
      final api = widget.session.protocol;
      final ok = (await Future.wait([
        api.writePayloadParam(
          Lw003V3ParamKey.payloadOtherContent,
          Lw003V3DataCodec.encodePayloadFlag(_buildFlag(), 1),
        ),
        api.writePayloadOtherDataBlock(_encodeBlocks()),
      ])).every((r) => r);
      if (mounted) await saveWithToast(context, () async => ok);
    });
  }

  void _addBlock() {
    final hex = _blockInput.text.replaceAll(' ', '').toUpperCase();
    if (hex.isEmpty) return;
    setState(() {
      _blocks.add(hex);
      _blockInput.clear();
    });
  }

  @override
  void dispose() {
    _blockInput.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DetailScaffold(
      title: 'Other Type Content',
      showSave: true,
      onSave: _save,
      body: ListView(
        padding: const EdgeInsets.all(10),
        children: [
          SettingsCard(
            child: Column(
              children: [
                for (final option in Lw003V3PayloadDefs.otherType.options) ...[
                  SettingsSwitchRow(
                    label: option.label,
                    value: _selected[option.mask] ?? false,
                    onChanged: (v) => setState(() => _selected[option.mask] = v),
                  ),
                  if (option != Lw003V3PayloadDefs.otherType.options.last)
                    const SizedBox(height: 12),
                ],
              ],
            ),
          ),
          SettingsCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text('Data Block (hex)', style: TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                SettingsTextField(controller: _blockInput, hint: 'Hex without spaces'),
                const SizedBox(height: 8),
                ElevatedButton(onPressed: _addBlock, child: const Text('Add Block')),
                for (var i = 0; i < _blocks.length; i++)
                  ListTile(
                    title: Text(_blocks[i]),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline, color: Colors.red),
                      onPressed: () => setState(() => _blocks.removeAt(i)),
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
