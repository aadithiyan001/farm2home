import 'package:flutter/material.dart';
import '../models/crop_catalogue.dart';
import '../models/produce_model.dart';
import '../services/ai_procurement_service.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/farm2home_header.dart';
import '../widgets/radar_scanner_widget.dart';
import 'ai_recommendation_screen.dart';

class AiAnalysisScreen extends StatefulWidget {
  final ProduceRegistration registration;

  const AiAnalysisScreen({
    super.key,
    required this.registration,
  });

  @override
  State<AiAnalysisScreen> createState() => _AiAnalysisScreenState();
}

class _AiAnalysisScreenState extends State<AiAnalysisScreen> {
  DetailedAiRecommendation? _recommendation;
  bool _isLoading = true;
  double _progress = 0.2;

  @override
  void initState() {
    super.initState();
    _computeAi();
  }

  void _computeAi() async {
    // Step 1: Simulate scanning
    await Future.delayed(const Duration(milliseconds: 600));
    if (mounted) setState(() => _progress = 0.65);

    final rec = await AiProcurementService.computeRecommendation(widget.registration);

    await Future.delayed(const Duration(milliseconds: 600));
    if (mounted) {
      setState(() {
        _recommendation = rec;
        _progress = 1.0;
        _isLoading = false;
      });
      // Save in state
      FarmFlowProvider.of(context).setCurrentRecommendation(rec);
    }
  }

  void _proceedToRecommendation() {
    if (_recommendation == null) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => AiRecommendationScreen(
          registration: widget.registration,
          recommendation: _recommendation!,
        ),
      ),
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

    final cropItem = MasterCropCatalogue.findByName(widget.registration.crop);

