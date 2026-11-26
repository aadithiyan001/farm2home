import 'package:flutter/material.dart';
import '../models/auth_model.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/language_picker_sheet.dart';
import '../services/phone_auth_service.dart';
import 'otp_verification_screen.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  UserRole _selectedRole = UserRole.farmer;

  final TextEditingController _phoneController =
  TextEditingController(text: '9443278102');

  bool _isLoading = false;

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  // ============================================================
  // CONTINUE / OTP
  // ============================================================

  void _onContinue(FarmFlowState state) {
    final phone = _phoneController.text.trim();

    if (phone.length < 10) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(state.tr('enterValidPhone')),
          backgroundColor: AppTheme.error,
        ),
      );

      return;
    }

    setState(() {
      _isLoading = true;
    });

    // Save selected role into shared application state.
    state.switchRole(_selectedRole);

    // Send SMS OTP via PhoneAuthService architecture
    PhoneAuthService.instance.sendOtp(
      phoneNumber: phone,
      onCodeSent: (verificationId) {
        if (!mounted) return;
        setState(() {
          _isLoading = false;
        });

        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => OtpVerificationScreen(
              mobileNumber: '+91 $phone',
              role: _selectedRole,
              verificationId: verificationId,
            ),
          ),
        );
      },
      onError: (errMsg) {
        if (!mounted) return;
        setState(() {
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errMsg),
            backgroundColor: AppTheme.error,
          ),
        );
      },
    );
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    final state = FarmFlowProvider.of(context);
    final isDark = state.isDarkMode;

    // ------------------------------------------------------------
    // THEME COLORS
    // ------------------------------------------------------------

    final primary = isDark
        ? AppTheme.darkLightGreenAccent
        : AppTheme.lightPrimary;

    final primaryBtnBg = isDark
        ? AppTheme.darkPrimaryGreen
        : AppTheme.lightPrimary;

    final cardBg = isDark
        ? AppTheme.darkSecondarySurface
        : AppTheme.lightCardSurface;

    final surfaceContainer = isDark
        ? AppTheme.darkCardSurface
        : AppTheme.lightSecondarySurface;

    final textPrimary = isDark
        ? AppTheme.darkTextPrimary
        : AppTheme.lightTextPrimary;

    final textMuted = isDark
        ? AppTheme.darkTextMuted
        : AppTheme.lightTextMuted;

    final border = isDark
        ? AppTheme.darkBorder
        : AppTheme.lightBorder;

    // ============================================================
    // SCREEN
    // ============================================================

    return Scaffold(
      backgroundColor:
      isDark ? AppTheme.darkBg : AppTheme.lightBg,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(
              horizontal: 20,
              vertical: 16,
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: 440,
              ),
              child: Column(
                crossAxisAlignment:
                CrossAxisAlignment.center,
                children: [

                  // ==================================================
                  // LANGUAGE + THEME BAR
                  // ==================================================

                  Row(
                    mainAxisAlignment:
                    MainAxisAlignment.spaceBetween,
                    children: [

                      // ------------------------------------------------
                      // LANGUAGE SWITCHER
                      // ------------------------------------------------

                      InkWell(
                        onTap: () => LanguagePickerSheet.show(context),
                        borderRadius: BorderRadius.circular(24),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: surfaceContainer,
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(
                              color: border,
                              width: 0.8,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.language,
                                size: 16,
                                color: primary,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                state.currentLanguageDisplayName,
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                  color: textPrimary,
                                ),
                              ),
                              const SizedBox(width: 4),
                              Icon(
                                Icons.keyboard_arrow_down,
                                size: 16,
                                color: textMuted,
                              ),
                            ],
                          ),
                        ),
                      ),

                      // ------------------------------------------------
                      // THEME SWITCHER
                      // ------------------------------------------------

                      Container(
                        padding:
                        const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: surfaceContainer,
                          borderRadius:
                          BorderRadius.circular(24),
                          border: Border.all(
                            color: border,
                            width: 0.8,
                          ),
                        ),
                        child: Row(
                          mainAxisSize:
                          MainAxisSize.min,
                          children: [

                            // Light mode
                            InkWell(
                              onTap: () {
                                if (isDark) {
                                  state.toggleTheme();
                                }
                              },
                              borderRadius:
                              BorderRadius.circular(20),
                              child: Container(
                                width: 32,
                                height: 32,
                                decoration:
                                BoxDecoration(
                                  color: !isDark
                                      ? cardBg
                                      : Colors.transparent,
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  Icons.light_mode,
                                  size: 16,
                                  color: !isDark
                                      ? primary
                                      : textMuted,
                                ),
                              ),
                            ),

                            // Dark mode
                            InkWell(
                              onTap: () {
                                if (!isDark) {
                                  state.toggleTheme();
                                }
                              },
                              borderRadius:
                              BorderRadius.circular(20),
                              child: Container(
                                width: 32,
                                height: 32,
                                decoration:
                                BoxDecoration(
                                  color: isDark
                                      ? cardBg
                                      : Colors.transparent,
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  Icons.dark_mode,
                                  size: 16,
                                  color: isDark
                                      ? primary
                                      : textMuted,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  // ==================================================
                  // BRAND LOGO
                  // ==================================================

                  Stack(
                    alignment: Alignment.bottomRight,
                    children: [

                      Container(
                        width: 80,
                        height: 80,
                        padding:
                        const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: cardBg,
                          borderRadius:
                          BorderRadius.circular(20),
                          border: Border.all(
                            color: border,
                            width: 1,
                          ),
                          boxShadow: isDark
                              ? null
                              : const [
                            BoxShadow(
                              color:
                              Color(0x1A1B4D2E),
                              blurRadius: 12,
                              offset:
                              Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Icon(
                          Icons.eco_rounded,
                          color: primary,
                          size: 48,
                        ),
                      ),

                      // Pure badge
                      Container(
                        padding:
                        const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: isDark
                              ? AppTheme.darkSecondaryGreen
                              : const Color(0xFFA0F399),
                          borderRadius:
                          BorderRadius.circular(10),
                          boxShadow: const [
                            BoxShadow(
                              color: Colors.black26,
                              blurRadius: 4,
                            ),
                          ],
                        ),
                        child: Text(
                          'Pure',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight:
                            FontWeight.w800,
                            color: isDark
                                ? Colors.black
                                : const Color(0xFF00361A),
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 14),

                  // ==================================================
                  // BRAND NAME
                  // ==================================================

                  Text(
                    'Farm2Home',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      color: textPrimary,
                      letterSpacing: -0.5,
                    ),
                  ),

                  const SizedBox(height: 2),

                  Text(
                    'விவசாயி முதல் இல்லம் வரை',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: isDark
                          ? AppTheme.darkLightGreenAccent
                          : AppTheme.lightTertiary,
                    ),
                  ),

                  const SizedBox(height: 2),

                  Text(
                    'From Fertile Soil Direct to Every Home',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12,
                      color: textMuted,
                    ),
                  ),

                  const SizedBox(height: 18),

                  // ==================================================
                  // FARM2HOME PLATFORM CARD
                  // ==================================================

                  Container(
                    width: double.infinity,
                    padding:
                    const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: cardBg,
                      borderRadius:
                      BorderRadius.circular(14),
                      border: Border.all(
                        color: border,
                        width: 0.8,
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment:
                      CrossAxisAlignment.center,
                      children: [

                        Container(
                          width: 36,
                          height: 36,
                          decoration:
                          BoxDecoration(
                            color: primary.withAlpha(
                              isDark ? 40 : 25,
                            ),
                            borderRadius:
                            BorderRadius.circular(10),
                          ),
                          child: Icon(
                            Icons.verified,
                            color: primary,
                            size: 20,
                          ),
                        ),

                        const SizedBox(width: 12),

                        Expanded(
                          child: Column(
                            crossAxisAlignment:
                            CrossAxisAlignment.start,
                            children: [

                              Row(
                                children: [

                                  Flexible(
                                    child: Text(
                                      'Farm2Home Platform',
                                      maxLines: 1,
                                      overflow:
                                      TextOverflow
                                          .ellipsis,
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight:
                                        FontWeight.bold,
                                        color:
                                        textPrimary,
                                      ),
                                    ),
                                  ),

                                  const SizedBox(width: 6),

                                  Container(
                                    padding:
                                    const EdgeInsets
                                        .symmetric(
                                      horizontal: 6,
                                      vertical: 1,
                                    ),
                                    decoration:
                                    BoxDecoration(
                                      color: isDark
                                          ? AppTheme
                                          .darkSecondarySurface
                                          : const Color(
                                        0xFFE8F5E9,
                                      ),
                                      borderRadius:
                                      BorderRadius
                                          .circular(8),
                                    ),
                                    child: Text(
                                      'Verified',
                                      style: TextStyle(
                                        fontSize: 10,
                                        fontWeight:
                                        FontWeight.bold,
                                        color: primary,
                                      ),
                                    ),
                                  ),
                                ],
                              ),

                              const SizedBox(height: 1),

                              Text(
                                'விவசாயி முதல் சந்தை வரை',
                                maxLines: 1,
                                overflow:
                                TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 11,
                                  color: textMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // ==================================================
                  // ROLE SELECTION
                  // ==================================================

                  Container(
                    width: double.infinity,
                    padding:
                    const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: cardBg,
                      borderRadius:
                      BorderRadius.circular(16),
                      border: Border.all(
                        color: border,
                        width: 0.8,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment:
                      CrossAxisAlignment.start,
                      children: [

                        Text(
                          state.isTamil
                              ? 'பயனர் வகையைத் தேர்வு செய்யவும்'
                              : 'Select your role',
                          maxLines: 2,
                          overflow:
                          TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight:
                            FontWeight.bold,
                            color: textPrimary,
                          ),
                        ),

                        const SizedBox(height: 10),

                        // IMPORTANT:
                        // Both buttons use Expanded.
                        // Their text uses Flexible.
                        // This prevents horizontal overflow.

                        Row(
                          children: [

                            // ==================================================
                            // FARMER BUTTON
                            // ==================================================

                            Expanded(
                              child: InkWell(
                                onTap: () {
                                  setState(() {
                                    _selectedRole =
                                        UserRole.farmer;
                                  });
                                },
                                borderRadius:
                                BorderRadius.circular(
                                  12,
                                ),
                                child: Container(
                                  constraints:
                                  const BoxConstraints(
                                    minHeight: 48,
                                  ),
                                  padding:
                                  const EdgeInsets
                                      .symmetric(
                                    vertical: 10,
                                    horizontal: 8,
                                  ),
                                  decoration:
                                  BoxDecoration(
                                    color:
                                    _selectedRole ==
                                        UserRole.farmer
                                        ? primaryBtnBg
                                        : surfaceContainer,
                                    borderRadius:
                                    BorderRadius
                                        .circular(12),
                                    border: Border.all(
                                      color:
                                      _selectedRole ==
                                          UserRole
                                              .farmer
                                          ? Colors
                                          .transparent
                                          : border,
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisAlignment:
                                    MainAxisAlignment
                                        .center,
                                    children: [

                                      Icon(
                                        Icons.agriculture,
                                        size: 18,
                                        color:
                                        _selectedRole ==
                                            UserRole
                                                .farmer
                                            ? Colors.white
                                            : textPrimary,
                                      ),

                                      const SizedBox(
                                        width: 6,
                                      ),

                                      Flexible(
                                        child: Text(
                                          state.tr(
                                            'roleFarmer',
                                          ),
                                          maxLines: 1,
                                          overflow:
                                          TextOverflow
                                              .ellipsis,
                                          textAlign:
                                          TextAlign.center,
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight:
                                            FontWeight
                                                .bold,
                                            color:
                                            _selectedRole ==
                                                UserRole
                                                    .farmer
                                                ? Colors
                                                .white
                                                : textPrimary,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),

                            const SizedBox(width: 8),

                            // ==================================================
                            // HUB MANAGER BUTTON
                            // ==================================================

                            Expanded(
                              child: InkWell(
                                onTap: () {
                                  setState(() {
                                    _selectedRole =
                                        UserRole.hubManager;
                                  });
                                },
                                borderRadius:
                                BorderRadius.circular(
                                  12,
                                ),
                                child: Container(
                                  constraints:
                                  const BoxConstraints(
                                    minHeight: 48,
                                  ),
                                  padding:
                                  const EdgeInsets
                                      .symmetric(
                                    vertical: 10,
                                    horizontal: 8,
                                  ),
                                  decoration:
                                  BoxDecoration(
                                    color:
                                    _selectedRole ==
                                        UserRole
                                            .hubManager
                                        ? primaryBtnBg
                                        : surfaceContainer,
                                    borderRadius:
                                    BorderRadius
                                        .circular(12),
                                    border: Border.all(
                                      color:
                                      _selectedRole ==
                                          UserRole
                                              .hubManager
                                          ? Colors
                                          .transparent
                                          : border,
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisAlignment:
                                    MainAxisAlignment
                                        .center,
                                    children: [

                                      Icon(
                                        Icons
                                            .admin_panel_settings,
                                        size: 18,
                                        color:
                                        _selectedRole ==
                                            UserRole
                                                .hubManager
                                            ? Colors.white
                                            : textPrimary,
                                      ),

                                      const SizedBox(
                                        width: 6,
                                      ),

                                      Flexible(
                                        child: Text(
                                          state.tr(
                                            'roleHub',
                                          ),
                                          maxLines: 1,
                                          overflow:
                                          TextOverflow
                                              .ellipsis,
                                          textAlign:
                                          TextAlign.center,
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight:
                                            FontWeight
                                                .bold,
                                            color:
                                            _selectedRole ==
                                                UserRole
                                                    .hubManager
                                                ? Colors
                                                .white
                                                : textPrimary,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // ==================================================
                  // MOBILE INPUT CARD
                  // ==================================================

                  Container(
                    width: double.infinity,
                    padding:
                    const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: cardBg,
                      borderRadius:
                      BorderRadius.circular(16),
                      border: Border.all(
                        color: border,
                        width: 0.8,
                      ),
                      boxShadow: isDark
                          ? null
                          : const [
                        BoxShadow(
                          color:
                          Color(0x0D1B4D2E),
                          blurRadius: 10,
                          offset:
                          Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment:
                      CrossAxisAlignment.start,
                      children: [

                        // ==================================================
                        // MOBILE TITLE
                        // ==================================================

                        Row(
                          children: [

                            Expanded(
                              child: Text(
                                state.tr('phoneLabel'),
                                maxLines: 1,
                                overflow:
                                TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight:
                                  FontWeight.w700,
                                  color: textPrimary,
                                ),
                              ),
                            ),

                            const SizedBox(width: 8),

                            Text(
                              state.isTamil
                                  ? 'கடவுச்சொல் தேவையில்லை'
                                  : 'Zero Passwords',
                              maxLines: 1,
                              overflow:
                              TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 11,
                                color: primary,
                                fontWeight:
                                FontWeight.w600,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 12),

                        // ==================================================
                        // PHONE INPUT
                        // ==================================================

                        Row(
                          children: [

                            // Country code
                            Container(
                              height: 52,
                              padding:
                              const EdgeInsets
                                  .symmetric(
                                horizontal: 12,
                              ),
                              decoration:
                              BoxDecoration(
                                color:
                                surfaceContainer,
                                borderRadius:
                                BorderRadius
                                    .circular(12),
                                border: Border.all(
                                  color: border,
                                ),
                              ),
                              child: Row(
                                mainAxisSize:
                                MainAxisSize.min,
                                children: [

                                  const Text(
                                    '🇮🇳',
                                    style:
                                    TextStyle(
                                      fontSize: 18,
                                    ),
                                  ),

                                  const SizedBox(
                                    width: 4,
                                  ),

                                  Text(
                                    '+91',
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight:
                                      FontWeight.bold,
                                      color:
                                      textPrimary,
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            const SizedBox(width: 10),

                            // Phone field
                            Expanded(
                              child: TextField(
                                controller:
                                _phoneController,
                                keyboardType:
                                TextInputType.phone,
                                maxLength: 10,
                                onChanged: (_) {
                                  setState(() {});
                                },
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight:
                                  FontWeight.bold,
                                  letterSpacing: 1.2,
                                  color: textPrimary,
                                ),
                                decoration:
                                InputDecoration(
                                  counterText: '',
                                  hintText:
                                  '98765 43210',
                                  filled: true,
                                  fillColor: isDark
                                      ? AppTheme
                                      .darkSecondarySurface
                                      : Colors.white,
                                  contentPadding:
                                  const EdgeInsets
                                      .symmetric(
                                    horizontal: 14,
                                    vertical: 14,
                                  ),
                                  border:
                                  OutlineInputBorder(
                                    borderRadius:
                                    BorderRadius
                                        .circular(12),
                                    borderSide:
                                    BorderSide(
                                      color: border,
                                    ),
                                  ),
                                  enabledBorder:
                                  OutlineInputBorder(
                                    borderRadius:
                                    BorderRadius
                                        .circular(12),
                                    borderSide:
                                    BorderSide(
                                      color: border,
                                    ),
                                  ),
                                  focusedBorder:
                                  OutlineInputBorder(
                                    borderRadius:
                                    BorderRadius
                                        .circular(12),
                                    borderSide:
                                    BorderSide(
                                      color: primary,
                                      width: 2,
                                    ),
                                  ),
                                  suffixIcon:
                                  _phoneController
                                      .text
                                      .isNotEmpty
                                      ? IconButton(
                                    icon:
                                    const Icon(
                                      Icons
                                          .cancel,
                                      size: 18,
                                    ),
                                    onPressed:
                                        () {
                                      _phoneController
                                          .clear();

                                      setState(
                                            () {},
                                      );
                                    },
                                  )
                                      : null,
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 8),

                        // ==================================================
                        // OTP INFO
                        // ==================================================

                        Row(
                          children: [

                            Expanded(
                              child: Row(
                                children: [

                                  Icon(
                                    Icons.sms_outlined,
                                    size: 14,
                                    color: primary,
                                  ),

                                  const SizedBox(
                                    width: 4,
                                  ),

                                  Flexible(
                                    child: Text(
                                      state.isTamil
                                          ? '6-இலக்க OTP அனுப்பப்படும்'
                                          : '6-digit OTP will be sent',
                                      maxLines: 1,
                                      overflow:
                                      TextOverflow
                                          .ellipsis,
                                      style: TextStyle(
                                        fontSize: 11,
                                        color:
                                        textMuted,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            const SizedBox(width: 8),

                            Text(
                              '${_phoneController.text.length}/10',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight:
                                FontWeight.w600,
                                color:
                                _phoneController.text
                                    .length ==
                                    10
                                    ? primary
                                    : textMuted,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 18),

                        // ==================================================
                        // CONTINUE BUTTON
                        // ==================================================

                        SizedBox(
                          width: double.infinity,
                          height: 52,
                          child: ElevatedButton(
                            onPressed: _isLoading
                                ? null
                                : () =>
                                _onContinue(state),
                            style:
                            ElevatedButton.styleFrom(
                              backgroundColor:
                              primaryBtnBg,
                              foregroundColor:
                              Colors.white,
                              elevation: 0,
                              shape:
                              RoundedRectangleBorder(
                                borderRadius:
                                BorderRadius.circular(
                                  14,
                                ),
                              ),
                            ),
                            child: _isLoading
                                ? const SizedBox(
                              width: 22,
                              height: 22,
                              child:
                              CircularProgressIndicator(
                                strokeWidth: 2.5,
                                valueColor:
                                AlwaysStoppedAnimation<
                                    Color>(
                                  Colors.white,
                                ),
                              ),
                            )
                                : Row(
                              mainAxisAlignment:
                              MainAxisAlignment
                                  .center,
                              children: [

                                Flexible(
                                  child: Text(
                                    state.tr('loginBtn'),
                                    maxLines: 1,
                                    overflow:
                                    TextOverflow
                                        .ellipsis,
                                    style:
                                    const TextStyle(
                                      fontSize: 15,
                                      fontWeight:
                                      FontWeight
                                          .bold,
                                    ),
                                  ),
                                ),

                                const SizedBox(
                                  width: 8,
                                ),

                                const Icon(
                                  Icons
                                      .arrow_forward,
                                  size: 18,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // ==================================================
                  // TRUST / TRANSPARENCY CARD
                  // ==================================================

                  Container(
                    width: double.infinity,
                    padding:
                    const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: isDark
                          ? AppTheme.darkSecondarySurface
                          : const Color(0xFFE8F5E9),
                      borderRadius:
                      BorderRadius.circular(20),
                    ),
                    child: Row(
                      children: [

                        Icon(
                          Icons.lock,
                          size: 13,
                          color: primary,
                        ),

                        const SizedBox(width: 6),

                        Expanded(
                          child: Text(
                            'Direct Farmer Benefit | Transparent Procurement',
                            maxLines: 1,
                            overflow:
                            TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight:
                              FontWeight.bold,
                              color: primary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 8),

                  // ==================================================
                  // TERMS
                  // ==================================================

                  Text(
                    'By proceeding, you agree to Farm2Home\'s Fair Produce Mandate.',
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow:
                    TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11,
                      color: textMuted,
                    ),
                  ),

                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}