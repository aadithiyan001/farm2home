import 'package:flutter/material.dart';
import '../models/tamil_nadu_districts.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/farm2home_header.dart';

// ============================================================
// MARKET INSIGHTS SCREEN — Farm2Home
// Matches Screenshot 8: Real-time price trends, Crop & District dropdowns,
// Timeframe selector (7D, 1M, 3M, 6M, 1Y), Bezier sparkline chart,
// Market Demand, Supply Status, and Nearby Mandi comparisons.
// ============================================================

class PriceInsightsScreen extends StatefulWidget {
  final String initialCrop;

  const PriceInsightsScreen({super.key, this.initialCrop = 'Tomato'});

  @override
  State<PriceInsightsScreen> createState() => _PriceInsightsScreenState();
}

class _PriceInsightsScreenState extends State<PriceInsightsScreen> {
  late String _selectedCrop;
  late String _selectedDistrict;
  String _selectedTimeframe = '7D';

  final List<String> _crops = const [
    'Tomato',
    'Onion',
    'Chilli',
    'Potato',
    'Banana',
    'Turmeric',
    'Coconut',
    'Paddy',
    'Groundnut',
  ];

  final Map<String, double> _basePrices = {
    'Tomato': 48.0,
    'Onion': 36.0,
    'Chilli': 60.0,
    'Potato': 30.0,
    'Banana': 35.0,
    'Turmeric': 120.0,
    'Coconut': 28.0,
    'Paddy': 32.0,
    'Groundnut': 65.0,
  };

  @override
  void initState() {
    super.initState();
    _selectedCrop = widget.initialCrop;
    _selectedDistrict = 'Erode';
  }

  @override
  Widget build(BuildContext context) {
    final state = FarmFlowProvider.of(context);
    final isDark = state.isDarkMode;

    final cardBg = isDark ? AppTheme.darkSecondarySurface : AppTheme.lightCardSurface;
    final textPrimary = isDark ? AppTheme.darkTextPrimary : AppTheme.lightTextPrimary;
    final textMuted = isDark ? AppTheme.darkTextMuted : AppTheme.lightTextMuted;
    final border = isDark ? AppTheme.darkBorder : AppTheme.lightBorder;

    final currentPrice = _basePrices[_selectedCrop] ?? 48.0;
    final lastWeekPrice = currentPrice * 0.89;
    final diff = currentPrice - lastWeekPrice;
    final changePercent = ((diff) / lastWeekPrice) * 100;

    return Scaffold(
      backgroundColor: isDark ? AppTheme.darkBg : AppTheme.lightBg,
      body: Column(
        children: [
          Farm2HomeHeader(
            title: state.isTamil ? 'சந்தை நுண்ணறிவு' : 'Market Insights',
            subtitle: 'Real-time APMC price trends & intelligence',
            onBack: () => Navigator.of(context).maybePop(),
          ),
          Expanded(
            child: ListView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              children: [
                // 1. Dual Selector: Crop & District Dropdowns
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          color: cardBg,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: border, width: 0.8),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: _selectedCrop,
                            isExpanded: true,
                            icon: const Icon(Icons.keyboard_arrow_down, size: 20),
                            items: _crops.map((c) {
                              return DropdownMenuItem(
                                value: c,
                                child: Text(c, style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: textPrimary)),
                              );
                            }).toList(),
                            onChanged: (val) {
                              if (val != null) setState(() => _selectedCrop = val);
                            },
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          color: cardBg,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: border, width: 0.8),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: _selectedDistrict,
                            isExpanded: true,
                            icon: const Icon(Icons.keyboard_arrow_down, size: 20),
                            items: TamilNaduDistricts.all.take(12).map((d) {
                              return DropdownMenuItem(
                                value: d.nameEn,
                                child: Text(
                                  state.isTamil ? d.nameTa : d.nameEn,
                                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: textPrimary),
                                ),
                              );
                            }).toList(),
                            onChanged: (val) {
                              if (val != null) setState(() => _selectedDistrict = val);
                            },
                          ),
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 14),

