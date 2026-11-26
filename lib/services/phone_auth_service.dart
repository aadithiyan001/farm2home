import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Genuine Firebase Phone Authentication Service
/// Handles:
/// - Real phone number format validation with E.164 formatting (+91)
/// - Authentic SMS OTP dispatch via Firebase Phone Auth (verifyPhoneNumber)
/// - Secure credential creation & sign-in with PhoneAuthProvider.credential
/// - Expiry tracking (5-minute window) and resend cooldown management (45 seconds)
/// - Resend token management for SMS continuity
/// - Auth session persistence in SharedPreferences & Firebase Auth
/// - Proper sign out with Firebase and local cache clearing
/// - Graceful handling and clear guidance if google-services.json is pending
class PhoneAuthService {
  static final PhoneAuthService instance = PhoneAuthService._internal();
  PhoneAuthService._internal();

  int? _resendToken;
  String? _activeVerificationId;
  String? _activePhoneNumber;
  DateTime? _codeSentAt;

  static const int kOtpValiditySeconds = 300; // 5 minutes
  static const int kResendCooldownSeconds = 45;

  String? get activeVerificationId => _activeVerificationId;
  String? get activePhoneNumber => _activePhoneNumber;
  int? get resendToken => _resendToken;

  bool get isOtpExpired {
    if (_codeSentAt == null) return true;
    return DateTime.now().difference(_codeSentAt!).inSeconds > kOtpValiditySeconds;
  }

  User? get currentFirebaseUser {
    try {
      if (Firebase.apps.isNotEmpty) {
        return FirebaseAuth.instance.currentUser;
      }
    } catch (_) {}
    return null;
  }

  bool get isSignedIn => currentFirebaseUser != null;

  /// Sends a genuine SMS OTP to the provided phone number via Firebase Phone Auth
  Future<void> sendOtp({
    required String phoneNumber,
    required void Function(String verificationId) onCodeSent,
    required void Function(String errorMessage) onError,
    void Function(PhoneAuthCredential credential)? onAutoVerified,
  }) async {
    String cleanPhone = phoneNumber.trim().replaceAll(RegExp(r'[\s\-]'), '');
    if (!cleanPhone.startsWith('+')) {
      if (cleanPhone.length == 10) {
        cleanPhone = '+91$cleanPhone';
      } else {
        onError('Please enter a valid 10-digit mobile number.');
        return;
      }
    }

    _activePhoneNumber = cleanPhone;

    // Verify Firebase initialization
    try {
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp();
      }
    } catch (e) {
      debugPrint('[PhoneAuthService] Firebase initialize attempt: $e');
    }

    if (Firebase.apps.isEmpty) {
      onError(
        'Firebase is not initialized. Please configure google-services.json in android/app and enable Phone Auth in Firebase Console.',
      );
      return;
    }

