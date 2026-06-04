import 'package:flutter/material.dart';

import '../../../../ble/lw003v3.dart';
import '../../../widgets/ble_loading_overlay.dart';
import '../../../widgets/device_detail/settings_widgets.dart';
import '../device_detail_utils.dart';
import 'scan_time_point_list.dart';

class TimingScanImmediatelyReportPage extends StatefulWidget {
  const TimingScanImmediatelyReportPage({super.key, required this.session});
  final Lw003V3DeviceSession session;
  @override
  State<TimingScanImmediatelyReportPage> createState() =>
      _TimingScanImmediatelyReportPageState();
}

class _TimingScanImmediatelyReportPageState extends State<TimingScanImmediatelyReportPage> {
  final _duration = TextEditingController();
  final _points = <Lw003V3TimePoint>[];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    await runWithBleLoading(context, () async {
      final api = widget.session.protocol;
      final duration = await api.readTimingScanImmediatelyReportDuration();
      final points = await api.readTimingScanImmediatelyReportTimePoint();
      if (!mounted) return;
      _duration.text = Lw003V3ParamHelpers.uint16(duration.data).toString();
      _points
        ..clear()
        ..addAll(Lw003V3DataCodec.decodeScanTimePoints(points.data));
      setState(() {});
    });
  }

  Future<void> _save() async {
    final duration = int.tryParse(_duration.text.trim());
    if (duration == null || duration < 3 || duration > 65535) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Scan duration must be 3~65535')),
        );
      }
      return;
    }
    await runWithBleLoading(context, () async {
      final api = widget.session.protocol;
      final ok = (await Future.wait([
        api.writeTimingScanImmediatelyReportDuration(Lw003V3ParamHelpers.uint16Bytes(duration)),
        api.writeTimingScanImmediatelyReportTimePoint(
          Lw003V3DataCodec.encodeScanTimePoints(_points),
        ),
      ])).every((r) => r);
      if (mounted) await saveWithToast(context, () async => ok);
    });
  }

  @override
  void dispose() {
    _duration.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DetailScaffold(
      title: 'Timing Scan & Immediately Report',
      showSave: true,
      onSave: _save,
      body: ListView(
        padding: const EdgeInsets.all(10),
        children: [
          SettingsCard(
            child: SettingsLabelRow(
              label: 'Scan Duration',
              child: SettingsTextField(controller: _duration, hint: '3~65535', suffix: 'S'),
            ),
          ),
          ScanTimePointListEditor(points: _points),
        ],
      ),
    );
  }
}

class PeriodicScanImmediatelyReportPage extends StatefulWidget {
  const PeriodicScanImmediatelyReportPage({super.key, required this.session});
  final Lw003V3DeviceSession session;
  @override
  State<PeriodicScanImmediatelyReportPage> createState() =>
      _PeriodicScanImmediatelyReportPageState();
}

class _PeriodicScanImmediatelyReportPageState extends State<PeriodicScanImmediatelyReportPage> {
  static const _scanIntervalTips =
      '*The Bluetooth Scan Interval shouldn\'t be less than Bluetooth Scan Duration.';