                // 2. Timeframe Selector Pills (7D, 1M, 3M, 6M, 1Y)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: ['7D', '1M', '3M', '6M', '1Y'].map((tf) {
                    final isSel = _selectedTimeframe == tf;
                    return InkWell(
                      onTap: () => setState(() => _selectedTimeframe = tf),
                      borderRadius: BorderRadius.circular(8),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                        decoration: BoxDecoration(
                          color: isSel ? const Color(0xFF1B4D2E) : Colors.transparent,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          tf,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: isSel ? FontWeight.bold : FontWeight.w600,
                            color: isSel ? Colors.white : textMuted,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),

                const SizedBox(height: 16),

                // 3. Price Chart Card with Sparkline & Price Tooltip Badge
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: cardBg,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: border, width: 0.8),
                  ),
                  child: Column(
                    children: [
                      // Price Badge Tooltip
                      Align(
                        alignment: Alignment.topRight,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: const Color(0xFF1B4D2E),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            '₹${currentPrice.toStringAsFixed(0)}/kg  ↑ ${changePercent.toStringAsFixed(0)}%',
                            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.white),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),

                      // Custom Bezier Sparkline Painter
                      SizedBox(
                        width: double.infinity,
                        height: 130,
                        child: CustomPaint(
                          painter: _MarketInsightSparklinePainter(),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 14),

                // 4. Stat Summary Row (Current Price • Last Week • Change)
                Row(
                  children: [
                    Expanded(
                      child: _buildSummaryBox(
                        title: state.isTamil ? 'தற்போதைய விலை' : 'Current Price',
                        value: '₹${currentPrice.toStringAsFixed(0)}/kg',
                        cardBg: cardBg,
                        border: border,
                        textPrimary: textPrimary,
                        textMuted: textMuted,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _buildSummaryBox(
                        title: state.isTamil ? 'கடந்த வாரம்' : 'Last Week',
                        value: '₹${lastWeekPrice.toStringAsFixed(0)}/kg',
                        cardBg: cardBg,
                        border: border,
                        textPrimary: textPrimary,
                        textMuted: textMuted,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _buildSummaryBox(
                        title: state.isTamil ? 'மாற்றம்' : 'Change',
                        value: '+${changePercent.toStringAsFixed(0)}%',
                        valueColor: const Color(0xFF2E7D32),
                        cardBg: cardBg,
                        border: border,
                        textPrimary: textPrimary,
                        textMuted: textMuted,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                // 5. Market Demand & Supply Status Indicators
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: cardBg,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: border, width: 0.8),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.trending_up, color: Color(0xFF2E7D32), size: 20),
                            const SizedBox(width: 8),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Market Demand', style: TextStyle(fontSize: 10, color: textMuted)),
                                const Text('High', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF1B4D2E))),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: cardBg,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: border, width: 0.8),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.inventory_2_outlined, color: Color(0xFF1B4D2E), size: 20),
                            const SizedBox(width: 8),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Supply Status', style: TextStyle(fontSize: 10, color: textMuted)),
                                const Text('Stable', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF1B4D2E))),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 18),

                // 6. Nearby Mandi Comparison Table
                Text(
                  state.isTamil ? 'அருகிலுள்ள ஒழுங்குமுறை விற்பனைக்கூடங்கள்' : 'Nearby Markets',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: textPrimary),
                ),
                const SizedBox(height: 10),

                Container(
                  decoration: BoxDecoration(
                    color: cardBg,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: border, width: 0.8),
                  ),
                  child: Column(
                    children: [
                      _buildNearbyMarketRow('Erode APMC (Local)', '₹${currentPrice.toStringAsFixed(0)}/kg', textPrimary, textMuted, isHighlighted: true),
                      Divider(height: 1, color: border),
                      _buildNearbyMarketRow('Coimbatore Mandi', '₹${(currentPrice + 2).toStringAsFixed(0)}/kg', textPrimary, textMuted),
                      Divider(height: 1, color: border),
                      _buildNearbyMarketRow('Salem Central Yard', '₹${(currentPrice - 1).toStringAsFixed(0)}/kg', textPrimary, textMuted),
                    ],
                  ),
                ),

                const SizedBox(height: 24),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static Widget _buildSummaryBox({
    required String title,
    required String value,
    Color? valueColor,
    required Color cardBg,
    required Color border,
    required Color textPrimary,
    required Color textMuted,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: border, width: 0.8),
      ),
      child: Column(
        children: [
          Text(title, style: TextStyle(fontSize: 10, color: textMuted, fontWeight: FontWeight.w500)),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: valueColor ?? textPrimary),
          ),
        ],
      ),
    );
  }

  static Widget _buildNearbyMarketRow(
    String mandiName,
    String price,
    Color textPrimary,
    Color textMuted, {
    bool isHighlighted = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            mandiName,
            style: TextStyle(
              fontSize: 13,
              fontWeight: isHighlighted ? FontWeight.bold : FontWeight.w500,
              color: textPrimary,
            ),
          ),
          Text(
            price,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: isHighlighted ? const Color(0xFF1B4D2E) : textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

class _MarketInsightSparklinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final points = [
      Offset(0, size.height * 0.75),
      Offset(size.width * 0.16, size.height * 0.70),
      Offset(size.width * 0.33, size.height * 0.80),
      Offset(size.width * 0.50, size.height * 0.55),
      Offset(size.width * 0.66, size.height * 0.60),
      Offset(size.width * 0.83, size.height * 0.35),
      Offset(size.width, size.height * 0.20),
    ];

    final path = Path();
    path.moveTo(points[0].dx, points[0].dy);
    for (int i = 0; i < points.length - 1; i++) {
      final p0 = points[i];
      final p1 = points[i + 1];
      final cpx = (p0.dx + p1.dx) / 2;
      path.cubicTo(cpx, p0.dy, cpx, p1.dy, p1.dx, p1.dy);
    }

    final fillPath = Path.from(path)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          const Color(0xFF2E7D32).withValues(alpha: 0.30),
          const Color(0xFF2E7D32).withValues(alpha: 0.02),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    canvas.drawPath(fillPath, fillPaint);

    final linePaint = Paint()
      ..color = const Color(0xFF1B4D2E)
      ..strokeWidth = 2.4
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawPath(path, linePaint);

    // End point highlight dot
    final dotPaint = Paint()..color = const Color(0xFF1B4D2E);
    final dotHaloPaint = Paint()..color = const Color(0xFF1B4D2E).withValues(alpha: 0.25);
    canvas.drawCircle(points.last, 6, dotHaloPaint);
    canvas.drawCircle(points.last, 3.5, dotPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