    try {
      await FirebaseAuth.instance.verifyPhoneNumber(
        phoneNumber: cleanPhone,
        timeout: const Duration(seconds: 60),
        forceResendingToken: _resendToken,
        verificationCompleted: (PhoneAuthCredential credential) async {
          debugPrint('[PhoneAuthService] Auto-verification completed by platform.');
          try {
            await FirebaseAuth.instance.signInWithCredential(credential);
            await _persistAuthSession(cleanPhone);
            if (onAutoVerified != null) {
              onAutoVerified(credential);
            }
          } catch (e) {
            debugPrint('[PhoneAuthService] Auto sign-in error: $e');
          }
        },
        verificationFailed: (FirebaseAuthException e) {
          debugPrint('[PhoneAuthService] verificationFailed: code=${e.code}, msg=${e.message}');
          String msg = 'SMS dispatch failed: ${e.message ?? e.code}';
          if (e.code == 'invalid-phone-number') {
            msg = 'Invalid mobile number format. Please check your 10-digit number.';
          } else if (e.code == 'too-many-requests') {
            msg = 'Too many requests. Please wait a few minutes before trying again.';
          } else if (e.code == 'network-request-failed') {
            msg = 'Network error. Please check your mobile data/WiFi connection.';
          } else if (e.code == 'app-not-authorized') {
            msg = 'Firebase app not authorized. Ensure SHA-1 fingerprint is registered in Firebase Console.';
          }
          onError(msg);
        },
        codeSent: (String verificationId, int? resendToken) {
          debugPrint('[PhoneAuthService] SMS OTP dispatched. VerificationId: $verificationId');
          _activeVerificationId = verificationId;
          _resendToken = resendToken;
          _codeSentAt = DateTime.now();
          onCodeSent(verificationId);
        },
        codeAutoRetrievalTimeout: (String verificationId) {
          debugPrint('[PhoneAuthService] SMS auto-retrieval timeout for: $verificationId');
          _activeVerificationId = verificationId;
        },
      );
    } catch (e) {
      debugPrint('[PhoneAuthService] verifyPhoneNumber error: $e');
      onError('Failed to initiate phone verification: ${e.toString()}');
    }
  }

  /// Verifies the entered OTP using authentic Firebase PhoneAuthProvider credential
  Future<bool> verifyOtp({
    required String verificationId,
    required String otpCode,
    required void Function(User? user) onSuccess,
    required void Function(String errorMessage) onError,
  }) async {
    final cleanOtp = otpCode.trim();
    if (cleanOtp.length != 6) {
      onError('Please enter the complete 6-digit OTP code.');
      return false;
    }

    if (isOtpExpired) {
      onError('This OTP has expired. Please request a new code.');
      return false;
    }

    if (Firebase.apps.isEmpty) {
      onError(
        'Firebase is not initialized. Please ensure google-services.json is configured in android/app and Phone Authentication is enabled.',
      );
      return false;
    }

    try {
      final credential = PhoneAuthProvider.credential(
        verificationId: verificationId,
        smsCode: cleanOtp,
      );

      final userCredential = await FirebaseAuth.instance.signInWithCredential(credential);
      final user = userCredential.user;

      if (user != null) {
        await _persistAuthSession(_activePhoneNumber ?? user.phoneNumber ?? '');
      }

      onSuccess(user);
      return true;
    } on FirebaseAuthException catch (e) {
      debugPrint('[PhoneAuthService] verifyOtp FirebaseAuthException: code=${e.code}, msg=${e.message}');
      String msg = 'OTP verification failed: ${e.message ?? e.code}';
      if (e.code == 'invalid-verification-code') {
        msg = 'Invalid OTP code. Please enter the correct code received via SMS.';
      } else if (e.code == 'session-expired') {
        msg = 'The verification session has expired. Please request a new OTP.';
      } else if (e.code == 'invalid-verification-id') {
        msg = 'Invalid verification session. Please resend the OTP.';
      }
      onError(msg);
      return false;
    } catch (e) {
      debugPrint('[PhoneAuthService] verifyOtp error: $e');
      onError('Verification error: ${e.toString()}');
      return false;
    }
  }

  /// Signs out from Firebase and clears local auth session
  Future<void> signOut() async {
    try {
      if (Firebase.apps.isNotEmpty) {
        await FirebaseAuth.instance.signOut();
      }
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('auth_phone');
      await prefs.remove('auth_uid');
      await prefs.remove('auth_logged_in');
    } catch (e) {
      debugPrint('[PhoneAuthService] signOut error: $e');
    }
    _activeVerificationId = null;
    _resendToken = null;
    _codeSentAt = null;
    _activePhoneNumber = null;
  }

  /// Persists authenticated user phone and flag in SharedPreferences
  Future<void> _persistAuthSession(String phone) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('auth_phone', phone);
      await prefs.setBool('auth_logged_in', true);
      if (Firebase.apps.isNotEmpty && FirebaseAuth.instance.currentUser != null) {
        await prefs.setString('auth_uid', FirebaseAuth.instance.currentUser!.uid);
      }
    } catch (e) {
      debugPrint('[PhoneAuthService] _persistAuthSession error: $e');
    }
  }

  /// Checks for an existing active session on startup
  Future<Map<String, dynamic>?> checkPersistedSession() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final isLoggedIn = prefs.getBool('auth_logged_in') ?? false;
      final phone = prefs.getString('auth_phone');
      final uid = prefs.getString('auth_uid');

      if (Firebase.apps.isNotEmpty && FirebaseAuth.instance.currentUser != null) {
        final user = FirebaseAuth.instance.currentUser!;
        return {
          'isLoggedIn': true,
          'phone': user.phoneNumber ?? phone ?? '',
          'uid': user.uid,
        };
      }

      if (isLoggedIn && phone != null) {
        return {
          'isLoggedIn': true,
          'phone': phone,
          'uid': uid ?? '',
        };
      }
    } catch (e) {
      debugPrint('[PhoneAuthService] checkPersistedSession error: $e');
    }
    return null;
  }
}
