import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:nordic_dfu/nordic_dfu.dart';

class Lw004PbDfuException implements Exception {
  Lw004PbDfuException(this.message);

  final String message;

  @override
  String toString() => message;
}

class Lw004PbDfuService {
  Lw004PbDfuService._();

  static Future<void> start({
    required String address,
    required String filePath,
    void Function(String status)? onStatus,
    void Function(int percent)? onProgress,
  }) async {
    final completer = Completer<void>();
    var connectAttempts = 0;
    var finished = false;

    void finishError(Object error) {
      if (finished) return;
      finished = true;
      if (!completer.isCompleted) {
        completer.completeError(error);
      }
    }

    void finishSuccess() {
      if (finished) return;
      finished = true;
      if (!completer.isCompleted) {
        completer.complete();
      }
    }

    onStatus?.call('Waiting...');
    debugPrint('[LW004PB DFU] start address=$address file=$filePath');

    final androidParameters = Platform.isAndroid
        ? const AndroidParameters(
            keepBond: false,
            disableNotification: true,
            startAsForegroundService: false,
            disableMtuRequest: true,
          )
        : const AndroidParameters();

    NordicDfu()
        .startDfu(
          address,
          filePath,
          darwinParameters: Platform.isIOS
              ? const DarwinParameters(
                  forceScanningForNewAddressInLegacyDfu: true,
                  alternativeAdvertisingNameEnabled: true,
                )
              : const DarwinParameters(),
          androidParameters: androidParameters,
          dfuEventHandler: DfuEventHandler(
            onDeviceConnecting: (_) {
              connectAttempts++;
              onStatus?.call('Connecting...');
              if (connectAttempts > 3) {
                onStatus?.call('Error:DFU Failed');
                NordicDfu().abortDfu();
                finishError(Lw004PbDfuException('Error:DFU Failed'));
              }
            },
            onDfuProcessStarting: (_) => onStatus?.call('DfuProcessStarting...'),
            onEnablingDfuMode: (_) => onStatus?.call('EnablingDfuMode...'),
            onFirmwareValidating: (_) => onStatus?.call('FirmwareValidating...'),
            onProgressChanged: (_, percent, _, _, _, _) {
              onProgress?.call(percent);
              onStatus?.call('Progress:$percent%');
            },
            onDfuAborted: (_) {
              onStatus?.call('DfuAborted...');
              finishError(Lw004PbDfuException('DfuAborted'));
            },
            onError: (_, _, _, message) {
              debugPrint('[LW004PB DFU] error: $message');
              finishError(
                Lw004PbDfuException(
                  message.isEmpty ? 'Opps!DFU Failed. Please try again!' : message,
                ),
              );
            },
            onDfuCompleted: (_) => finishSuccess(),
          ),
        )
        .then((_) => finishSuccess())
        .catchError((Object error) {
      debugPrint('[LW004PB DFU] startDfu failed: $error');
      if (error is Lw004PbDfuException) {
        finishError(error);
      } else if (error is PlatformException) {
        finishError(Lw004PbDfuException(error.message ?? 'Opps!DFU Failed. Please try again!'));
      } else {
        finishError(Lw004PbDfuException('Opps!DFU Failed. Please try again!'));
      }
    });

    return completer.future;
  }
}
