import 'package:flutter/material.dart';

import '../../../../ble/lw003v3_data_codec.dart';
import '../../../widgets/device_detail/bottom_picker_dialog.dart';
import '../../../widgets/device_detail/settings_widgets.dart';

class ScanTimePointListEditor extends StatefulWidget {
  const ScanTimePointListEditor({super.key, required this.points});

  final List<Lw003V3TimePoint> points;

  @override
  State<ScanTimePointListEditor> createState() => _ScanTimePointListEditorState();
}

class _ScanTimePointListEditorState extends State<ScanTimePointListEditor> {
  static final _hours = List.generate(24, (i) => i.toString().padLeft(2, '0'));
  static final _minutes = List.generate(6, (i) => (i * 10).toString().padLeft(2, '0'));

  Future<void> _editPoint(int index) async {
    final point = widget.points[index];
    final hourIndex = await showBottomPicker(
      context: context,
      options: _hours,
      selectedIndex: point.hour.clamp(0, 23),
    );
    if (hourIndex == null || !mounted) return;
    final minuteIndex = await showBottomPicker(
      context: context,
      options: _minutes,
      selectedIndex: (point.minute ~/ 10).clamp(0, 5),
    );
    if (minuteIndex == null || !mounted) return;
    setState(() {
      point.hour = hourIndex;
      point.minute = minuteIndex * 10;
    });
  }

  Future<void> _addPoint() async {
    final hourIndex = await showBottomPicker(
      context: context,
      options: _hours,
      selectedIndex: 0,
    );
    if (hourIndex == null || !mounted) return;
    final minuteIndex = await showBottomPicker(
      context: context,
      options: _minutes,
      selectedIndex: 0,
    );
    if (minuteIndex == null || !mounted) return;
    setState(() {
      widget.points.add(Lw003V3TimePoint(hour: hourIndex, minute: minuteIndex * 10));
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < widget.points.length; i++)
          SettingsCard(
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Time Point ${i + 1}: '
                    '${widget.points[i].hour.toString().padLeft(2, '0')}:'
                    '${widget.points[i].minute.toString().padLeft(2, '0')}',
                    style: const TextStyle(fontSize: 15),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.edit, color: Colors.blue),
                  onPressed: () => _editPoint(i),
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline, color: Colors.red),
                  onPressed: () => setState(() => widget.points.removeAt(i)),
                ),
              ],
            ),
          ),
        TextButton(
          onPressed: _addPoint,
          child: const Text('+ Add Time Point'),
        ),
      ],
    );
  }
}
