import 'dart:async';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../../../../ble/lw004pb_device_session.dart';
import '../../../../ble/lw004pb_param_helpers.dart';
import '../../../../ble/lw004pb_protocol_named_api.dart';
import '../../../../dfu/lw004pb_dfu_coordinator.dart';
import '../../../../dfu/lw004pb_dfu_service.dart';
import '../../../../dfu/lw004pb_dfu_utils.dart';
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

  final Lw004PbDeviceSession session;

  @override
  State<SystemInfoPage> createState() => _SystemInfoPageState();
}

class _SystemInfoPageState extends State<SystemInfoPage> {
  String _manufacturer = '-';
  String _firmware = '-';
  String _hardware = '-';
  String _model = '-';
  String _mac = '-';
  String _battery = '-';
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
      final manufacturer = await gatt.readManufacturerName();
      final firmware = await gatt.readFirmwareRevision();
      final hardware = await gatt.readHardwareRevision();
      final model = await gatt.readModelNumber();
      final mac = await api.readChipMac();
      final battery = await api.readBatteryPower();
      if (!mounted) return;
      setState(() {
        _manufacturer = manufacturer.isEmpty ? '-' : manufacturer;
        _firmware = firmware.isEmpty ? '-' : firmware;
        _hardware = hardware.isEmpty ? '-' : hardware;
        _model = model.isEmpty ? '-' : model;
        _mac = Lw004PbParamHelpers.formatMac(mac.data);
        if (_mac.isEmpty) _mac = '-';
        if (battery.data.length >= 2) {
          _battery = '${Lw004PbParamHelpers.uint16(battery.data)}mV';
        }
      });
    });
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
      firmwarePath = await lw004pbPrepareDfuFirmwarePath(picked.files.single);
    } on Lw004PbDfuFileException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error.message)),
        );
      }
      return;
    }

    final dfuAddress = lw004pbDfuDeviceAddress(
      deviceInfo: widget.session.deviceInfo,
      chipMac: _mac,
    );

    setState(() => _dfuRunning = true);
    DfuProgressHandle? progress;
    try {
      Lw004PbDfuCoordinator.begin(mac: _mac);
      await widget.session.disconnect();

      progress = await showDfuProgressDialog(context);
      await Lw004PbDfuService.start(
        address: dfuAddress,
        filePath: firmwarePath,
        onStatus: progress.update,
      );

      if (!mounted) return;
      closeDfuProgressDialog(context);
      await showCommonConfirmDialog(
        context: context,
        message: 'Update firmware successfully!\nPlease reconnect the device.',
        confirmText: 'OK',
        actionColor: BleScanViewModel.titleBarColor,
        barrierDismissible: false,
        showCancel: false,
      );
      if (mounted) {
        Navigator.of(context).pop(SystemInfoDfuResult.success);
      }
    } on Lw004PbDfuException catch (error) {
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
              error is Lw004PbDfuException
                  ? error.message
                  : 'Opps!DFU Failed. Please try again!',
            ),
          ),
        );
        Navigator.of(context).pop(SystemInfoDfuResult.failed);
      }
    } finally {
      Lw004PbDfuCoordinator.end();
      if (mounted) {
        setState(() => _dfuRunning = false);
      }
    }
  }

  Widget _infoRow(String label, String value, {Widget? trailing}) {
    return SettingsCard(
      child: Row(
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
          if (trailing == null)
            Expanded(
              child: Text(
                value,
                textAlign: TextAlign.end,
                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
              ),
            )
          else ...[
            Text(
              value,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
            ),
            const SizedBox(width: 8),
            trailing,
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
          _infoRow('Manufacturer', _manufacturer),
          _infoRow(
            'Firmware Version',
            _firmware,
            trailing: SizedBox(
              width: 70,
              height: 40,
              child: ElevatedButton(
                onPressed: _dfuRunning ? null : _updateFirmware,
                style: ElevatedButton.styleFrom(
                  backgroundColor: DeviceDetailTheme.primary,
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.zero,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                ),
                child: const Text('DFU', style: TextStyle(fontSize: 15)),
              ),
            ),
          ),
          _infoRow('Hardware Version', _hardware),
          _infoRow('Product Model', _model),
          _infoRow('MAC Address', _mac),
          _infoRow('Battery', _battery),
          SettingsCard(
            child: SettingsNavRow(
              title: 'Debugger Mode',
              onTap: _openDebuggerMode,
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
