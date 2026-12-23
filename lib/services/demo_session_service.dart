import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/auth_model.dart';

/// Manages local Demo Mode sessions separately from production authentication.
///
/// NOTE: Demo role selection is strictly for local exploration and sample data.
/// It is NOT a security boundary and must never grant access to private
/// user records.
class DemoSessionService {
  static final DemoSessionService instance = DemoSessionService._internal();
  DemoSessionService._internal();

  static const String keyDemoSessionActive = 'demo_session_active';
  static const String keyDemoSessionRole = 'demo_session_role';

  // Legacy phone-OTP keys cleared during logout and never used to bypass login.
  static const String _legacyAuthPhoneKey = 'auth_phone';
  static const String _legacyAuthUidKey = 'auth_uid';
  static const String _legacyAuthLoggedInKey = 'auth_logged_in';

  /// Reads an active demo session role from SharedPreferences, or returns null
  /// on first launch or after logout.
  UserRole? readSavedDemoRole(SharedPreferences prefs) {
    final isActive = prefs.getBool(keyDemoSessionActive) ?? false;
    if (!isActive) return null;

    final roleName = prefs.getString(keyDemoSessionRole);
    if (roleName == null || roleName.isEmpty) return null;

    for (final role in UserRole.values) {
      if (role.name == roleName) {
        return role;
      }
    }
    return null;
  }

  /// Persists the selected demo role for the active demo session.
  Future<void> startDemoSession(UserRole role) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(keyDemoSessionActive, true);
      await prefs.setString(keyDemoSessionRole, role.name);
      // Ensure no stale legacy phone-auth flags linger.
      await prefs.remove(_legacyAuthPhoneKey);
      await prefs.remove(_legacyAuthUidKey);
      await prefs.remove(_legacyAuthLoggedInKey);
    } catch (e) {
      debugPrint('[DemoSessionService] startDemoSession error: $e');
    }
  }

  /// Clears active demo session and any legacy auth flags from SharedPreferences.
  Future<void> clearSession() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(keyDemoSessionActive);
      await prefs.remove(keyDemoSessionRole);
      await prefs.remove(_legacyAuthPhoneKey);
      await prefs.remove(_legacyAuthUidKey);
      await prefs.remove(_legacyAuthLoggedInKey);
    } catch (e) {
      debugPrint('[DemoSessionService] clearSession error: $e');
    }
  }
}
