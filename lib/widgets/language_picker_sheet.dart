import 'package:flutter/material.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';

/// Clean language selector bottom sheet.
/// Supports all 6 languages: English, தமிழ், हिन्दी, മലയാളം, తెలుగు, ಕನ್ನಡ
/// Works in both light and dark mode.
/// Shows a checkmark next to the currently selected language.
class LanguagePickerSheet extends StatelessWidget {
  const LanguagePickerSheet({super.key});

  static const List<_LangOption> _languages = [
    _LangOption(code: 'en', displayName: 'English', nativeName: 'English', flag: '🇬🇧'),
    _LangOption(code: 'ta', displayName: 'Tamil', nativeName: 'தமிழ்', flag: '🌾'),
    _LangOption(code: 'hi', displayName: 'Hindi', nativeName: 'हिन्दी', flag: '🇮🇳'),
    _LangOption(code: 'ml', displayName: 'Malayalam', nativeName: 'മലയാളം', flag: '🌿'),
    _LangOption(code: 'te', displayName: 'Telugu', nativeName: 'తెలుగు', flag: '🌱'),
    _LangOption(code: 'kn', displayName: 'Kannada', nativeName: 'ಕನ್ನಡ', flag: '🌻'),
  ];

  /// Show the language picker as a modal bottom sheet.
  static void show(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const LanguagePickerSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = FarmFlowProvider.of(context);
    final isDark = state.isDarkMode;
    final selectedCode = state.languageCode;
    final cs = Theme.of(context).colorScheme;

    final sheetBg = isDark ? AppTheme.darkSecondarySurface : AppTheme.lightCardSurface;
    final handleColor = isDark ? AppTheme.darkBorder : AppTheme.lightBorder;
    final titleColor = isDark ? AppTheme.darkTextPrimary : AppTheme.lightTextPrimary;
    final dividerColor = isDark ? AppTheme.darkBorder : AppTheme.lightBorder;

    return Container(
      decoration: BoxDecoration(
        color: sheetBg,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Drag handle
            Padding(
              padding: const EdgeInsets.only(top: 12, bottom: 4),
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: handleColor,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),

            // Title
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: Row(
                children: [
                  Icon(
                    Icons.language,
                    color: cs.primary,
                    size: 22,
                  ),
                  const SizedBox(width: 10),
                  Text(
                    state.tr('selectLanguage'),
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: titleColor,
                    ),
                  ),
                ],
              ),
            ),

            Divider(color: dividerColor, height: 1),

            // Language list
            ..._languages.map((lang) {
              final isSelected = lang.code == selectedCode;
              return _LangTile(
                lang: lang,
                isSelected: isSelected,
                isDark: isDark,
                onTap: () {
                  state.setLanguage(lang.code);
                  Navigator.pop(context);
                },
              );
            }),

            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}

class _LangTile extends StatelessWidget {
  final _LangOption lang;
  final bool isSelected;
  final bool isDark;
  final VoidCallback onTap;

  const _LangTile({
    required this.lang,
    required this.isSelected,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final textPrimary = isDark ? AppTheme.darkTextPrimary : AppTheme.lightTextPrimary;
    final textMuted = isDark ? AppTheme.darkTextMuted : AppTheme.lightTextMuted;
    final selectedBg = isDark
        ? AppTheme.darkPrimaryGreen.withAlpha(40)
        : AppTheme.lightPrimary.withAlpha(18);

    return InkWell(
      onTap: onTap,
      child: Container(
        color: isSelected ? selectedBg : Colors.transparent,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        child: Row(
          children: [
            // Flag / Icon
            Container(
              width: 36,
              height: 36,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: isDark
                    ? AppTheme.darkCardSurface
                    : AppTheme.lightSecondarySurface,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                lang.flag,
                style: const TextStyle(fontSize: 18),
              ),
            ),
            const SizedBox(width: 14),

            // Language names
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    lang.nativeName,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                      color: isSelected ? cs.primary : textPrimary,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (lang.displayName != lang.nativeName)
                    Text(
                      lang.displayName,
                      style: TextStyle(
                        fontSize: 12,
                        color: textMuted,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                ],
              ),
            ),

            // Selected checkmark
            if (isSelected)
              Icon(
                Icons.check_circle,
                color: cs.primary,
                size: 22,
              )
            else
              const SizedBox(width: 22),
          ],
        ),
      ),
    );
  }
}

class _LangOption {
  final String code;
  final String displayName;
  final String nativeName;
  final String flag;

  const _LangOption({
    required this.code,
    required this.displayName,
    required this.nativeName,
    required this.flag,
  });
}
