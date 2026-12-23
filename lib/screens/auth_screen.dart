import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/auth_model.dart';
import '../state/app_state.dart';
import '../widgets/cinematic_farmland_background.dart';
import '../widgets/language_picker_sheet.dart';
import 'main_shell_screen.dart';

/// Cinematic nighttime agricultural login screen with role-based Demo Access:
/// - Farmer Demo
/// - Customer Demo
/// - Guest Access
///
/// Phone-number OTP authentication has been removed from this screen.
class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _entranceController;
  late final Animation<double> _brandFade;
  late final Animation<Offset> _brandSlide;
  late final Animation<double> _actionsFade;
  late final Animation<Offset> _actionsSlide;

  UserRole? _loadingRole;

  @override
  void initState() {
    super.initState();
    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 950),
    );

    _brandFade = CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(0.0, 0.65, curve: Curves.easeOut),
    );
    _brandSlide = Tween<Offset>(
      begin: const Offset(0, 0.14),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.0, 0.65, curve: Curves.easeOutCubic),
      ),
    );

    _actionsFade = CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(0.28, 1.0, curve: Curves.easeOut),
    );
    _actionsSlide = Tween<Offset>(
      begin: const Offset(0, 0.18),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.28, 1.0, curve: Curves.easeOutCubic),
      ),
    );

    _entranceController.forward();
  }

  @override
  void dispose() {
    _entranceController.dispose();
    super.dispose();
  }

  Future<void> _enterRole(FarmFlowState state, UserRole role) async {
    if (_loadingRole != null) return;
    setState(() => _loadingRole = role);

    try {
      await state.enterDemoMode(role);
      if (!mounted) return;
      Navigator.of(context, rootNavigator: true).pushAndRemoveUntil(
        PageRouteBuilder(
          transitionDuration: const Duration(milliseconds: 450),
          pageBuilder: (_, _, _) => const MainShellScreen(initialIndex: 0),
          transitionsBuilder: (_, animation, _, child) =>
              FadeTransition(opacity: animation, child: child),
        ),
        (route) => false,
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _loadingRole = null);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            state.isTamil
                ? 'டெமோ பயன்முறையைத் தொடங்க முடியவில்லை. மீண்டும் முயற்சிக்கவும்.'
                : 'Unable to start demo session. Please try again.',
          ),
          backgroundColor: const Color(0xFFB71C1C),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = FarmFlowProvider.of(context);
    final isDark = state.isDarkMode;
    final isBusy = _loadingRole != null;

    const goldAccent = Color(0xFFD4AF63);
    const softGold = Color(0xFFEBD39A);
    const subtleWhite = Color(0xFFF3F6F2);
    const mutedWhite = Color(0xFFC2CCC1);

    return PopScope(
      canPop: false,
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: Scaffold(
          backgroundColor: const Color(0xFF060B08),
          body: CinematicFarmlandBackground(
            child: SafeArea(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: constraints.maxHeight,
                      ),
                      child: IntrinsicHeight(
                        child: Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 460),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 22,
                                vertical: 14,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  // ─────────────────────────────
                                  // TOP SECTION: Language & Theme
                                  // ─────────────────────────────
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      _GlassPillButton(
                                        onTap: () =>
                                            LanguagePickerSheet.show(context),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            const Icon(
                                              Icons.language_rounded,
                                              size: 16,
                                              color: softGold,
                                            ),
                                            const SizedBox(width: 6),
                                            Text(
                                              state.currentLanguageDisplayName,
                                              style: const TextStyle(
                                                fontSize: 12.5,
                                                fontWeight: FontWeight.w600,
                                                color: subtleWhite,
                                                letterSpacing: 0.2,
                                              ),
                                            ),
                                            const SizedBox(width: 2),
                                            const Icon(
                                              Icons.keyboard_arrow_down_rounded,
                                              size: 16,
                                              color: mutedWhite,
                                            ),
                                          ],
                                        ),
                                      ),
                                      _GlassPillButton(
                                        onTap: state.toggleTheme,
                                        tooltip: isDark
                                            ? 'Switch to Light Mode'
                                            : 'Switch to Dark Mode',
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(
                                              isDark
                                                  ? Icons.dark_mode_rounded
                                                  : Icons.light_mode_rounded,
                                              size: 16,
                                              color: softGold,
                                            ),
                                            const SizedBox(width: 5),
                                            Text(
                                              isDark ? 'Dark' : 'Light',
                                              style: const TextStyle(
                                                fontSize: 12,
                                                fontWeight: FontWeight.w600,
                                                color: subtleWhite,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),

                                  const Spacer(flex: 3),

                                  // ─────────────────────────────
                                  // MIDDLE SECTION: Brand Identity
                                  // ─────────────────────────────
                                  FadeTransition(
                                    opacity: _brandFade,
                                    child: SlideTransition(
                                      position: _brandSlide,
                                      child: Column(
                                        children: [
                                          Container(
                                            width: 78,
                                            height: 78,
                                            decoration: BoxDecoration(
                                              color: const Color(0xFF0E261A)
                                                  .withValues(alpha: 0.88),
                                              borderRadius:
                                                  BorderRadius.circular(24),
                                              border: Border.all(
                                                color: goldAccent
                                                    .withValues(alpha: 0.55),
                                                width: 1.2,
                                              ),
                                              boxShadow: [
                                                BoxShadow(
                                                  color: const Color(0xFF040806)
                                                      .withValues(alpha: 0.65),
                                                  blurRadius: 28,
                                                  offset: const Offset(0, 12),
                                                ),
                                                BoxShadow(
                                                  color: goldAccent
                                                      .withValues(alpha: 0.14),
                                                  blurRadius: 22,
                                                ),
                                              ],
                                            ),
                                            child: const Center(
                                              child: Icon(
                                                Icons.eco_rounded,
                                                size: 42,
                                                color: softGold,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(height: 20),
                                          const Text(
                                            'Farm2Home',
                                            textAlign: TextAlign.center,
                                            style: TextStyle(
                                              fontSize: 38,
                                              fontWeight: FontWeight.w800,
                                              color: subtleWhite,
                                              letterSpacing: 0.4,
                                              height: 1.05,
                                              shadows: [
                                                Shadow(
                                                  color: Color(0xAA000000),
                                                  blurRadius: 18,
                                                  offset: Offset(0, 4),
                                                ),
                                              ],
                                            ),
                                          ),
                                          const SizedBox(height: 10),
                                          Container(
                                            width: 44,
                                            height: 2,
                                            decoration: BoxDecoration(
                                              color: goldAccent
                                                  .withValues(alpha: 0.85),
                                              borderRadius:
                                                  BorderRadius.circular(2),
                                            ),
                                          ),
                                          const SizedBox(height: 12),
                                          Text(
                                            state.isTamil
                                                ? 'வளமான மண்ணிலிருந்து ஒவ்வொரு இல்லத்திற்கும் நேரடியாக'
                                                : 'From Fertile Soil Direct to Every Home',
                                            textAlign: TextAlign.center,
                                            style: TextStyle(
                                              fontSize:
                                                  state.isTamil ? 13 : 14.5,
                                              fontWeight: FontWeight.w500,
                                              color: mutedWhite,
                                              letterSpacing: 0.35,
                                              height: 1.35,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),

                                  const Spacer(flex: 4),

                                  // ─────────────────────────────
                                  // BOTTOM SECTION: Demo Access
                                  // ─────────────────────────────
                                  FadeTransition(
                                    opacity: _actionsFade,
                                    child: SlideTransition(
                                      position: _actionsSlide,
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.stretch,
                                        children: [
                                          Center(
                                            child: Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: 12,
                                                vertical: 5,
                                              ),
                                              decoration: BoxDecoration(
                                                color: const Color(0xFF0E1D14)
                                                    .withValues(alpha: 0.72),
                                                borderRadius:
                                                    BorderRadius.circular(20),
                                                border: Border.all(
                                                  color: goldAccent
                                                      .withValues(alpha: 0.32),
                                                  width: 0.8,
                                                ),
                                              ),
                                              child: Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  const Icon(
                                                    Icons.auto_awesome_rounded,
                                                    size: 12,
                                                    color: softGold,
                                                  ),
                                                  const SizedBox(width: 6),
                                                  Text(
                                                    state.isTamil
                                                        ? 'டெமோ அணுகல் • OTP தேவையில்லை'
                                                        : 'DEMO ACCESS • NO OTP REQUIRED',
                                                    style: const TextStyle(
                                                      fontSize: 10,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                      color: softGold,
                                                      letterSpacing: 0.9,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                          const SizedBox(height: 16),

                                          // 1. Farmer Demo (Primary warm golden CTA)
                                          _RoleActionButton(
                                            icon: Icons.agriculture_rounded,
                                            title: state.isTamil
                                                ? 'விவசாயி டெமோ'
                                                : 'Farmer Demo',
                                            subtitle: state.isTamil
                                                ? 'பயிர் பட்டியல், இருப்பு & ஆர்டர்கள்'
                                                : 'Manage listings, inventory & sample orders',
                                            backgroundColor: goldAccent,
                                            foregroundColor:
                                                const Color(0xFF0C1A12),
                                            subtitleColor:
                                                const Color(0xFF1F3126),
                                            borderColor: goldAccent,
                                            isLoading:
                                                _loadingRole == UserRole.farmer,
                                            onPressed: isBusy
                                                ? null
                                                : () => _enterRole(
                                                      state,
                                                      UserRole.farmer,
                                                    ),
                                          ),
                                          const SizedBox(height: 12),

                                          // 2. Customer Demo (Deep forest emerald surface)
                                          _RoleActionButton(
                                            icon: Icons.shopping_basket_rounded,
                                            title: state.isTamil
                                                ? 'வாடிக்கையாளர் டெமோ'
                                                : 'Customer Demo',
                                            subtitle: state.isTamil
                                                ? 'பொருட்களைத் தேடி மாதிரி ஆர்டர் செய்க'
                                                : 'Browse fresh produce & sample orders',
                                            backgroundColor:
                                                const Color(0xFF102A1C)
                                                    .withValues(alpha: 0.88),
                                            foregroundColor: subtleWhite,
                                            subtitleColor: mutedWhite,
                                            borderColor: const Color(0xFF4F6D4A)
                                                .withValues(alpha: 0.72),
                                            isLoading: _loadingRole ==
                                                UserRole.customer,
                                            onPressed: isBusy
                                                ? null
                                                : () => _enterRole(
                                                      state,
                                                      UserRole.customer,
                                                    ),
                                          ),
                                          const SizedBox(height: 12),

                                          // 3. Guest Access (Subtle minimal control)
                                          _RoleActionButton(
                                            icon: Icons.explore_outlined,
                                            title: state.isTamil
                                                ? 'விருந்தினராக தொடரவும்'
                                                : 'Continue as Guest',
                                            subtitle: state.isTamil
                                                ? 'உள்நுழையாமல் பொது விவரங்களைப் பார்க்க'
                                                : 'Explore public products without signing in',
                                            backgroundColor:
                                                const Color(0xFF0B120E)
                                                    .withValues(alpha: 0.65),
                                            foregroundColor: subtleWhite
                                                .withValues(alpha: 0.92),
                                            subtitleColor: mutedWhite
                                                .withValues(alpha: 0.82),
                                            borderColor: Colors.white
                                                .withValues(alpha: 0.16),
                                            isLoading:
                                                _loadingRole == UserRole.guest,
                                            onPressed: isBusy
                                                ? null
                                                : () => _enterRole(
                                                      state,
                                                      UserRole.guest,
                                                    ),
                                          ),

                                          const SizedBox(height: 14),
                                          Text(
                                            state.isTamil
                                                ? 'டெமோ பயன்முறை மாதிரித் தரவுகளை மட்டுமே பயன்படுத்துகிறது. தனிப்பட்ட தகவல்கள் தேவையில்லை.'
                                                : 'Demo mode uses sample data only — no real account or personal phone needed.',
                                            textAlign: TextAlign.center,
                                            style: TextStyle(
                                              fontSize: 11,
                                              color: mutedWhite
                                                  .withValues(alpha: 0.72),
                                              height: 1.35,
                                            ),
                                          ),
                                          const SizedBox(height: 6),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _GlassPillButton extends StatelessWidget {
  final VoidCallback onTap;
  final Widget child;
  final String? tooltip;

  const _GlassPillButton({
    required this.onTap,
    required this.child,
    this.tooltip,
  });

  @override
  Widget build(BuildContext context) {
    final content = InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(24),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: const Color(0xFF0A1610).withValues(alpha: 0.62),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.16),
            width: 0.8,
          ),
        ),
        child: child,
      ),
    );

    if (tooltip != null) {
      return Tooltip(message: tooltip!, child: content);
    }
    return content;
  }
}

class _RoleActionButton extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color backgroundColor;
  final Color foregroundColor;
  final Color subtitleColor;
  final Color borderColor;
  final bool isLoading;
  final VoidCallback? onPressed;

  const _RoleActionButton({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.backgroundColor,
    required this.foregroundColor,
    required this.subtitleColor,
    required this.borderColor,
    required this.isLoading,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: backgroundColor,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(16),
        splashColor: foregroundColor.withValues(alpha: 0.12),
        child: Container(
          constraints: const BoxConstraints(minHeight: 62),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: borderColor, width: 1.0),
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: foregroundColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: isLoading
                    ? Padding(
                        padding: const EdgeInsets.all(10),
                        child: CircularProgressIndicator(
                          strokeWidth: 2.2,
                          valueColor:
                              AlwaysStoppedAnimation<Color>(foregroundColor),
                        ),
                      )
                    : Icon(icon, color: foregroundColor, size: 22),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: foregroundColor,
                        letterSpacing: 0.1,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11.5,
                        color: subtitleColor,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                Icons.arrow_forward_rounded,
                size: 18,
                color: foregroundColor.withValues(alpha: 0.85),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
