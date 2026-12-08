import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Backend modes supported by the mobile app:
/// - [standalone]: Existing Railway Go backend (/api/v1) with geofencing & AI/Voice
/// - [brandhrms]: BrandHRMS company backend (/server/api) in Phase 1A mode
enum BackendMode {
  standalone('standalone'),
  brandhrms('brandhrms');

  const BackendMode(this.code);
  final String code;

  static BackendMode fromCode(String? raw) {
    if (raw == null) return BackendMode.standalone;
    switch (raw.trim().toLowerCase()) {
      case 'brandhrms':
      case 'hrms':
      case 'sandbox':
        return BackendMode.brandhrms;
      default:
        return BackendMode.standalone;
    }
  }
}

/// Manages active backend selection, compile-time overrides, and mode feature flags.
class BackendConfig extends ChangeNotifier {
  BackendConfig._internal();
  static final BackendConfig instance = BackendConfig._internal();

  static const String _prefModeKey = 'active_backend_mode';

  static const String envBackendMode = String.fromEnvironment('BACKEND_MODE');
  static const String envLockMode = String.fromEnvironment('LOCK_MODE');
  static const String hrmsBaseUrl = String.fromEnvironment(
    'HRMS_BASE_URL',
    defaultValue: 'https://sandboxapi.brandhrms.com/server/api',
  );
  static const String hrmsPortalUrl = String.fromEnvironment(
    'HRMS_PORTAL_URL',
    defaultValue: 'https://sandbox.brandhrms.com',
  );

  BackendMode _mode = envBackendMode.isNotEmpty
      ? BackendMode.fromCode(envBackendMode)
      : BackendMode.standalone;

  BackendMode get mode => _mode;
  bool get isStandalone => _mode == BackendMode.standalone;
  bool get isBrandHrms => _mode == BackendMode.brandhrms;

  /// When `LOCK_MODE=true` is passed via `--dart-define`, the Login mode toggle is hidden.
  bool get showLoginModeToggle => envLockMode.trim().toLowerCase() != 'true';

  bool get supportsGeofencing => isStandalone;
  bool get supportsLocationMonitor => isStandalone;
  bool get supportsLeaveApplyInApp => true;
  bool get supportsVoiceAndBot => isStandalone;
  bool get supportsCheckInOut => true;
  bool get supportsHrmsModules => false;
  bool get allowsPasswordRemember => isStandalone;

  /// Loads persisted mode when not locked by compile-time `--dart-define`.
  Future<void> init() async {
    if (!showLoginModeToggle && envBackendMode.isNotEmpty) {
      _mode = BackendMode.fromCode(envBackendMode);
      notifyListeners();
      return;
    }
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getString(_prefModeKey);
      if (saved != null && saved.isNotEmpty) {
        _mode = BackendMode.fromCode(saved);
        notifyListeners();
      }
    } catch (_) {}
  }

  /// Switches backend mode and clears prior session/caches before notifying listeners.
  Future<void> setMode(
    BackendMode nextMode, {
    Future<void> Function()? onBeforeSwitch,
  }) async {
    if (_mode == nextMode) return;
    if (onBeforeSwitch != null) {
      await onBeforeSwitch();
    }
    _mode = nextMode;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_prefModeKey, nextMode.code);
    } catch (_) {}
    notifyListeners();
  }

  /// Test helper to switch mode synchronously without disk I/O.
  @visibleForTesting
  void setModeForTest(BackendMode mode) {
    _mode = mode;
    notifyListeners();
  }
}
