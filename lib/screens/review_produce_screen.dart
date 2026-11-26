import 'package:flutter/material.dart';
import '../models/crop_catalogue.dart';
import '../models/produce_model.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/farm2home_header.dart';
import 'ai_analysis_screen.dart';
import 'register_produce_screen.dart';

class ReviewProduceScreen extends StatelessWidget {
  final ProduceRegistration registration;

  const ReviewProduceScreen({
    super.key,
    required this.registration,
  });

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

    final cropItem = MasterCropCatalogue.findByName(registration.crop);
    final totalRealization = cropItem.basePricePerKg * registration.quantityKg;

    return Scaffold(
      backgroundColor: isDark ? AppTheme.darkBg : AppTheme.lightBg,
      body: Column(
        children: [
          Farm2HomeHeader(
            title: state.tr('reviewProduce'),
            subtitle: state.tr('readyForAiMatch'),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              children: [
                // Stepper Header
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: cardBg,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: border, width: 0.8),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 22,
                                height: 22,
                                decoration: BoxDecoration(
                                  color: AppTheme.success,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.check, size: 14, color: Colors.white),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                state.tr('produceEntryDone'),
                                style: TextStyle(fontSize: 12, color: textMuted),
                              ),
                            ],
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: isDark ? AppTheme.darkCardSurface : const Color(0xFFE8F5E9),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              children: [
                                Icon(Icons.auto_awesome, size: 13, color: primary),
                                const SizedBox(width: 4),
                                Text(
                                  state.tr('aiReviewStep'),
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: primary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: 0.75,
                          backgroundColor: surfaceContainer,
                          valueColor: AlwaysStoppedAnimation<Color>(primaryBtnBg),
                          minHeight: 6,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // AI Match Advisory Card
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: isDark ? AppTheme.darkSecondarySurface : const Color(0xFFEEF2FF),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isDark ? AppTheme.darkBorder : const Color(0xFFC7D2FE),
                      width: 1,
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: isDark ? AppTheme.darkCardSurface : Colors.white,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          Icons.auto_awesome,
                          color: isDark ? AppTheme.darkAiPurple : AppTheme.lightAiPurple,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              state.isTamil ? 'AI தானியங்கி வாய்ப்பு சரிபார்ப்பு' : 'Instant AI Multi-Factor Match',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: isDark ? AppTheme.darkTextPrimary : const Color(0xFF3749A6),
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              state.isTamil
                                  ? 'உங்கள் விளைபொருள் விவரங்களை கொண்டு 14 கொள்முதல் மையங்களை AI ஆய்வு செய்ய தயாராக உள்ளது.'
                                  : 'Farm2Home will analyze optimal mandi procurement options, queue times & peak payouts.',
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

                // Produce Specification Ledger Card
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: cardBg,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: border, width: 0.8),
                    boxShadow: isDark
                        ? null
                        : const [
                            BoxShadow(
                              color: Color(0x0D1B4D2E),
                              blurRadius: 10,
                              offset: Offset(0, 3),
                            ),
                          ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 44,
                                height: 44,
                                decoration: BoxDecoration(
                                  color: primary.withAlpha(isDark ? 40 : 25),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(Icons.grass, color: primary, size: 24),
                              ),
                              const SizedBox(width: 12),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    cropItem.nameEn,
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w800,
                                      color: textPrimary,
                                    ),
                                  ),
                                  Text(
                                    cropItem.nameTa,
                                    style: TextStyle(fontSize: 12, color: textMuted),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          InkWell(
                            onTap: () {
                              Navigator.of(context).pushReplacement(
                                MaterialPageRoute(
                                  builder: (_) => RegisterProduceScreen(initialRegistration: registration),
                                ),
                              );
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                              decoration: BoxDecoration(
                                color: surfaceContainer,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                children: [
                                  Icon(Icons.edit, size: 13, color: primary),
                                  const SizedBox(width: 4),
                                  Text(
                                    state.tr('edit'),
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
                      const SizedBox(height: 16),

                      // Quantity & Total Realization Box
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: surfaceContainer,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  state.tr('totalQuantity'),
                                  style: TextStyle(fontSize: 11, color: textMuted),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${registration.quantityKg.toStringAsFixed(0)} KG',
                                  style: TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w800,
                                    color: primary,
                                  ),
                                ),
                              ],
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  state.tr('estMandiRealization'),
                                  style: TextStyle(fontSize: 11, color: textMuted),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '₹${totalRealization.toStringAsFixed(0)}',
                                  style: TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w800,
                                    color: AppTheme.success,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Attributes Detail List
                      _buildDetailRow(
                        icon: Icons.schedule,
                        label: state.tr('harvestTime'),
                        value: registration.harvestTime,
                        textPrimary: textPrimary,
                        textMuted: textMuted,
                        primary: primary,
                      ),
                      const Divider(height: 16),
                      _buildDetailRow(
                        icon: Icons.location_on_outlined,
                        label: state.tr('farmLocation'),
                        value: '${registration.location}, Tamil Nadu',
                        textPrimary: textPrimary,
                        textMuted: textMuted,
                        primary: primary,
                      ),
                      const Divider(height: 16),
                      _buildDetailRow(
                        icon: Icons.hourglass_top,
                        label: state.tr('dispatchUrgency'),
                        value: 'Optimal within 36 hrs',
                        textPrimary: textPrimary,
                        textMuted: textMuted,
                        primary: primary,
                      ),
                      const Divider(height: 16),
                      _buildDetailRow(
                        icon: Icons.verified_outlined,
                        label: state.tr('produceQuality'),
                        value: registration.qualityGrade,
                        textPrimary: textPrimary,
                        textMuted: textMuted,
                        primary: primary,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Run AI Optimization CTA
                SizedBox(
                  height: 52,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => AiAnalysisScreen(registration: registration),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryBtnBg,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.auto_awesome, size: 20),
                        const SizedBox(width: 8),
                        Text(
                          state.isTamil
                              ? 'AI ஆய்வு தொடங்கு'
                              : 'Run AI Optimization Analysis',
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Icon(Icons.arrow_forward, size: 18),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow({
    required IconData icon,
    required String label,
    required String value,
    required Color textPrimary,
    required Color textMuted,
    required Color primary,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: primary),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(fontSize: 11, color: textMuted),
              ),
              const SizedBox(height: 1),
              Text(
                value,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: textPrimary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
