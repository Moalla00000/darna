import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Manages in-memory session authentication for Darna.
///
/// Authentication state is stored purely in runtime memory and is NEVER
/// persisted to disk, SharedPreferences, or secure storage. It automatically
/// resets whenever the application process terminates or restarts.
class SessionAuthService {
  static final SessionAuthService _instance = SessionAuthService._internal();
  factory SessionAuthService() => _instance;
  SessionAuthService._internal();

  static const int maxFailedAttempts = 5;
  static const Duration lockoutDuration = Duration(seconds: 30);

  bool _isAuthenticated = false;
  int _failedAttempts = 0;
  DateTime? _lockoutUntil;
  DateTime Function() _nowProvider = DateTime.now;

  /// Whether the user has authenticated with the PIN during the current app session.
  bool get isAuthenticated => _isAuthenticated;

  void _clearExpiredLockout() {
    if (_lockoutUntil != null && !_nowProvider().isBefore(_lockoutUntil!)) {
      _lockoutUntil = null;
      _failedAttempts = 0;
    }
  }

  /// Whether PIN entry is currently locked out due to repeated failed attempts.
  bool get isLockedOut {
    _clearExpiredLockout();
    return _lockoutUntil != null;
  }

  /// Remaining lockout duration, or [Duration.zero] if not locked out.
  Duration get lockoutRemaining {
    _clearExpiredLockout();
    if (_lockoutUntil == null) return Duration.zero;
    return _lockoutUntil!.difference(_nowProvider());
  }

  /// Number of consecutive failed PIN attempts in the current window.
  int get failedAttempts {
    _clearExpiredLockout();
    return _failedAttempts;
  }

  /// Remaining attempts before temporary lockout triggers.
  int get remainingAttempts {
    _clearExpiredLockout();
    return (maxFailedAttempts - _failedAttempts).clamp(0, maxFailedAttempts);
  }

  /// Marks the current session as authenticated.
  void markAuthenticated() {
    _isAuthenticated = true;
    _failedAttempts = 0;
    _lockoutUntil = null;
  }

  /// Resets session authentication and lockout state (used for testing or explicit lock).
  void resetSession() {
    _isAuthenticated = false;
    _failedAttempts = 0;
    _lockoutUntil = null;
  }

  /// Testing hook: override the clock used for lockout calculations.
  void setTestNowProvider(DateTime Function()? provider) {
    _nowProvider = provider ?? DateTime.now;
  }

  // Testing hook: allow unit tests to mock or set the PIN directly without loading files.
  bool _hasTestPinOverride = false;
  String? _testPinOverride;

  void setTestPin(String? pin) {
    _hasTestPinOverride = true;
    _testPinOverride = pin;
  }

  void clearTestPinOverride() {
    _hasTestPinOverride = false;
    _testPinOverride = null;
  }

  /// Validates and returns the configured 4-digit PIN from .env.
  /// Returns null if missing, empty, or not strictly 4 numeric digits.
  String? get configuredPin {
    if (_hasTestPinOverride) {
      if (_testPinOverride == null) return null;
      final pin = _testPinOverride!.trim();
      return RegExp(r'^\d{4}$').hasMatch(pin) ? pin : null;
    }

    if (!dotenv.isInitialized) return null;

    final raw = dotenv.env['DOOR_PIN']?.trim();
    if (raw == null || raw.isEmpty) return null;
    if (RegExp(r'^\d{4}$').hasMatch(raw)) {
      return raw;
    }
    return null;
  }

  /// Whether a valid 4-digit numeric PIN is configured in the environment.
  bool get isPinConfigured => configuredPin != null;

  /// Verifies an entered PIN against the configured PIN.
  /// Fails safely (returns false) if the PIN is not properly configured or locked out.
  bool verifyPin(String enteredPin) {
    if (isLockedOut) return false;
    final validPin = configuredPin;
    if (validPin == null) return false;
    if (validPin == enteredPin) {
      _failedAttempts = 0;
      _lockoutUntil = null;
      return true;
    }
    _failedAttempts++;
    if (_failedAttempts >= maxFailedAttempts) {
      _lockoutUntil = _nowProvider().add(lockoutDuration);
    }
    return false;
  }
}
