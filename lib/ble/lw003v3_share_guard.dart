import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:share_plus/share_plus.dart';

/// Suppresses device-detail disconnect navigation while sharing.
///
/// On Android, [SharePlus.instance.share] often completes when the user picks
/// Gmail, before the app is paused. Releasing the guard immediately lets a
/// background BLE disconnect run [DeviceDetailPage] navigation.
class Lw003V3ShareGuard with WidgetsBindingObserver {
  Lw003V3ShareGuard._();

  static final Lw003V3ShareGuard _instance = Lw003V3ShareGuard._();

  static bool get isActive => _instance._active;

  static final Set<VoidCallback> _releaseListeners = {};

  static void addReleaseListener(VoidCallback listener) {
    _releaseListeners.add(listener);
  }

  static void removeReleaseListener(VoidCallback listener) {
    _releaseListeners.remove(listener);
  }

  bool _active = false;
  bool _leftAppDuringShare = false;
  bool _awaitingResume = false;
  bool _observerAttached = false;
  Timer? _releaseTimer;

  static Future<ShareResult> share(ShareParams params) => _instance._share(params);

  void _attachObserver() {
    if (_observerAttached) {
      return;
    }
    WidgetsBinding.instance.addObserver(_instance);
    _observerAttached = true;
  }

  Future<ShareResult> _share(ShareParams params) async {
    _attachObserver();
    _cancelReleaseTimer();
    _active = true;
    _leftAppDuringShare = false;
    _awaitingResume = false;
    try {
      final result = await SharePlus.instance.share(params);
      _scheduleReleaseAfterShareSheet();
      return result;
    } catch (error) {
      _release();
      rethrow;
    }
  }

  void _scheduleReleaseAfterShareSheet() {
    _awaitingResume = true;
    _cancelReleaseTimer();
    _releaseTimer = Timer(const Duration(milliseconds: 400), () {
      if (!_active || !_awaitingResume) {
        return;
      }
      if (!_leftAppDuringShare &&
          WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed) {
        _release();
      }
    });
  }

  void _cancelReleaseTimer() {
    _releaseTimer?.cancel();
    _releaseTimer = null;
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!_active) {
      return;
    }
    if (state == AppLifecycleState.paused || state == AppLifecycleState.inactive) {
      _leftAppDuringShare = true;
      _cancelReleaseTimer();
      return;
    }
    if (_awaitingResume && state == AppLifecycleState.resumed) {
      _release();
    }
  }

  void _release() {
    _cancelReleaseTimer();
    _active = false;
    _leftAppDuringShare = false;
    _awaitingResume = false;
    for (final listener in _releaseListeners.toList()) {
      listener();
    }
  }
}
