import 'package:flutter/material.dart';

import '../../../../../../ble/lw003v3.dart';
import '../../../../../../ui/widgets/ble_loading_overlay.dart';
import '../../../../../../ui/widgets/device_detail/settings_widgets.dart';
import '../../device_detail_utils.dart';

/// BXP-Tag filter (native FilterBXPTagIdActivity).
class FilterBxpTagPage extends StatefulWidget {
  const FilterBxpTagPage({super.key, required this.session});
  final Lw003V3DeviceSession session;

  @override
  State<FilterBxpTagPage> createState() => _FilterBxpTagPageState();
}

class _FilterBxpTagPageState extends State<FilterBxpTagPage> {
  bool _enable = false;
  bool _precise = false;
  bool _reverse = false;
  final List<TextEditingController> _tagIds = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    await runWithBleLoading(context, () async {
      final api = widget.session.protocol;
      final results = await Future.wait([
        api.readFilterBxpTagEnable(),
        api.readFilterBxpTagPrecise(),
        api.readFilterBxpTagReverse(),
        api.readFilterBxpTagRules(),
      ]);
      if (!mounted) return;
      for (final c in _tagIds) {
        c.dispose();
      }
      _tagIds.clear();
      _enable = Lw003V3ParamHelpers.uint8(results[0].data) == 1;
      _precise = Lw003V3ParamHelpers.uint8(results[1].data) == 1;
      _reverse = Lw003V3ParamHelpers.uint8(results[2].data) == 1;
      for (final id in Lw003V3DataCodec.decodeMacRules(results[3].data)) {
        _tagIds.add(TextEditingController(text: id));
      }
      setState(() {});
    });
  }

  void _addTagId() {
    if (_tagIds.length >= 10) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('You can set up to 10 filters!')),
      );
      return;
    }
    setState(() => _tagIds.add(TextEditingController()));
  }

  void _delTagId() {
    if (_tagIds.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('There are currently no filters to delete')),
      );
      return;
    }
    setState(() => _tagIds.removeLast().dispose());
  }

  bool _validate() {
    for (final c in _tagIds) {
      final id = c.text.trim();
      if (id.isEmpty || id.length % 2 != 0) return false;
    }
    return true;
  }

  Future<void> _save() async {
    if (!_validate()) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Para error!')));
      }
      return;
    }
    await runWithBleLoading(context, () async {
      final api = widget.session.protocol;
      final ids = _tagIds.map((c) => c.text.trim().toUpperCase()).toList();
      final ok = (await Future.wait([
        api.writeFilterBxpTagEnable([_enable ? 1 : 0]),
        api.writeFilterBxpTagPrecise([_precise ? 1 : 0]),
        api.writeFilterBxpTagReverse([_reverse ? 1 : 0]),
        api.writeFilterBxpTagRules(Lw003V3DataCodec.encodeMacRules(ids)),
      ])).every((r) => r);
      if (mounted) await saveWithToast(context, () async => ok);
    });
  }

  @override
  void dispose() {
    for (final c in _tagIds) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DetailScaffold(
      title: 'BXP-Tag Filter',
      showSave: true,
      onSave: _save,
      body: ListView(
        padding: const EdgeInsets.all(10),
        children: [
          SettingsCard(child: SettingsSwitchRow(label: 'Enable', value: _enable, onChanged: (v) => setState(() => _enable = v))),
          SettingsCard(child: SettingsSwitchRow(label: 'Precise Match', value: _precise, onChanged: (v) => setState(() => _precise = v))),
          SettingsCard(child: SettingsSwitchRow(label: 'Reverse Filter', value: _reverse, onChanged: (v) => setState(() => _reverse = v))),
          SettingsCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    const Expanded(child: Text('Tag ID', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15))),
                    TextButton(onPressed: _addTagId, child: const Text('Add')),
                    TextButton(onPressed: _delTagId, child: const Text('Delete')),
                  ],
                ),
                for (var i = 0; i < _tagIds.length; i++) ...[
                  if (i > 0) const SettingsDivider(),
                  SettingsLabelRow(
                    label: 'Tag ID ${i + 1}',
                    child: Expanded(child: SettingsHexField(controller: _tagIds[i], hint: 'Hex Tag ID')),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
