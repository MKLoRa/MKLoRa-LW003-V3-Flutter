import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../ble/lw003v3.dart';
import '../../../theme/device_detail_theme.dart';
import '../../../widgets/ble_loading_overlay.dart';
import '../../../widgets/device_detail/settings_widgets.dart';
import '../device_detail_utils.dart';

class PayloadOtherTypePage extends StatefulWidget {
  const PayloadOtherTypePage({super.key, required this.session});

  final Lw003V3DeviceSession session;

  @override
  State<PayloadOtherTypePage> createState() => _PayloadOtherTypePageState();
}

class _OtherDataBlockFields {
  _OtherDataBlockFields(Lw003V3OtherDataBlock block)
      : dataType = TextEditingController(text: block.dataTypeHex),
        start = TextEditingController(text: '${block.start}'),
        end = TextEditingController(text: '${block.end}');

  final TextEditingController dataType;
  final TextEditingController start;
  final TextEditingController end;

  Lw003V3OtherDataBlock? toModel() {
    final startVal = int.tryParse(start.text.trim());
    final endVal = int.tryParse(end.text.trim());
    if (startVal == null || endVal == null) {
      return null;
    }
    return Lw003V3OtherDataBlock(
      dataTypeHex: dataType.text.trim().toUpperCase(),
      start: startVal,
      end: endVal,
    );
  }

  void dispose() {
    dataType.dispose();
    start.dispose();
    end.dispose();
  }
}

class _PayloadOtherTypePageState extends State<PayloadOtherTypePage> {
  final _selected = <int, bool>{};
  final _blocks = <Lw003V3OtherDataBlock>[];
  final _blockFields = <_OtherDataBlockFields>[];

  static const _contentOptions = [
    Lw003V3PayloadFlagOption(mask: 0x01, label: 'MAC Address'),
    Lw003V3PayloadFlagOption(mask: 0x02, label: 'RSSI'),
    Lw003V3PayloadFlagOption(mask: 0x04, label: 'Timestamp'),
  ];

