import 'package:flutter/material.dart';
import '../models/crop_catalogue.dart';
import '../models/produce_model.dart';
import '../models/recommendation_model.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/farm2home_header.dart';
import 'compare_centres_screen.dart';
import 'slot_booking_screen.dart';

class AiAlternativesScreen extends StatelessWidget {
  final ProduceRegistration registration;
  final dynamic recommendation;

  const AiAlternativesScreen({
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
    final basePrice = cropItem.basePricePerKg;

    // 3 Canonical Alternatives
    final alt1 = AlternativeCentre(
      name: 'Perundurai Regulated Agro Market',
      distanceKm: 8.4,
      waitingTimeMinutes: 35,
      predictedPrice: basePrice + 1.5,
      demand: 'VERY HIGH',
      tradeoffTag: 'BEST VALUE',
      score: 92.0,
      reasonEn: 'Highest price realization (+₹1.50/kg) with moderate queue time.',
      reasonTa: 'உச்ச லாப விலை (+₹1.50/கிலோ), மிதமான காத்திருப்பு நேரம்.',
    );

    final alt2 = AlternativeCentre(
      name: 'Bhavani Sub-Centre Express Gate',
      distanceKm: 12.1,
      waitingTimeMinutes: 12,
      predictedPrice: basePrice - 1.0,
      demand: 'HIGH',
      tradeoffTag: 'FASTEST INTAKE',
      score: 88.5,
      reasonEn: 'Quickest turnaround (12 mins wait) for express unloading.',
      reasonTa: 'மிக விரைவான இறக்குமதி (12 நிமிடம் மட்டும்), உடனடி விற்பனை.',
    );

    final alt3 = AlternativeCentre(
      name: 'Modakkurichi Local Intake Point',
      distanceKm: 3.8,
      waitingTimeMinutes: 25,
      predictedPrice: basePrice,
      demand: 'MODERATE',
      tradeoffTag: 'SAFEST / LOW RISK',
      score: 86.0,
      reasonEn: 'Nearest distance (3.8 km) with lowest transit fuel cost.',
      reasonTa: 'மிக அருகிலுள்ள மையம் (3.8 கி.மீ), குறைவான போக்குவரத்து செலவு.',
    );

    final alternatives = [alt1, alt2, alt3];

    return Scaffold(
      backgroundColor: isDark ? AppTheme.darkBg : AppTheme.lightBg,
      body: Column(
        children: [
          Farm2HomeHeader(
            title: state.isTamil ? 'மாற்று மையங்கள்' : 'AI Alternatives',
            subtitle: state.isTamil ? '3 மாற்று வாய்ப்புகள்' : '3 Evaluated Options',
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              children: [
                // Info Banner
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isDark ? AppTheme.darkSecondarySurface : const Color(0xFFEEF2FF),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: isDark ? AppTheme.darkBorder : const Color(0xFFC7D2FE),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.info_outline, color: primary, size: 20),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          state.isTamil
                              ? 'உங்கள் வசதிக்கேற்ப விலை, நேரம் மற்றும் தொலைவை ஒப்பிட்டு தேர்வு செய்யவும்.'
                              : 'Select an alternative based on higher price, faster queue, or nearest distance.',
                          style: TextStyle(fontSize: 11, color: textPrimary),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // 3 Alternative Cards
                ...alternatives.map((alt) {
                  final Color tagColor = switch (alt.tradeoffTag) {
                    'BEST VALUE' => AppTheme.success,
                    'FASTEST INTAKE' => Colors.blue.shade700,
                    'SAFEST / LOW RISK' => AppTheme.warning,
                    _ => primary,
                  };

                  final double totalAltRealization = alt.predictedPrice * registration.quantityKg;

                  return Container(
                    margin: const EdgeInsets.only(bottom: 14),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: cardBg,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: border, width: 0.8),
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
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: tagColor.withAlpha(isDark ? 50 : 25),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                alt.tradeoffTag,
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w900,
                                  color: tagColor,
                                  letterSpacing: 0.3,
                                ),
                              ),
                            ),
                            Text(
                              '${alt.score} Score',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: primary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),

                        Text(
                          alt.name,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: textPrimary,
                          ),
                        ),
                        const SizedBox(height: 8),

                        // Metric Row
                        Row(
                          children: [
                            Expanded(
                              child: _buildMiniMetric(
                                label: state.isTamil ? 'விலை' : 'Price',
                                value: '₹${alt.predictedPrice.toStringAsFixed(0)}/kg',
                                color: primary,
                                textMuted: textMuted,
                              ),
                            ),
                            Expanded(
                              child: _buildMiniMetric(
                                label: state.isTamil ? 'காத்திருப்பு' : 'Wait Time',
                                value: '${alt.waitingTimeMinutes} mins',
                                color: textPrimary,
                                textMuted: textMuted,
                              ),
                            ),
                            Expanded(
                              child: _buildMiniMetric(
                                label: state.isTamil ? 'தொலைவு' : 'Distance',
                                value: '${alt.distanceKm.toStringAsFixed(1)} km',
                                color: textPrimary,
                                textMuted: textMuted,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),

                        // Realization summary
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: surfaceContainer,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                state.isTamil ? 'உத்தேச மொத்த வரவு:' : 'Est. Total Payout:',
                                style: TextStyle(fontSize: 11, color: textMuted),
                              ),
                              Text(
                                '₹${totalAltRealization.toStringAsFixed(0)}',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w800,
                                  color: AppTheme.success,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 8),

                        Text(
                          state.isTamil ? alt.reasonTa : alt.reasonEn,
                          style: TextStyle(fontSize: 11, color: textMuted),
                        ),
                        const SizedBox(height: 12),

                        // Select & Book CTA
                        SizedBox(
                          width: double.infinity,
                          height: 42,
                          child: ElevatedButton(
                            onPressed: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => SlotBookingScreen(
                                    registration: registration,
                                    centreName: alt.name,
                                    centreAddress: '${alt.name}, Tamil Nadu',
                                    predictedPricePerKg: alt.predictedPrice,
                                    initialSlot: '2:00 PM - 3:00 PM',
                                  ),
                                ),
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: primaryBtnBg,
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            child: Text(
                              state.isTamil ? 'இந்த மையத்தை தேர்வு செய்' : 'Select & Book This Centre',
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }),

                const SizedBox(height: 10),

                // Compare All Grid CTA
                SizedBox(
                  height: 48,
                  child: OutlinedButton(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const CompareCentresScreen(),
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
                        const Icon(Icons.table_chart_outlined, size: 18),
                        const SizedBox(width: 8),
                        Text(
                          state.isTamil
                              ? 'அனைத்து மையங்கள் அட்டவணை ஒப்பீடு'
                              : 'Compare All Centres in Grid Matrix',
                          style: const TextStyle(
                            fontSize: 13,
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

  Widget _buildMiniMetric({
    required String label,
    required String value,
    required Color color,
    required Color textMuted,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(fontSize: 10, color: textMuted),
        ),
        const SizedBox(height: 1),
        Text(
          value,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w800,
            color: color,
          ),
        ),
      ],
    );
  }
}
