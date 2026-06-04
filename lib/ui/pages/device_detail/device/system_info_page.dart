import 'dart:async';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../ble/lw003v3.dart';
import '../../../../dfu/lw003v3_dfu_coordinator.dart';
import '../../../../dfu/lw003v3_dfu_service.dart';
import '../../../../dfu/lw003v3_dfu_utils.dart';
import '../../../../ui/theme/device_detail_theme.dart';
import '../../../../ui/widgets/ble_loading_overlay.dart';
import '../../../../ui/widgets/common_confirm_dialog.dart';
import '../../../../ui/widgets/device_detail/settings_widgets.dart';
import '../../../../ui/widgets/dfu_progress_dialog.dart';
import '../../../../viewmodels/ble_scan_view_model.dart';
import 'log_data_page.dart';
import 'self_test_page.dart';

enum SystemInfoDfuResult {
  success,
  failed,
}

class SystemInfoPage extends StatefulWidget {
  const SystemInfoPage({super.key, required this.session});

  final Lw003V3DeviceSession session;

  @override
  State<SystemInfoPage> createState() => _SystemInfoPageState();
}

class _SystemInfoPageState extends State<SystemInfoPage> {
  String _softwareVersion = '-';
  String _firmware = '-';
  String _hardware = '-';
  String _manufacturer = '-';
  String _model = '-';
  String _mac = '-';
  String _batteryVoltage = '-';
  String _bleAdv = '-';
  String _bleScan = '-';
  String _lora = '-';
  var _dfuRunning = false;
  int _selfTestTapCount = 0;
  int _selfTestLastTapMs = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    await runWithBleLoading(context, () async {
      final api = widget.session.protocol;
      final gatt = widget.session.deviceInfoApi;
      final gattResults = await Future.wait([
        gatt.readSoftwareRevision(),
        gatt.readFirmwareRevision(),
        gatt.readHardwareRevision(),
        gatt.readManufacturerName(),
        gatt.readModelNumber(),
      ]);
      final paramResults = await Future.wait([
        api.readChipMac(),
        api.readBatteryPower(),
        api.readBatteryExpend(),
      ]);
      if (!mounted) return;
      final expend = Lw003V3ParamHelpers.decodeBatteryExpend(paramResults[2].data);
      setState(() {
        _softwareVersion = _orDash(gattResults[0]);
        _firmware = _orDash(gattResults[1]);
        _hardware = _orDash(gattResults[2]);
        _manufacturer = _orDash(gattResults[3]);
        _model = _orDash(gattResults[4]);
        _mac = Lw003V3ParamHelpers.formatMac(paramResults[0].data);
        if (_mac.isEmpty) _mac = '-';
        _batteryVoltage = Lw003V3ParamHelpers.formatBatteryVoltage(paramResults[1].data);
        _bleAdv = expend?.bleAdv ?? '-';
        _bleScan = expend?.bleScan ?? '-';
        _lora = expend?.lora ?? '-';
      });
    });
  }

  String _orDash(String value) => value.isEmpty ? '-' : value;

  Future<String> _injectDecoderFlags(String html) async {
    final api = widget.session.protocol;
    final keys = <MapEntry<Lw003V3ParamKey, String>>[
      MapEntry(Lw003V3ParamKey.payloadIbeaconContent, 'iBeaconFlag'),
      MapEntry(Lw003V3ParamKey.payloadEddystoneUidContent, 'EddystoneUIDFlag'),
      MapEntry(Lw003V3ParamKey.payloadEddystoneUrlContent, 'EddystoneURLFlag'),
      MapEntry(Lw003V3ParamKey.payloadEddystoneTlmContent, 'EddystoneTLMFlag'),
      MapEntry(Lw003V3ParamKey.payloadBxpIbeaconContent, 'BXPiBeaconFlag'),
      MapEntry(Lw003V3ParamKey.payloadBxpDeviceInfoContent, 'BXPDeviceInfoFlag'),
      MapEntry(Lw003V3ParamKey.payloadBxpAccContent, 'BXPACCFlag'),
      MapEntry(Lw003V3ParamKey.payloadBxpThContent, 'BXPTHFlag'),
      MapEntry(Lw003V3ParamKey.payloadBxpButtonContent, 'BXPButtonFlag'),
      MapEntry(Lw003V3ParamKey.payloadBxpTagContent, 'BXPTagFlag'),
      MapEntry(Lw003V3ParamKey.payloadOtherContent, 'OtherTypeFlag'),
    ];
    var updated = html;
    for (final entry in keys) {
      try {
        final result = await api.readPayloadParam(entry.key);
        final flag = Lw003V3DataCodec.decodePayloadFlag(result.data);
        updated = updated.replaceFirst(
          RegExp('var ${entry.value} = 0x[0-9A-Fa-f]+;'),
          'var ${entry.value} = 0x${flag.toRadixString(16).toUpperCase()};',
        );
      } catch (_) {
        // Keep default flag when read fails.
      }
    }
    return updated;
  }

  void _onHiddenSelfTestTap() {
    final now = DateTime.now().millisecondsSinceEpoch;
    if (now - _selfTestLastTapMs > 500) {
      _selfTestTapCount = 0;
      _selfTestLastTapMs = now;
    } else {
      _selfTestTapCount++;
      if (_selfTestTapCount == 2) {
        _selfTestTapCount = 0;
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => SelfTestPage(session: widget.session),
          ),
        );
      }
    }
  }

  void _openDebuggerMode() {
    if (_mac == '-' || _mac.isEmpty) return;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => LogDataPage(
          session: widget.session,
          deviceMac: _mac,
        ),
      ),
    );
  }

  Future<void> _exportDecoder() async {
    await runWithBleLoading(context, () async {
      var html = await rootBundle.loadString('assets/decoder/decoder.html');
      html = await _injectDecoderFlags(html);
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/LW003-B_V3_Decoder.html');
      await file.writeAsString(html);
      if (!mounted) return;
      await Lw003V3ShareGuard.share(
        ShareParams(
          files: [XFile(file.path)],
          subject: 'LW003-B_V3 Decoder',
          text: 'LW003-B_V3 Decoder',
        ),
      );
    });
  }

  Future<void> _updateFirmware() async {
    if (_dfuRunning || _mac == '-' || _mac.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Para error!')),
        );
      }
      return;
    }

    final picked = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['zip'],
      withData: true,
    );
    if (!mounted || picked == null) return;

    late final String firmwarePath;
    try {
      firmwarePath = await lw003v3PrepareDfuFirmwarePath(picked.files.single);
    } on Lw003V3DfuFileException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error.message)),
        );
      }
      return;
    }

    final dfuAddress = lw003v3DfuDeviceAddress(
      deviceInfo: widget.session.deviceInfo,
      chipMac: _mac,
    );

    setState(() => _dfuRunning = true);
    DfuProgressHandle? progress;
    try {
      Lw003V3DfuCoordinator.begin(mac: _mac);
      await widget.session.disconnect();
      if (!mounted) return;

      progress = await showDfuProgressDialog(context);
      await Lw003V3DfuService.start(
        address: dfuAddress,
        filePath: firmwarePath,
        onStatus: progress.update,
      );

      if (!mounted) return;
      closeDfuProgressDialog(context);
      await showCommonConfirmDialog(
        context: context,
        title: 'Update Firmware',
        message: 'Update firmware successfully!\nPlease reconnect the device.',
        confirmText: 'OK',
        actionColor: BleScanViewModel.titleBarColor,
        barrierDismissible: false,
        showCancel: false,
      );
      if (mounted) {
        Navigator.of(context).pop(SystemInfoDfuResult.success);
      }
    } on Lw003V3DfuException catch (error) {
      if (mounted) {
        closeDfuProgressDialog(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error.message)),
        );
        Navigator.of(context).pop(SystemInfoDfuResult.failed);
      }
    } catch (error) {
      if (mounted) {
        closeDfuProgressDialog(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              error is Lw003V3DfuException
                  ? error.message
                  : 'Opps!DFU Failed. Please try again!',
            ),
          ),
        );
        Navigator.of(context).pop(SystemInfoDfuResult.failed);
      }
    } finally {
      Lw003V3DfuCoordinator.end();
      if (mounted) {
        setState(() => _dfuRunning = false);
      }
    }
  }

  Widget _infoLine(String label, String value, {Widget? trailing}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: DeviceDetailTheme.textPrimary,
              ),
            ),
          ),
          if (trailing != null) ...[
            Text(
              value,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: DeviceDetailTheme.textPrimary,
              ),
            ),
            const SizedBox(width: 8),
            trailing,
          ] else
            Flexible(
              child: Text(
                value,
                textAlign: TextAlign.end,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: DeviceDetailTheme.textPrimary,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _infoCard(List<Widget> lines) {
    return SettingsCard(
      margin: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < lines.length; i++) ...[
            if (i > 0) const SettingsDivider(),
            lines[i],
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return DetailScaffold(
      title: 'Device Information',
      body: ListView(
        padding: const EdgeInsets.all(10),
        children: [
          _infoCard([
            _infoLine('Software Version', _softwareVersion),
            _infoLine(
              'Firmware Version',
              _firmware,
              trailing: BlueValueButton(
                text: 'DFU',
                minWidth: 70,
                onTap: _dfuRunning ? null : _updateFirmware,
              ),
            ),
            _infoLine('Hardware Version', _hardware),
          ]),
          _infoCard([
            _infoLine('Battery Voltage', _batteryVoltage),
          ]),
          _infoCard([
            _infoLine('Mac Address', _mac),
            _infoLine('Product Model', _model),
            _infoLine('Manufacturer', _manufacturer),
          ]),
          _infoCard([
            _infoLine('BLE ADV', _bleAdv),
            _infoLine('BLE SCAN', _bleScan),
            _infoLine('LoRa', _lora),
          ]),
          SettingsCard(
            child: SettingsNavRow(
              title: 'Debugger Mode',
              onTap: _openDebuggerMode,
            ),
          ),
          SettingsCard(
            child: SettingsNavRow(
              title: 'Decoder Export',
              onTap: _exportDecoder,
            ),
          ),
          GestureDetector(
            onTap: _onHiddenSelfTestTap,
            behavior: HitTestBehavior.opaque,
            child: const SizedBox(height: 200),
          ),
        ],
      ),
    );
  }
}
