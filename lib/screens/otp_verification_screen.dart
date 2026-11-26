import 'dart:async';
import 'package:flutter/material.dart';
import '../models/auth_model.dart';
import '../services/phone_auth_service.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/farm2home_header.dart';
import 'main_shell_screen.dart';

class OtpVerificationScreen extends StatefulWidget {
  final String mobileNumber;
  final UserRole role;
  final String? verificationId;

  const OtpVerificationScreen({
    super.key,
    required this.mobileNumber,
    required this.role,
    this.verificationId,
  });

  @override
  State<OtpVerificationScreen> createState() => _OtpVerificationScreenState();
}

class _OtpVerificationScreenState extends State<OtpVerificationScreen> {
  final List<TextEditingController> _controllers =
      List.generate(6, (i) => TextEditingController());
  final List<FocusNode> _focusNodes = List.generate(6, (i) => FocusNode());
  int _resendCountdown = 45;
  Timer? _timer;
  bool _isVerifying = false;
  String? _activeVerificationId;

  @override
  void initState() {
    super.initState();
    _activeVerificationId = widget.verificationId;
    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    _resendCountdown = 45;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_resendCountdown > 0) {
        setState(() {
          _resendCountdown--;
        });
      } else {
        timer.cancel();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    for (final c in _controllers) {
      c.dispose();
    }
    for (final f in _focusNodes) {
      f.dispose();
    }
    super.dispose();
  }