  static const _rawDataOptions = [
    Lw003V3PayloadFlagOption(mask: 0x08, label: 'Raw data - Advertising'),
    Lw003V3PayloadFlagOption(mask: 0x10, label: 'Raw data - Response'),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  @override
  void dispose() {
    for (final fields in _blockFields) {
      fields.dispose();
    }
    super.dispose();
  }

  void _rebuildBlockFields() {
    for (final fields in _blockFields) {
      fields.dispose();
    }
    _blockFields
      ..clear()
      ..addAll(_blocks.map(_OtherDataBlockFields.new));
  }

  Future<void> _load() async {
    await runWithBleLoading(context, () async {
      final api = widget.session.protocol;
      final content = await api.readPayloadParam(Lw003V3ParamKey.payloadOtherContent);
      final blocks = await api.readPayloadOtherDataBlock();
      if (!mounted) return;
      final flag = Lw003V3DataCodec.decodePayloadFlag(content.data);
      for (final option in [..._contentOptions, ..._rawDataOptions]) {
        _selected[option.mask] = (flag & option.mask) == option.mask;
      }
      _blocks
        ..clear()
        ..addAll(Lw003V3OtherDataBlock.decodeList(blocks.data));
      _rebuildBlockFields();
      setState(() {});
    });
  }

  int _buildFlag() {
    var flag = 0;
    for (final entry in _selected.entries) {
      if (entry.value) {
        flag |= entry.key;
      }
    }
    return flag;
  }

  bool _syncBlocksFromFields() {
    _blocks.clear();
    for (final fields in _blockFields) {
      final model = fields.toModel();
      if (model == null) {
        return false;
      }
      _blocks.add(model);
    }
    return true;
  }

  Future<void> _save() async {
    if (!_syncBlocksFromFields() || !Lw003V3OtherDataBlock.validateList(_blocks)) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Parameter Error')),
        );
      }
      return;
    }
    await runWithBleLoading(context, () async {
      final api = widget.session.protocol;
      final ok = (await Future.wait([
        api.writePayloadParam(
          Lw003V3ParamKey.payloadOtherContent,
          Lw003V3DataCodec.encodePayloadFlag(
            _buildFlag(),
            Lw003V3PayloadDefs.otherType.byteCount,
          ),
        ),
        api.writePayloadOtherDataBlock(Lw003V3OtherDataBlock.encodeList(_blocks)),
      ])).every((r) => r);
      if (mounted) await saveWithToast(context, () async => ok);
    });
  }

  void _addDataBlock() {
    if (_blocks.length > 9) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('You can set up to 10 data blocks!')),
      );
      return;
    }
    setState(() {
      final block = Lw003V3OtherDataBlock();
      _blocks.add(block);
      _blockFields.add(_OtherDataBlockFields(block));
    });
  }

  void _removeDataBlock(int index) {
    setState(() {
      _blockFields[index].dispose();
      _blockFields.removeAt(index);
      _blocks.removeAt(index);
    });
  }

  Widget _switchSection(List<Lw003V3PayloadFlagOption> options) {
    return Column(
      children: [
        for (var i = 0; i < options.length; i++) ...[
          SettingsSwitchRow(
            label: options[i].label,
            value: _selected[options[i].mask] ?? false,
            onChanged: (v) => setState(() => _selected[options[i].mask] = v),
          ),
          if (i < options.length - 1) ...[
            const SizedBox(height: 12),
            const SettingsDivider(),
            const SizedBox(height: 12),
          ],
        ],
      ],
    );
  }

  Widget _dataBlockItem(int index) {
    final fields = _blockFields[index];
    return Column(
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              'Data block ${index + 1}',
              style: const TextStyle(fontSize: 13, color: DeviceDetailTheme.textPrimary),
            ),
            const SizedBox(width: 5),
            Expanded(
              flex: 15,
              child: TextField(
                controller: fields.dataType,
                maxLength: 2,
                style: const TextStyle(fontSize: 12),
                decoration: const InputDecoration(
                  hintText: 'Data Type',
                  counterText: '',
                  isDense: true,
                  contentPadding: EdgeInsets.symmetric(horizontal: 5, vertical: 8),
                  border: UnderlineInputBorder(),
                ),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[0-9A-Fa-f]')),
                  TextInputFormatter.withFunction(
                    (old, value) => value.copyWith(text: value.text.toUpperCase()),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 5),
            Expanded(
              flex: 10,
              child: TextField(
                controller: fields.start,
                maxLength: 2,
                keyboardType: TextInputType.number,
                style: const TextStyle(fontSize: 12),
                decoration: const InputDecoration(
                  hintText: '1-29',
                  counterText: '',
                  isDense: true,
                  contentPadding: EdgeInsets.symmetric(horizontal: 5, vertical: 8),
                  border: UnderlineInputBorder(),
                ),
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              ),
            ),
            const Text('~', style: TextStyle(fontSize: 13)),
            Expanded(
              flex: 10,
              child: TextField(
                controller: fields.end,
                maxLength: 2,
                keyboardType: TextInputType.number,
                style: const TextStyle(fontSize: 12),
                decoration: const InputDecoration(
                  hintText: '1-29',
                  counterText: '',
                  isDense: true,
                  contentPadding: EdgeInsets.symmetric(horizontal: 5, vertical: 8),
                  border: UnderlineInputBorder(),
                ),
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              ),
            ),
            const Padding(
              padding: EdgeInsets.only(left: 5),
              child: Text('Byte', style: TextStyle(fontSize: 13)),
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline, color: Colors.red),
              onPressed: () => _removeDataBlock(index),
            ),
          ],
        ),
        const SettingsDivider(),
      ],
    );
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
          SettingsCard(child: _switchSection(_contentOptions)),
          SettingsCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                InkWell(
                  onTap: _addDataBlock,
                  child: const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: Row(
                      children: [
                        Text(
                          'Data block Options',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: DeviceDetailTheme.textPrimary,
                          ),
                        ),
                        Spacer(),
                        Icon(Icons.add, color: DeviceDetailTheme.primary),
                      ],
                    ),
                  ),
                ),
                for (var i = 0; i < _blockFields.length; i++) _dataBlockItem(i),
              ],
            ),
          ),
          SettingsCard(child: _switchSection(_rawDataOptions)),
        ],
      ),
    );
  }
}
