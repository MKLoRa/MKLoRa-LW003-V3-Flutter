import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../ble/lw003v3.dart';
import '../../viewmodels/ble_scan_view_model.dart';

class DecoderPage extends StatefulWidget {
  const DecoderPage({super.key, this.session});

  final Lw003V3DeviceSession? session;

  @override
  State<DecoderPage> createState() => _DecoderPageState();
}

class _DecoderPageState extends State<DecoderPage> {
  final _hexController = TextEditingController();
  final _portController = TextEditingController(text: '8');
  final _resultController = TextEditingController();
  WebViewController? _webController;
  var _htmlReady = false;
  var _decoding = false;

  @override
  void initState() {
    super.initState();
    _initWebView();
  }

  Future<void> _initWebView() async {
    var html = await rootBundle.loadString('assets/decoder/decoder.html');
    if (widget.session != null) {
      html = await _injectPayloadFlags(html);
    }
    html = '$html<script>function Decoder(hexStr,fPort){var bytes=[];for(var i=0;i<hexStr.length;i+=2){bytes.push(parseInt(hexStr.substr(i,2),16));}return JSON.stringify(decodeUplink({bytes:bytes,fPort:parseInt(fPort)}));}</script>';
    final controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageFinished: (_) {
            if (mounted) setState(() => _htmlReady = true);
          },
        ),
      )
      ..loadHtmlString(html);
    if (mounted) {
      setState(() => _webController = controller);
    }
  }

  Future<String> _injectPayloadFlags(String html) async {
    final api = widget.session!.protocol;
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
        // Keep default flag when read fails (e.g. not connected).
      }
    }
    return updated;
  }

  Future<void> _decode() async {
    final hex = _hexController.text.replaceAll(RegExp(r'\s+'), '');
    final port = int.tryParse(_portController.text.trim());
    if (hex.isEmpty || port == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please input raw data and port')),
      );
      return;
    }
    if (!_htmlReady || _webController == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Decoder is loading, please wait')),
      );
      return;
    }
    setState(() => _decoding = true);
    try {
      final raw = await _webController!.runJavaScriptReturningResult(
        'Decoder("$hex",$port)',
      );
      var text = raw.toString();
      if (text.startsWith('"') && text.endsWith('"')) {
        text = jsonDecode(text) as String;
      }
      _resultController.text = const JsonEncoder.withIndent('  ').convert(jsonDecode(text));
    } catch (e) {
      _resultController.text = 'Decode failed: $e';
    } finally {
      if (mounted) setState(() => _decoding = false);
    }
  }

  @override
  void dispose() {
    _hexController.dispose();
    _portController.dispose();
    _resultController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: BleScanViewModel.titleBarColor,
      appBar: AppBar(
        backgroundColor: BleScanViewModel.titleBarColor,
        foregroundColor: Colors.white,
        title: const Text('Decoder'),
      ),
      body: ColoredBox(
        color: Colors.white,
        child: ListView(
          padding: const EdgeInsets.all(12),
          children: [
            TextField(
              controller: _hexController,
              decoration: const InputDecoration(labelText: 'Raw Data (hex)'),
              maxLines: 3,
            ),
            TextField(
              controller: _portController,
              decoration: const InputDecoration(labelText: 'FPort'),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: _decoding ? null : _decode,
              child: Text(_decoding ? 'Decoding...' : 'Decode'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _resultController,
              readOnly: true,
              maxLines: 12,
              decoration: const InputDecoration(
                labelText: 'Result',
                border: OutlineInputBorder(),
              ),
            ),
            if (_webController != null)
              SizedBox(
                height: 0,
                child: WebViewWidget(controller: _webController!),
              ),
          ],
        ),
      ),
    );
  }
}