  void _resendCode(FarmFlowState state) {
    _startTimer();
    PhoneAuthService.instance.sendOtp(
      phoneNumber: widget.mobileNumber,
      onCodeSent: (newVerifId) {
        if (!mounted) return;
        setState(() {
          _activeVerificationId = newVerifId;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              state.isTamil
                  ? 'OTP குறியீடு மீண்டும் அனுப்பப்பட்டது'
                  : 'New OTP dispatched successfully to ${widget.mobileNumber}',
            ),
            backgroundColor: AppTheme.success,
          ),
        );
      },
      onError: (err) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(err),
            backgroundColor: AppTheme.error,
          ),
        );
      },
    );
  }

  void _verifyOtp(FarmFlowState state) async {
    final otp = _controllers.map((c) => c.text.trim()).join();
    if (otp.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            state.isTamil
                ? 'தயவுசெய்து 6 இலக்க OTP குறியீட்டை உள்ளிடவும்'
                : 'Please enter the complete 6-digit OTP code',
          ),
          backgroundColor: AppTheme.error,
        ),
      );
      return;
    }

    setState(() {
      _isVerifying = true;
    });

    final verifId = _activeVerificationId ??
        PhoneAuthService.instance.activeVerificationId ??
        '';

    await PhoneAuthService.instance.verifyOtp(
      verificationId: verifId,
      otpCode: otp,
      onSuccess: (user) {
        if (!mounted) return;
        state.switchRole(widget.role);
        state.setUserProfile(state.currentUser.copyWith(phone: widget.mobileNumber));
        setState(() {
          _isVerifying = false;
        });

        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(
            builder: (_) => const MainShellScreen(initialIndex: 0),
          ),
          (route) => false,
        );
      },
      onError: (errorMessage) {
        if (!mounted) return;
        setState(() {
          _isVerifying = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorMessage),
            backgroundColor: AppTheme.error,
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = FarmFlowProvider.of(context);
    final isDark = state.isDarkMode;

    final primary = isDark ? AppTheme.darkLightGreenAccent : AppTheme.lightPrimary;
    final primaryBtnBg = isDark ? AppTheme.darkPrimaryGreen : AppTheme.lightPrimary;
    final cardBg = isDark ? AppTheme.darkSecondarySurface : AppTheme.lightCardSurface;
    final surfaceContainer = isDark ? AppTheme.darkCardSurface : AppTheme.lightSecondarySurface;
    final textPrimary = isDark ? AppTheme.darkTextPrimary : AppTheme.lightTextPrimary;
    final textMuted = isDark ? AppTheme.darkTextMuted : AppTheme.lightTextMuted;
    final border = isDark ? AppTheme.darkBorder : AppTheme.lightBorder;

    return Scaffold(
      backgroundColor: isDark ? AppTheme.darkBg : AppTheme.lightBg,
      body: Column(
        children: [
          Farm2HomeHeader(
            title: state.isTamil ? 'சரிபார்ப்பு' : 'OTP Verification',
            subtitle: 'Direct Mandi Network',
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Trust Banner
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: cardBg,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: border, width: 0.8),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: primary.withAlpha(isDark ? 40 : 25),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(Icons.verified_user, color: primary, size: 24),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Direct Mandi Network',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold,
                                    color: primary,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  state.isTamil
                                      ? 'விவசாயிகளிடமிருந்து நேரடியாக இல்லங்களுக்கு'
                                      : 'Farm-to-Door Transparency',
                                  style: TextStyle(fontSize: 11, color: textMuted),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Step & Heading
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: isDark ? AppTheme.darkSecondarySurface : const Color(0xFFE8F5E9),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        state.isTamil ? 'படி 2 • பாதுகாப்பு சரிபார்ப்பு' : 'Step 2 • Security Verification',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: primary,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      state.isTamil ? 'மொபைல் எண்ணை சரிபார்க்கவும்' : 'Verify your mobile number',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: textPrimary,
                        letterSpacing: -0.3,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      state.isTamil
                          ? 'உங்கள் எண்ணிற்கு 6 இலக்க குறியீடு அனுப்பப்பட்டுள்ளது'
                          : 'Enter the 6-digit code sent to your phone',
                      style: TextStyle(fontSize: 13, color: textMuted),
                    ),
                    const SizedBox(height: 16),

                    // Target Phone Card
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: cardBg,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: border, width: 0.8),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  Icon(Icons.smartphone, size: 20, color: primary),
                                  const SizedBox(width: 8),
                                  Text(
                                    widget.mobileNumber,
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w800,
                                      color: textPrimary,
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                ],
                              ),
                              InkWell(
                                onTap: () => Navigator.of(context).pop(),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: surfaceContainer,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(Icons.edit, size: 13, color: primary),
                                      const SizedBox(width: 4),
                                      Text(
                                        state.isTamil ? 'மாற்றுக' : 'Edit',
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.bold,
                                          color: primary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Icon(Icons.check_circle, size: 14, color: AppTheme.success),
                              const SizedBox(width: 4),
                              Text(
                                state.isTamil
                                    ? 'SMS அனுப்பப்பட்டது • உடனடி உள்நுழைவு'
                                    : 'SMS delivered successfully • Instant Login',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: AppTheme.success,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // 6 OTP Digit Boxes
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: List.generate(6, (index) {
                        return SizedBox(
                          width: 46,
                          height: 54,
                          child: TextField(
                            controller: _controllers[index],
                            focusNode: _focusNodes[index],
                            keyboardType: TextInputType.number,
                            textAlign: TextAlign.center,
                            maxLength: 1,
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              color: primary,
                            ),
                            decoration: InputDecoration(
                              counterText: '',
                              filled: true,
                              fillColor: cardBg,
                              contentPadding: EdgeInsets.zero,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide(color: border),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide(color: border),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide(color: primary, width: 2),
                              ),
                            ),
                            onChanged: (value) {
                              if (value.isNotEmpty && index < 5) {
                                _focusNodes[index + 1].requestFocus();
                              } else if (value.isEmpty && index > 0) {
                                _focusNodes[index - 1].requestFocus();
                              }
                            },
                          ),
                        );
                      }),
                    ),
                    const SizedBox(height: 20),

                    // Resend Timer & WhatsApp Options
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      decoration: BoxDecoration(
                        color: surfaceContainer,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.timer_outlined, size: 16, color: primary),
                              const SizedBox(width: 6),
                              Text(
                                _resendCountdown > 0
                                    ? (state.isTamil
                                        ? 'மறுமுறை அனுப்ப 00:${_resendCountdown.toString().padLeft(2, '0')}'
                                        : 'Resend OTP in 00:${_resendCountdown.toString().padLeft(2, '0')}')
                                    : (state.isTamil ? 'மீண்டும் அனுப்புக' : 'Resend OTP Now'),
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: textPrimary,
                                ),
                              ),
                            ],
                          ),
                          TextButton(
                            onPressed: _resendCountdown == 0 ? () => _resendCode(state) : null,
                            child: Text(
                              state.isTamil ? 'SMS அனுப்புக' : 'Resend SMS',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: _resendCountdown == 0 ? primary : textMuted,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Verify CTA
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton(
                        onPressed: _isVerifying ? null : () => _verifyOtp(state),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primaryBtnBg,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: _isVerifying
                            ? const SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.5,
                                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                ),
                              )
                            : Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(Icons.lock_open, size: 18),
                                  const SizedBox(width: 8),
                                  Text(
                                    state.isTamil
                                        ? 'சரிபார்த்து உள்நுழைக'
                                        : 'Verify & Login / உள்நுழையவும்',
                                    style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Bottom Guarantee Card
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: cardBg,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: border, width: 0.8),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.eco, size: 20, color: primary),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              state.isTamil
                                  ? 'தமிழ்நாடு வேளாண்மை கூட்டுறவு இயக்கம் • நேரடி DBT வரவு'
                                  : 'TN Agricultural Cooperative Network • Guaranteed DBT Payout',
                              style: TextStyle(fontSize: 11, color: textMuted),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
