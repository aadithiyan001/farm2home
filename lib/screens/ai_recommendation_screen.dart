import 'package:flutter/material.dart';
import '../models/crop_catalogue.dart';
import '../models/produce_model.dart';
import '../models/recommendation_model.dart';
import '../services/ai_procurement_service.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/farm2home_header.dart';
import 'ai_alternatives_screen.dart';
import 'slot_booking_screen.dart';

class AiRecommendationScreen extends StatelessWidget {
  final ProduceRegistration registration;
  final dynamic recommendation;

  const AiRecommendationScreen({
    super.key,
    required this.registration,
    required this.recommendation,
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

    // Extract values dynamically for 100% type safety
    final String centreName = recommendation is DetailedAiRecommendation
        ? recommendation.recommendedCentre.name
        : (recommendation is ProcurementRecommendation
            ? recommendation.recommendedCentre.name
            : 'Erode Central Regulated Hub');

    final String centreAddress = recommendation is DetailedAiRecommendation
        ? recommendation.recommendedCentre.address
        : (recommendation is ProcurementRecommendation
            ? recommendation.recommendedCentre.address
            : 'Gate 2, Perundurai Road Agro Complex, Erode');

    final double pricePerKg = recommendation is DetailedAiRecommendation
        ? recommendation.predictedPricePerKg
        : (recommendation is ProcurementRecommendation
            ? recommendation.predictedPricePerKg
            : cropItem.basePricePerKg);

    final double totalPayout = recommendation is DetailedAiRecommendation
        ? recommendation.estimatedNetRealization
        : (recommendation is ProcurementRecommendation
            ? recommendation.estimatedTotalPayout
            : pricePerKg * registration.quantityKg);

    final int waitMins = recommendation is DetailedAiRecommendation
        ? recommendation.expectedWaitMinutes
        : (recommendation is ProcurementRecommendation
            ? recommendation.expectedWaitingTimeMinutes
            : 20);

    final double distanceKm = recommendation is DetailedAiRecommendation
        ? recommendation.recommendedCentre.distanceKm
        : (recommendation is ProcurementRecommendation
            ? recommendation.recommendedCentre.distanceKm
            : 4.2);

    final String recommendedSlot = recommendation is DetailedAiRecommendation
        ? recommendation.recommendedSlot
        : (recommendation is ProcurementRecommendation
            ? recommendation.recommendedSlot
            : '2:00 PM - 3:00 PM');

    final String rationaleText;
    if (state.languageCode == 'ta') {
      rationaleText = recommendation is DetailedAiRecommendation
          ? recommendation.rationaleTa
          : '• ஈரோடு மையத்தில் குறைந்த காத்திருப்பு நேரம் மற்றும் கூடுதல் லாப விலை.';
    } else if (state.languageCode == 'en') {
      rationaleText = recommendation is DetailedAiRecommendation
          ? recommendation.rationaleEn
          : (recommendation is ProcurementRecommendation
              ? recommendation.rationale
              : '• Erode Hub offers optimal price and lowest queue turnaround.');
    } else {
      rationaleText = '• ${state.tr('rationalePoint1')}\n• ${state.tr('rationalePoint2')}';
    }

    return Scaffold(
      backgroundColor: isDark ? AppTheme.darkBg : AppTheme.lightBg,
      body: Column(
        children: [
          Farm2HomeHeader(
            title: state.isTamil ? 'AI பரிந்துரை' : 'AI Recommendation',
            subtitle: 'Optimal What • Where • When Match',
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              children: [
                // Top Match Badge Banner
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: isDark
                          ? [AppTheme.darkPrimaryGreen, AppTheme.darkSecondarySurface]
                          : [AppTheme.lightPrimaryDark, AppTheme.lightPrimary],
                    ),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x1F1B4D2E),
                        blurRadius: 10,
                        offset: Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.stars_rounded, color: Colors.amber, size: 22),
                          const SizedBox(width: 8),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                state.tr('bestAiRecommendation'),
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w900,
                                  color: Colors.white,
                                  letterSpacing: 0.5,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '₹${pricePerKg.toStringAsFixed(2)}/kg • ${state.tr('highDemand')} • $waitMins ${state.tr('min')}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.white24,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          state.tr('topRealization'),
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Prototype Notice
                Container(
                  margin: const EdgeInsets.only(top: 8),
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: isDark ? AppTheme.darkSecondarySurface : const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: border, width: 0.6),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.info_outline, size: 14, color: textMuted),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          state.tr('prototypeNotice'),
                          style: TextStyle(fontSize: 10, color: textMuted),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),

                // Recommended Centre Hero Card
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
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: primary.withAlpha(isDark ? 40 : 25),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(Icons.storefront, color: primary, size: 26),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  centreName,
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w800,
                                    color: textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  centreAddress,
                                  style: TextStyle(fontSize: 12, color: textMuted),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Metrics 3x2 Grid (Price, Payout, Waiting, Distance, Demand, Freshness)
                      Row(
                        children: [
                          Expanded(
                            child: _buildMetricTile(
                              title: state.tr('predictedPrice'),
                              value: '₹${pricePerKg.toStringAsFixed(2)}/kg',
                              icon: Icons.payments,
                              color: primary,
                              surfaceContainer: surfaceContainer,
                              textMuted: textMuted,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _buildMetricTile(
                              title: state.tr('totalPayout'),
                              value: '₹${totalPayout.toStringAsFixed(0)}',
                              icon: Icons.account_balance_wallet,
                              color: AppTheme.success,
                              surfaceContainer: surfaceContainer,
                              textMuted: textMuted,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: _buildMetricTile(
                              title: state.tr('waitingTime'),
                              value: '$waitMins mins',
                              icon: Icons.schedule,
                              color: primary,
                              surfaceContainer: surfaceContainer,
                              textMuted: textMuted,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _buildMetricTile(
                              title: state.tr('distance'),
                              value: '${distanceKm.toStringAsFixed(1)} km',
                              icon: Icons.near_me,
                              color: primary,
                              surfaceContainer: surfaceContainer,
                              textMuted: textMuted,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: _buildMetricTile(
                              title: state.tr('demand'),
                              value: state.tr('highDemand'),
                              icon: Icons.trending_up,
                              color: Colors.teal,
                              surfaceContainer: surfaceContainer,
                              textMuted: textMuted,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _buildMetricTile(
                              title: state.tr('freshness'),
                              value: 'Grade ${registration.qualityGrade} (Optimal)',
                              icon: Icons.eco,
                              color: AppTheme.success,
                              surfaceContainer: surfaceContainer,
                              textMuted: textMuted,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Recommended Slot Pill
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: isDark ? AppTheme.darkCardSurface : const Color(0xFFF0FDF4),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isDark ? AppTheme.darkBorder : const Color(0xFFBBF7D0),
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.alarm_on, color: AppTheme.success, size: 20),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    state.isTamil ? 'பரிந்துரைக்கப்பட்ட நேரம்' : 'Recommended Slot',
                                    style: TextStyle(fontSize: 11, color: textMuted),
                                  ),
                                  Text(
                                    recommendedSlot,
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                      color: textPrimary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: AppTheme.success.withAlpha(20),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                'Low Congestion',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.success,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Rationale Card
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: surfaceContainer,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(Icons.psychology, size: 16, color: primary),
                                const SizedBox(width: 6),
                                Text(
                                  state.isTamil ? 'AI பரிந்துரை காரணம்' : 'AI Decision Explanation',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: textPrimary,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              rationaleText,
                              style: TextStyle(
                                fontSize: 12,
                                height: 1.4,
                                color: textPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Primary CTA: Book This Slot
                SizedBox(
                  height: 52,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => SlotBookingScreen(
                            registration: registration,
                            centreName: centreName,
                            centreAddress: centreAddress,
                            predictedPricePerKg: pricePerKg,
                            initialSlot: recommendedSlot,
                          ),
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
                        const Icon(Icons.bookmark_added, size: 20),
                        const SizedBox(width: 8),
                        Text(
                          state.isTamil
                              ? 'இந்த நேரத்தை முன்பதிவு செய்க'
                              : 'Book This Recommended Slot',
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                // Secondary CTA: View Alternatives
                SizedBox(
                  height: 48,
                  child: OutlinedButton(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => AiAlternativesScreen(
                            registration: registration,
                            recommendation: recommendation,
                          ),
                        ),
                      );
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: primary,
                      side: BorderSide(color: primary, width: 1.5),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.compare_arrows, size: 18),
                        const SizedBox(width: 8),
                        Text(
                          state.isTamil
                              ? '3 மாற்று மையங்களை ஒப்பிடுக'
                              : 'View 3 AI Evaluated Alternatives',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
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

  Widget _buildMetricTile({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
    required Color surfaceContainer,
    required Color textMuted,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: surfaceContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 14, color: color),
              const SizedBox(width: 4),
              Text(
                title,
                style: TextStyle(fontSize: 11, color: textMuted),
              ),
            ],
          ),
          const SizedBox(height: 3),
          Text(
            value,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
