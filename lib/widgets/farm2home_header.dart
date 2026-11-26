import 'package:flutter/material.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import 'language_picker_sheet.dart';

class Farm2HomeHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final VoidCallback? onBack;
  final bool showBack;
  final Widget? leading;
  final List<Widget>? actions;

  const Farm2HomeHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.onBack,
    this.showBack = true,
    this.leading,
    this.actions,
  });

  @override
  Widget build(BuildContext context) {
    final state = FarmFlowProvider.of(context);
    final isDark = state.isDarkMode;
    final primary = isDark ? AppTheme.darkLightGreenAccent : AppTheme.lightPrimary;
    final textPrimary = isDark ? AppTheme.darkTextPrimary : AppTheme.lightTextPrimary;
    final textMuted = isDark ? AppTheme.darkTextMuted : AppTheme.lightTextMuted;
    final surface = isDark ? AppTheme.darkSecondarySurface : AppTheme.lightCardSurface;
    final border = isDark ? AppTheme.darkBorder : AppTheme.lightBorder;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: surface,
        border: Border(
          bottom: BorderSide(color: border, width: 0.8),
        ),
        boxShadow: isDark
            ? null
            : const [
                BoxShadow(
                  color: Color(0x0A1B4D2E),
                  blurRadius: 8,
                  offset: Offset(0, 2),
                ),
              ],
      ),
      child: SafeArea(
        bottom: false,
        child: Row(
          children: [
            if (showBack)
              Container(
                margin: const EdgeInsets.only(right: 12),
                child: InkWell(
                  onTap: onBack ?? () => Navigator.of(context).maybePop(),
                  borderRadius: BorderRadius.circular(24),
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: isDark ? AppTheme.darkCardSurface : AppTheme.lightSecondarySurface,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.arrow_back,
                      color: textPrimary,
                      size: 20,
                    ),
                  ),
                ),
              )
            else if (leading != null)
              Container(
                margin: const EdgeInsets.only(right: 12),
                child: leading!,
              ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(4),
                        margin: const EdgeInsets.only(right: 6),
                        decoration: BoxDecoration(
                          color: primary.withAlpha(isDark ? 40 : 25),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Icon(Icons.eco, color: primary, size: 14),
                      ),
                      Flexible(
                        child: Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                            color: textPrimary,
                            letterSpacing: -0.2,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 1),
                    Text(
                      subtitle!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11,
                        color: textMuted,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            ...?actions,
            // Language pill
            Container(
              margin: const EdgeInsets.only(left: 6),
              child: InkWell(
                onTap: () => LanguagePickerSheet.show(context),
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: isDark ? AppTheme.darkCardSurface : AppTheme.lightSecondarySurface,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: border, width: 0.6),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.translate, size: 13, color: primary),
                      const SizedBox(width: 4),
                      Text(
                        state.currentLanguageDisplayName,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: primary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            // Theme toggle
            Container(
              margin: const EdgeInsets.only(left: 6),
              child: InkWell(
                onTap: () => state.toggleTheme(),
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: isDark ? AppTheme.darkCardSurface : AppTheme.lightSecondarySurface,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
                    size: 18,
                    color: textPrimary,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
