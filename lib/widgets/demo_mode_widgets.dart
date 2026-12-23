import 'package:flutter/material.dart';
import '../screens/auth_screen.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';

/// Shared logout helper that clears the local session and resets the
/// entire root navigation stack so Android back can never reopen a dashboard.
Future<void> performAppLogout(
  BuildContext context,
  FarmFlowState state,
) async {
  await state.logout();
  if (!context.mounted) return;
  Navigator.of(context, rootNavigator: true).pushAndRemoveUntil(
    PageRouteBuilder(
      transitionDuration: const Duration(milliseconds: 350),
      pageBuilder: (_, _, _) => const AuthScreen(),
      transitionsBuilder: (_, animation, _, child) =>
          FadeTransition(opacity: animation, child: child),
    ),
    (route) => false,
  );
}

/// Shows a clear login-required sheet when a Guest attempts a restricted action.
Future<void> showGuestLoginPrompt(
  BuildContext context,
  FarmFlowState state, {
  String? actionName,
}) {
  final isDark = state.isDarkMode;
  final cardBg =
      isDark ? AppTheme.darkSecondarySurface : AppTheme.lightCardSurface;
  final textPrimary =
      isDark ? AppTheme.darkTextPrimary : AppTheme.lightTextPrimary;
  final textMuted = isDark ? AppTheme.darkTextMuted : AppTheme.lightTextMuted;
  final primary =
      isDark ? AppTheme.darkLightGreenAccent : const Color(0xFF1B4D2E);

  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: cardBg,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (sheetCtx) {
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: textMuted.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 18),
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: const Color(0xFFD4AF63).withValues(alpha: 0.16),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.lock_outline_rounded,
                  color: Color(0xFFC49A3E),
                  size: 28,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                state.isTamil ? 'உள்நுழைவு தேவை' : 'Demo Sign-In Required',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                actionName != null
                    ? (state.isTamil
                        ? '$actionName செய்ய விவசாயி அல்லது வாடிக்கையாளர் டெமோ கணக்கில் உள்நுழையவும்.'
                        : 'To $actionName, please sign in using Farmer Demo or Customer Demo on the login screen.')
                    : (state.isTamil
                        ? 'இந்தச் செயல்பாட்டிற்கு விவசாயி அல்லது வாடிக்கையாளர் டெமோ கணக்கில் உள்நுழையவும்.'
                        : 'Guest access allows browsing public listings only. Please select Farmer Demo or Customer Demo to continue.'),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13,
                  height: 1.45,
                  color: textMuted,
                ),
              ),
              const SizedBox(height: 22),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () async {
                    Navigator.of(sheetCtx).pop();
                    await performAppLogout(context, state);
                  },
                  icon: const Icon(Icons.login_rounded, size: 18),
                  label: Text(
                    state.isTamil
                        ? 'உள்நுழைவு பக்கத்திற்கு செல்லவும்'
                        : 'Go to Login Screen',
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1B4D2E),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () => Navigator.of(sheetCtx).pop(),
                child: Text(
                  state.isTamil ? 'தொடர்ந்து பார்க்கவும்' : 'Keep Browsing',
                  style: TextStyle(color: primary, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

/// Compact indicator banner shown whenever Demo Mode or Guest Mode is active.
class DemoModeBanner extends StatelessWidget {
  final FarmFlowState state;

  const DemoModeBanner({
    super.key,
    required this.state,
  });

  @override
  Widget build(BuildContext context) {
    if (!state.isDemoMode) return const SizedBox.shrink();

    final isGuest = state.isGuest;
    final bgColor = isGuest
        ? const Color(0xFF2B2415)
        : const Color(0xFF112A1D);
    final accentColor = isGuest
        ? const Color(0xFFE6C87A)
        : const Color(0xFF8FD99A);

    return Material(
      color: bgColor,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          child: Row(
            children: [
              Icon(
                isGuest ? Icons.visibility_outlined : Icons.science_outlined,
                size: 15,
                color: accentColor,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  isGuest
                      ? (state.isTamil
                          ? 'விருந்தினர் முறை • பொதுப் பார்வை மட்டும்'
                          : 'Guest Mode • Public browse only')
                      : (state.isTamil
                          ? '${state.activeRoleLabel} • மாதிரித் தரவு மட்டுமே'
                          : '${state.activeRoleLabel} • Sample data only'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: accentColor,
                  ),
                ),
              ),
              if (!isGuest)
                InkWell(
                  onTap: () {
                    state.resetDemoData();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          state.isTamil
                              ? 'டெமோ தரவு மீட்டமைக்கப்பட்டது'
                              : 'Demo sample data reset.',
                        ),
                        duration: const Duration(seconds: 2),
                      ),
                    );
                  },
                  borderRadius: BorderRadius.circular(8),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    child: Text(
                      state.isTamil ? 'மீட்டமை' : 'Reset',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFFE6C87A),
                      ),
                    ),
                  ),
                ),
              const SizedBox(width: 4),
              InkWell(
                onTap: () => performAppLogout(context, state),
                borderRadius: BorderRadius.circular(8),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  child: Text(
                    isGuest
                        ? (state.isTamil ? 'உள்நுழைக' : 'Sign In')
                        : (state.isTamil ? 'மாற்று' : 'Switch'),
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
