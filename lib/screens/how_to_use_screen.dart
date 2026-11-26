import 'package:flutter/material.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';

class HowToUseScreen extends StatelessWidget {
  const HowToUseScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = FarmFlowProvider.of(context);
    final isDark = state.isDarkMode;

    final steps = [
      {
        'step': '1',
        'title': state.tr('htuStep1Title'),
        'desc': state.tr('htuStep1Desc'),
        'icon': Icons.agriculture,
        'color': Colors.green,
      },
      {
        'step': '2',
        'title': state.tr('htuStep2Title'),
        'desc': state.tr('htuStep2Desc'),
        'icon': Icons.auto_awesome,
        'color': Colors.purple,
      },
      {
        'step': '3',
        'title': state.tr('htuStep3Title'),
        'desc': state.tr('htuStep3Desc'),
        'icon': Icons.storefront,
        'color': Colors.blue,
      },
      {
        'step': '4',
        'title': state.tr('htuStep4Title'),
        'desc': state.tr('htuStep4Desc'),
        'icon': Icons.qr_code,
        'color': Colors.orange,
      },
      {
        'step': '5',
        'title': state.tr('htuStep5Title'),
        'desc': state.tr('htuStep5Desc'),
        'icon': Icons.account_balance_wallet,
        'color': Colors.teal,
      },
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 14.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            state.tr('howToUseTitle'),
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: isDark ? AppTheme.darkTextPrimary : AppTheme.lightTextPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            state.tr('howToUseSubtitle'),
            style: TextStyle(
              fontSize: 13,
              color: isDark ? AppTheme.darkTextMuted : AppTheme.lightTextMuted,
            ),
          ),
          const SizedBox(height: 18),

          ...steps.map((s) {
            final color = s['color'] as Color;

            return Card(
              margin: const EdgeInsets.only(bottom: 14),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: color.withAlpha(isDark ? 40 : 25),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(s['icon'] as IconData, color: color, size: 28),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            s['title'] as String,
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: isDark ? AppTheme.darkTextPrimary : AppTheme.lightTextPrimary,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            s['desc'] as String,
                            style: TextStyle(
                              fontSize: 13,
                              height: 1.4,
                              color: isDark ? AppTheme.darkTextMuted : AppTheme.lightTextMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}