    return Scaffold(
      backgroundColor: isDark ? AppTheme.darkBg : AppTheme.lightBg,
      body: Column(
        children: [
          Farm2HomeHeader(
            title: state.isTamil ? 'செயற்கை நுண்ணறிவு ஆய்வு' : 'AI Analysis',
            subtitle: 'Farm2Home Agri-Intelligence',
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              children: [
                // Target Produce Header Badge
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
                        child: Icon(Icons.grass, color: primary, size: 24),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${widget.registration.quantityKg.toStringAsFixed(0)} kg ${widget.registration.crop}',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                                color: textPrimary,
                              ),
                            ),
                            const SizedBox(height: 1),
                            Text(
                              '${widget.registration.farmerName} • ${widget.registration.location}, Tamil Nadu',
                              style: TextStyle(fontSize: 11, color: textMuted),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: isDark ? AppTheme.darkSecondarySurface : const Color(0xFFE8F5E9),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 6,
                              height: 6,
                              decoration: BoxDecoration(
                                color: AppTheme.success,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              'Live Scan',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: primary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Radar Scanner HUD Box
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: cardBg,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: border, width: 0.8),
                    boxShadow: isDark
                        ? null
                        : const [
                            BoxShadow(
                              color: Color(0x0F1B4D2E),
                              blurRadius: 16,
                              offset: Offset(0, 4),
                            ),
                          ],
                  ),
                  child: Column(
                    children: [
                      Stack(
                        alignment: Alignment.center,
                        children: [
                          RadarScannerWidget(size: 190),
                          Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                _isLoading ? Icons.auto_awesome : Icons.verified,
                                color: primary,
                                size: 28,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${(_progress * 100).toInt()}%',
                                style: TextStyle(
                                  fontSize: 26,
                                  fontWeight: FontWeight.w900,
                                  color: primary,
                                  letterSpacing: -0.5,
                                ),
                              ),
                              Text(
                                _isLoading
                                    ? (state.isTamil ? 'ஆய்வு நடைபெறுகிறது...' : 'Scanning Hubs...')
                                    : (state.isTamil ? 'ஆய்வு நிறைவடைந்தது' : 'Analysis Complete'),
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: textPrimary,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Ticker feed
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: surfaceContainer,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(
                                color: AppTheme.success,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                state.isTamil
                                    ? '14 மையங்கள், 8 மொத்த கொள்முதலாளிகள் நேரலை ஆய்வு செய்யப்பட்டுள்ளது'
                                    : 'Scanned 14 Procurement Centres, 8 Wholesalers & Live Mandis',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: textPrimary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Computed Trade Factors Section
                Text(
                  state.isTamil ? 'மதிப்பீட்டு காரணிகள்' : 'Computed Trade Factors',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: textPrimary,
                  ),
                ),
                const SizedBox(height: 10),

                // Factor 1: Demand Index
                _buildFactorCard(
                  icon: Icons.trending_up,
                  title: state.isTamil ? 'தேவை குறியீடு' : 'Demand Index',
                  subtitle: state.isTamil ? 'கோயம்புத்தூர் & பெருந்துறை சந்தைகளில் உச்ச தேவை' : 'Surge in regional bulk APMC markets',
                  value: '96/100',
                  badge: 'VERY HIGH',
                  color: AppTheme.success,
                  cardBg: cardBg,
                  border: border,
                  textPrimary: textPrimary,
                  textMuted: textMuted,
                ),
                const SizedBox(height: 10),

                // Factor 2: Price Realization
                _buildFactorCard(
                  icon: Icons.payments,
                  title: state.isTamil ? 'உத்தேச கொள்முதல் விலை' : 'Price Realization Potential',
                  subtitle: state.isTamil ? 'வழக்கமான பண்ணை விலையை விட +₹3.50 அதிகம்' : '+₹3.50/kg higher than local farmgate rate',
                  value: '₹${cropItem.basePricePerKg.toStringAsFixed(0)}/kg',
                  badge: '+12% Premium',
                  color: primary,
                  cardBg: cardBg,
                  border: border,
                  textPrimary: textPrimary,
                  textMuted: textMuted,
                ),
                const SizedBox(height: 10),

                // Factor 3: Queue Congestion
                _buildFactorCard(
                  icon: Icons.schedule,
                  title: state.isTamil ? 'காத்திருப்பு நேரம்' : 'Queue Congestion Factor',
                  subtitle: state.isTamil ? 'மதியம் 2:00 மணி நேரத்திற்கு குறைந்த நெரிசல்' : 'Lowest turnaround time (20 mins) at 2:00 PM',
                  value: '20 mins',
                  badge: 'MINIMAL WAIT',
                  color: primary,
                  cardBg: cardBg,
                  border: border,
                  textPrimary: textPrimary,
                  textMuted: textMuted,
                ),
                const SizedBox(height: 10),

                // Factor 4: Spoilage & Freshness Risk
                _buildFactorCard(
                  icon: Icons.hourglass_top,
                  title: state.isTamil ? 'அழுகல் அபாய அளவு' : 'Freshness Spoilage Window',
                  subtitle: state.isTamil ? 'விரைவு போக்குவரத்து மூலம் 100% தரம் உறுதி' : 'Direct cold intake ensures zero post-harvest loss',
                  value: 'Very Low',
                  badge: 'OPTIMAL',
                  color: AppTheme.success,
                  cardBg: cardBg,
                  border: border,
                  textPrimary: textPrimary,
                  textMuted: textMuted,
                ),
                const SizedBox(height: 24),

                // View Recommendation CTA
                SizedBox(
                  height: 52,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _proceedToRecommendation,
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
                              ? 'சிறந்த பரிந்துரையை காண்க'
                              : 'View Best AI Recommendation',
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

  Widget _buildFactorCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required String value,
    required String badge,
    required Color color,
    required Color cardBg,
    required Color border,
    required Color textPrimary,
    required Color textMuted,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: border, width: 0.8),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withAlpha(25),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: textPrimary,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  subtitle,
                  style: TextStyle(fontSize: 11, color: textMuted),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                value,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: color,
                ),
              ),
              const SizedBox(height: 2),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: color.withAlpha(20),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  badge,
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
