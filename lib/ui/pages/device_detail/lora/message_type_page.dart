import 'package:flutter/material.dart';

import '../../../../ble/lw003v3.dart';
import '../../../widgets/ble_loading_overlay.dart';
import '../../../widgets/device_detail/bottom_picker_dialog.dart';
import '../../../widgets/device_detail/settings_widgets.dart';
import '../device_detail_utils.dart';

class MessageTypePage extends StatefulWidget {
  const MessageTypePage({super.key, required this.session});

  final Lw003V3DeviceSession session;

  @override
  State<MessageTypePage> createState() => _MessageTypePageState();
}

class _MessageTypePageState extends State<MessageTypePage> {
  static const _payloadTypes = ['Unconfirmed', 'Confirmed'];
  static const _retransTimes = ['0', '1', '2', '3'];

  Lw003V3PayloadConfig _beacon = const Lw003V3PayloadConfig(confirmed: false, retransIndex: 0);
  Lw003V3PayloadConfig _event = const Lw003V3PayloadConfig(confirmed: false, retransIndex: 0);
  Lw003V3PayloadConfig _deviceInfo = const Lw003V3PayloadConfig(confirmed: false, retransIndex: 0);
  Lw003V3PayloadConfig _heartbeat = const Lw003V3PayloadConfig(confirmed: false, retransIndex: 0);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    await runWithBleLoading(context, () async {
      final api = widget.session.protocol;
      final results = await Future.wait([
        api.readBeaconPayloadSettings(),
        api.readEventPayloadSettings(),
        api.readDeviceInfoPayloadSettings(),
        api.readHeartbeatPayloadSettings(),
      ]);
      if (!mounted) return;
      setState(() {
        _beacon = Lw003V3PayloadConfig.fromBytes(results[0].data);
        _event = Lw003V3PayloadConfig.fromBytes(results[1].data);
        _deviceInfo = Lw003V3PayloadConfig.fromBytes(results[2].data);
        _heartbeat = Lw003V3PayloadConfig.fromBytes(results[3].data);
      });
    });
  }

  Future<void> _save() async {
    await runWithBleLoading(context, () async {
      final api = widget.session.protocol;
      final ok = (await Future.wait([
        api.writeBeaconPayloadSettings(_beacon.toBytes()),
        api.writeEventPayloadSettings(_event.toBytes()),
        api.writeDeviceInfoPayloadSettings(_deviceInfo.toBytes()),
        api.writeHeartbeatPayloadSettings(_heartbeat.toBytes()),
      ])).every((r) => r);
      if (mounted) await saveWithToast(context, () async => ok);
    });
  }

  Future<void> _pickPayloadType(
    Lw003V3PayloadConfig config,
    void Function(Lw003V3PayloadConfig) update,
  ) async {
    final index = await showBottomPicker(
      context: context,
      options: _payloadTypes,
      selectedIndex: config.confirmed ? 1 : 0,
    );
    if (index == null) return;
    update(
      Lw003V3PayloadConfig(
        confirmed: index == 1,
        retransIndex: config.retransIndex,
      ),
    );
    setState(() {});
  }

  Future<void> _pickRetrans(
    Lw003V3PayloadConfig config,
    void Function(Lw003V3PayloadConfig) update,
  ) async {
    final index = await showBottomPicker(
      context: context,
      options: _retransTimes,
      selectedIndex: config.retransIndex.clamp(0, 3),
    );
    if (index == null) return;
    update(
      Lw003V3PayloadConfig(
        confirmed: config.confirmed,
        retransIndex: index,
      ),
    );
    setState(() {});
  }

  Widget _section({
    required String payloadTypeLabel,
    required Lw003V3PayloadConfig config,
    required void Function(Lw003V3PayloadConfig) update,
  }) {
    return SettingsCard(
      child: Column(
        children: [
          SettingsLabelRow(
            label: payloadTypeLabel,
            child: BlueValueButton(
              text: _payloadTypes[config.confirmed ? 1 : 0],
              onTap: () => _pickPayloadType(config, update),
            ),
          ),
          if (config.confirmed) ...[
            const SizedBox(height: 12),
            SettingsLabelRow(
              label: 'Max Retransmission Times',
              child: BlueValueButton(
                text: _retransTimes[config.retransIndex.clamp(0, 3)],
                onTap: () => _pickRetrans(config, update),
              ),
            ),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return DetailScaffold(
      title: 'Message Type Settings',
      showSave: true,
      onSave: _save,
      body: ListView(
        padding: const EdgeInsets.all(10),
        children: [
          _section(
            payloadTypeLabel: 'Beacon Payload Type',
            config: _beacon,
            update: (v) => _beacon = v,
          ),
          _section(
            payloadTypeLabel: 'Event Payload Type',
            config: _event,
            update: (v) => _event = v,
          ),
          _section(
            payloadTypeLabel: 'Device Information Payload Type',
            config: _deviceInfo,
            update: (v) => _deviceInfo = v,
          ),
          _section(
            payloadTypeLabel: 'Heartbeat Payload Type',
            config: _heartbeat,
            update: (v) => _heartbeat = v,
          ),
        ],
      ),
    );
  }
}