  final _duration = TextEditingController();
  final _interval = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    await runWithBleLoading(context, () async {
      final data = await widget.session.protocol.readPeriodicScanImmediatelyReportParams();
      if (!mounted || data.data.length < 4) return;
      _duration.text = Lw003V3ParamHelpers.uint16(data.data).toString();
      _interval.text = Lw003V3ParamHelpers.uint16(data.data, offset: 2).toString();
      setState(() {});
    });
  }

  Future<void> _save() async {
    final duration = int.tryParse(_duration.text.trim());
    final interval = int.tryParse(_interval.text.trim());
    if (duration == null ||
        duration < 3 ||
        duration > 65535 ||
        interval == null ||
        interval < 3 ||
        interval > 65535 ||
        interval < duration) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Duration/interval 3~65535; interval must be >= duration'),
          ),
        );
      }
      return;
    }
    await runWithBleLoading(context, () async {
      final ok = await widget.session.protocol.writePeriodicScanImmediatelyReportParams([
        ...Lw003V3ParamHelpers.uint16Bytes(duration),
        ...Lw003V3ParamHelpers.uint16Bytes(interval),
      ]);
      if (mounted) await saveWithToast(context, () async => ok);
    });
  }

  @override
  void dispose() {
    _duration.dispose();
    _interval.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DetailScaffold(
      title: 'Periodic Scan & Immediately Report',
      showSave: true,
      onSave: _save,
      body: ListView(
        padding: const EdgeInsets.all(10),
        children: [
          SettingsCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SettingsLabelRow(
                  label: 'Bluetooth Scan Duration',
                  child: SettingsTextField(
                    controller: _duration,
                    hint: '3~65535',
                    suffix: 'S',
                  ),
                ),
                const SizedBox(height: 16),
                SettingsLabelRow(
                  label: 'Bluetooth Scan Interval',
                  child: SettingsTextField(
                    controller: _interval,
                    hint: '3~65535',
                    suffix: 'S',
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  _scanIntervalTips,
                  style: TextStyle(
                    fontSize: 12,
                    color: Color(0xFF333333),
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

class ScanAlwaysPeriodicReportPage extends StatefulWidget {
  const ScanAlwaysPeriodicReportPage({super.key, required this.session});
  final Lw003V3DeviceSession session;
  @override
  State<ScanAlwaysPeriodicReportPage> createState() => _ScanAlwaysPeriodicReportPageState();
}

class _ScanAlwaysPeriodicReportPageState extends State<ScanAlwaysPeriodicReportPage> {
  final _interval = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    await runWithBleLoading(context, () async {
      final data = await widget.session.protocol.readScanAlwaysPeriodicReportParams();
      if (!mounted) return;
      _interval.text = Lw003V3ParamHelpers.uint16(data.data).toString();
      setState(() {});
    });
  }

  Future<void> _save() async {
    final interval = int.tryParse(_interval.text.trim());
    if (interval == null || interval < 3 || interval > 65535) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Report interval must be 3~65535')),
        );
      }
      return;
    }
    await runWithBleLoading(context, () async {
      final ok = await widget.session.protocol.writeScanAlwaysPeriodicReportParams(
        Lw003V3ParamHelpers.uint16Bytes(interval),
      );
      if (mounted) await saveWithToast(context, () async => ok);
    });
  }

  @override
  void dispose() {
    _interval.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DetailScaffold(
      title: 'Scan Always & Periodic Report',
      showSave: true,
      onSave: _save,
      body: ListView(
        padding: const EdgeInsets.all(10),
        children: [
          SettingsCard(
            child: SettingsLabelRow(
              label: 'Report Interval',
              child: SettingsTextField(controller: _interval, hint: '3~65535', suffix: 'S'),
            ),
          ),
        ],
      ),
    );
  }
}

class PeriodicScanPeriodicReportPage extends StatefulWidget {
  const PeriodicScanPeriodicReportPage({super.key, required this.session});
  final Lw003V3DeviceSession session;
  @override
  State<PeriodicScanPeriodicReportPage> createState() => _PeriodicScanPeriodicReportPageState();
}

class _PeriodicScanPeriodicReportPageState extends State<PeriodicScanPeriodicReportPage> {
  static const _scanIntervalTips =
      '*The Bluetooth Scan Interval shouldn\'t be less than Bluetooth Scan Duration.';
  static const _reportIntervalTips =
      '*The Report Interval shouldn\'t be less than Bluetooth Scan Interval.';

  final _duration = TextEditingController();
  final _interval = TextEditingController();
  final _reportInterval = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    await runWithBleLoading(context, () async {
      final data = await widget.session.protocol.readPeriodicScanPeriodicReportParams();
      if (!mounted || data.data.length < 6) return;
      _duration.text = Lw003V3ParamHelpers.uint16(data.data).toString();
      _interval.text = Lw003V3ParamHelpers.uint16(data.data, offset: 2).toString();
      _reportInterval.text = Lw003V3ParamHelpers.uint16(data.data, offset: 4).toString();
      setState(() {});
    });
  }

  Future<void> _save() async {
    final duration = int.tryParse(_duration.text.trim());
    final interval = int.tryParse(_interval.text.trim());
    final reportInterval = int.tryParse(_reportInterval.text.trim());
    if (duration == null ||
        duration < 3 ||
        duration > 65535 ||
        interval == null ||
        interval < 3 ||
        interval > 65535 ||
        reportInterval == null ||
        reportInterval < 3 ||
        reportInterval > 65535) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Para error!')),
        );
      }
      return;
    }
    if (interval < duration) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Bluetooth scan interval shouldn\'t be less than Bluetooth scan duration',
            ),
          ),
        );
      }
      return;
    }
    if (reportInterval < interval) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Report interval shouldn\'t be less than Bluetooth scan interval'),
          ),
        );
      }
      return;
    }
    await runWithBleLoading(context, () async {
      final ok = await widget.session.protocol.writePeriodicScanPeriodicReportParams([
        ...Lw003V3ParamHelpers.uint16Bytes(duration),
        ...Lw003V3ParamHelpers.uint16Bytes(interval),
        ...Lw003V3ParamHelpers.uint16Bytes(reportInterval),
      ]);
      if (mounted) await saveWithToast(context, () async => ok);
    });
  }

  @override
  void dispose() {
    _duration.dispose();
    _interval.dispose();
    _reportInterval.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DetailScaffold(
      title: 'Periodic Scan & Periodic Report',
      showSave: true,
      onSave: _save,
      body: ListView(
        padding: const EdgeInsets.all(10),
        children: [
          SettingsCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SettingsLabelRow(
                  label: 'Bluetooth Scan Duration',
                  child: SettingsTextField(
                    controller: _duration,
                    hint: '3~65535',
                    suffix: 'S',
                  ),
                ),
                const SizedBox(height: 16),
                SettingsLabelRow(
                  label: 'Bluetooth Scan Interval',
                  child: SettingsTextField(
                    controller: _interval,
                    hint: '3~65535',
                    suffix: 'S',
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  _scanIntervalTips,
                  style: TextStyle(fontSize: 12, color: Color(0xFF333333)),
                ),
                const SizedBox(height: 16),
                SettingsLabelRow(
                  label: 'Report Interval',
                  child: SettingsTextField(
                    controller: _reportInterval,
                    hint: '3~65535',
                    suffix: 'S',
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  _reportIntervalTips,
                  style: TextStyle(fontSize: 12, color: Color(0xFF333333)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class ScanAlwaysTimingReportPage extends StatefulWidget {
  const ScanAlwaysTimingReportPage({super.key, required this.session});
  final Lw003V3DeviceSession session;
  @override
  State<ScanAlwaysTimingReportPage> createState() => _ScanAlwaysTimingReportPageState();
}

class _ScanAlwaysTimingReportPageState extends State<ScanAlwaysTimingReportPage> {
  final _points = <Lw003V3TimePoint>[];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    await runWithBleLoading(context, () async {
      final data = await widget.session.protocol.readScanAlwaysTimingReportTimePoint();
      if (!mounted) return;
      _points
        ..clear()
        ..addAll(Lw003V3DataCodec.decodeScanTimePoints(data.data));
      setState(() {});
    });
  }

  Future<void> _save() async {
    await runWithBleLoading(context, () async {
      final ok = await widget.session.protocol.writeScanAlwaysTimingReportTimePoint(
        Lw003V3DataCodec.encodeScanTimePoints(_points),
      );
      if (mounted) await saveWithToast(context, () async => ok);
    });
  }

  @override
  Widget build(BuildContext context) {
    return DetailScaffold(
      title: 'Scan Always & Timing Report',
      showSave: true,
      onSave: _save,
      body: ListView(
        padding: const EdgeInsets.all(10),
        children: [ScanTimePointListEditor(points: _points)],
      ),
    );
  }
}

class TimingScanTimingReportPage extends StatefulWidget {
  const TimingScanTimingReportPage({super.key, required this.session});
  final Lw003V3DeviceSession session;
  @override
  State<TimingScanTimingReportPage> createState() => _TimingScanTimingReportPageState();
}

class _TimingScanTimingReportPageState extends State<TimingScanTimingReportPage> {
  final _duration = TextEditingController();
  final _scanPoints = <Lw003V3TimePoint>[];
  final _reportPoints = <Lw003V3TimePoint>[];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    await runWithBleLoading(context, () async {
      final api = widget.session.protocol;
      final duration = await api.readTimingScanTimingReportParams();
      final scan = await api.readTimingScanTimingReportScanTimePoint();
      final report = await api.readTimingScanTimingReportReportTimePoint();
      if (!mounted) return;
      _duration.text = Lw003V3ParamHelpers.uint16(duration.data).toString();
      _scanPoints..clear()..addAll(Lw003V3DataCodec.decodeScanTimePoints(scan.data));
      _reportPoints..clear()..addAll(Lw003V3DataCodec.decodeScanTimePoints(report.data));
      setState(() {});
    });
  }

  Future<void> _save() async {
    final duration = int.tryParse(_duration.text.trim());
    if (duration == null || duration < 3 || duration > 65535) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Scan duration must be 3~65535')),
        );
      }
      return;
    }
    await runWithBleLoading(context, () async {
      final api = widget.session.protocol;
      final ok = (await Future.wait([
        api.writeTimingScanTimingReportParams(Lw003V3ParamHelpers.uint16Bytes(duration)),
        api.writeTimingScanTimingReportScanTimePoint(
          Lw003V3DataCodec.encodeScanTimePoints(_scanPoints),
        ),
        api.writeTimingScanTimingReportReportTimePoint(
          Lw003V3DataCodec.encodeScanTimePoints(_reportPoints),
        ),
      ])).every((r) => r);
      if (mounted) await saveWithToast(context, () async => ok);
    });
  }

  @override
  void dispose() {
    _duration.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DetailScaffold(
      title: 'Timing Scan & Timing Report',
      showSave: true,
      onSave: _save,
      body: ListView(
        padding: const EdgeInsets.all(10),
        children: [
          SettingsCard(
            child: SettingsLabelRow(
              label: 'Scan Duration',
              child: SettingsTextField(controller: _duration, hint: '3~65535', suffix: 'S'),
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: Text('Scan Time Points', style: TextStyle(fontWeight: FontWeight.w600)),
          ),
          ScanTimePointListEditor(points: _scanPoints),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: Text('Report Time Points', style: TextStyle(fontWeight: FontWeight.w600)),
          ),
          ScanTimePointListEditor(points: _reportPoints),
        ],
      ),
    );
  }
}

class PeriodicScanTimingReportPage extends StatefulWidget {
  const PeriodicScanTimingReportPage({super.key, required this.session});
  final Lw003V3DeviceSession session;
  @override
  State<PeriodicScanTimingReportPage> createState() => _PeriodicScanTimingReportPageState();
}

class _PeriodicScanTimingReportPageState extends State<PeriodicScanTimingReportPage> {
  static const _scanIntervalTips =
      '*The Bluetooth Scan Interval shouldn\'t be less than Bluetooth Scan Duration.';

  final _duration = TextEditingController();
  final _interval = TextEditingController();
  final _points = <Lw003V3TimePoint>[];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    await runWithBleLoading(context, () async {
      final api = widget.session.protocol;
      final params = await api.readPeriodicScanTimingReportParams();
      final points = await api.readPeriodicScanTimingReportReportTimePoint();
      if (!mounted || params.data.length < 4) return;
      _duration.text = Lw003V3ParamHelpers.uint16(params.data).toString();
      _interval.text = Lw003V3ParamHelpers.uint16(params.data, offset: 2).toString();
      _points..clear()..addAll(Lw003V3DataCodec.decodeScanTimePoints(points.data));
      setState(() {});
    });
  }

  Future<void> _save() async {
    final duration = int.tryParse(_duration.text.trim());
    final interval = int.tryParse(_interval.text.trim());
    if (duration == null ||
        duration < 3 ||
        duration > 65535 ||
        interval == null ||
        interval < 3 ||
        interval > 65535) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Para error!')),
        );
      }
      return;
    }
    if (interval < duration) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Bluetooth scan interval shouldn\'t be less than Bluetooth scan duration',
            ),
          ),
        );
      }
      return;
    }
    await runWithBleLoading(context, () async {
      final api = widget.session.protocol;
      final ok = (await Future.wait([
        api.writePeriodicScanTimingReportParams([
          ...Lw003V3ParamHelpers.uint16Bytes(duration),
          ...Lw003V3ParamHelpers.uint16Bytes(interval),
        ]),
        api.writePeriodicScanTimingReportReportTimePoint(
          Lw003V3DataCodec.encodeScanTimePoints(_points),
        ),
      ])).every((r) => r);
      if (mounted) await saveWithToast(context, () async => ok);
    });
  }

  @override
  void dispose() {
    _duration.dispose();
    _interval.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DetailScaffold(
      title: 'Periodic Scan & Timing Report',
      showSave: true,
      onSave: _save,
      body: ListView(
        padding: const EdgeInsets.all(10),
        children: [
          SettingsCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SettingsLabelRow(
                  label: 'Bluetooth Scan Duration',
                  child: SettingsTextField(
                    controller: _duration,
                    hint: '3~65535',
                    suffix: 'S',
                  ),
                ),
                const SizedBox(height: 16),
                SettingsLabelRow(
                  label: 'Bluetooth Scan Interval',
                  child: SettingsTextField(
                    controller: _interval,
                    hint: '3~65535',
                    suffix: 'S',
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  _scanIntervalTips,
                  style: TextStyle(fontSize: 12, color: Color(0xFF333333)),
                ),
              ],
            ),
          ),
          SettingsCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Report Time Point',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                    color: Color(0xFF333333),
                  ),
                ),
                const SizedBox(height: 8),
                ScanTimePointListEditor(points: _points),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
