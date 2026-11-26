import 'package:flutter/material.dart';
import '../models/produce_model.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/farm2home_header.dart';
import 'procurement_centre_details_screen.dart';
import 'slot_booking_screen.dart';

class CompareCentresScreen extends StatefulWidget {
  final ProduceRegistration? registration;

  const CompareCentresScreen({
    super.key,
    this.registration,
  });

  @override
  State<CompareCentresScreen> createState() => _CompareCentresScreenState();
}

class _CompareCentresScreenState extends State<CompareCentresScreen> {
  String _activeFilter = 'all'; // 'all', 'price', 'fastest', 'distance'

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

    final reg = widget.registration ??
        state.currentProduce ??
        ProduceRegistration(
          farmerName: 'Ravi Kumar',
          crop: 'Tomato',
          quantityKg: 500.0,
          location: 'Erode',
        );

    final List<Map<String, dynamic>> centres = [
      {
        'id': 'ERD-HUB-01',
        'name': 'Erode Central Regulated Hub',
        'address': 'Gate 2, Perundurai Road Agro Complex, Erode',
        'distance': 4.2,
        'wait': 20,
        'price': 29.5,
        'score': 98.4,
        'badge': 'AI BEST MATCH',
        'tagColor': AppTheme.success,
        'phone': '+91 94432 01824',
        'operatingHours': '8:00 AM - 6:00 PM',
        'capacity': '85% Active',
      },
      {
        'id': 'PRD-MKT-02',
        'name': 'Perundurai Regulated Agro Market',
        'address': 'NH-544 Bypass Road, Perundurai',
        'distance': 8.4,
        'wait': 35,
        'price': 31.0,
        'score': 92.0,
        'badge': 'BEST VALUE (+₹1.50)',
        'tagColor': AppTheme.success,
        'phone': '+91 94432 55102',
        'operatingHours': '7:30 AM - 7:00 PM',
        'capacity': '92% Busy',
      },
      {
        'id': 'BHV-SUB-03',
        'name': 'Bhavani Sub-Centre Express Gate',
        'address': 'Kaveri River Road, Bhavani',
        'distance': 12.1,
        'wait': 12,
        'price': 28.5,
        'score': 88.5,
        'badge': 'FASTEST INTAKE (12m)',
        'tagColor': Colors.blue.shade700,
        'phone': '+91 94432 77301',
        'operatingHours': '8:00 AM - 5:00 PM',
        'capacity': '45% Available',
      },
      {
        'id': 'MDK-LOC-04',
        'name': 'Modakkurichi Local Intake Point',
        'address': 'Main Bazaar Road, Modakkurichi',
        'distance': 3.8,
        'wait': 25,
        'price': 29.5,
        'score': 86.0,
        'badge': 'SAFEST / NEAREST',
        'tagColor': AppTheme.warning,
        'phone': '+91 94432 99182',
        'operatingHours': '8:30 AM - 4:30 PM',
        'capacity': '60% Active',
      },
      {
        'id': 'GOBI-AGR-05',
        'name': 'Gobichettipalayam Agro Hub',
        'address': 'Sathy Main Road, Gobichettipalayam',
        'distance': 16.5,
        'wait': 40,
        'price': 28.0,
        'score': 82.0,
        'badge': 'REGIONAL MANDI',
        'tagColor': primary,
        'phone': '+91 94432 11983',
        'operatingHours': '8:00 AM - 6:00 PM',
        'capacity': '70% Active',
      },
    ];

    var filteredCentres = List<Map<String, dynamic>>.from(centres);
    if (_activeFilter == 'price') {
      filteredCentres.sort((a, b) => (b['price'] as double).compareTo(a['price'] as double));
    } else if (_activeFilter == 'fastest') {
      filteredCentres.sort((a, b) => (a['wait'] as int).compareTo(b['wait'] as int));
    } else if (_activeFilter == 'distance') {
      filteredCentres.sort((a, b) => (a['distance'] as double).compareTo(b['distance'] as double));
    }

    return Scaffold(
      backgroundColor: isDark ? AppTheme.darkBg : AppTheme.lightBg,
      body: Column(
        children: [
          Farm2HomeHeader(
            title: state.isTamil ? 'மையங்கள் ஒப்பீடு' : 'Compare Centres',
            subtitle: 'Multi-Factor Decision Matrix',
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              children: [
                // Filter Chips
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _buildFilterChip('all', state.isTamil ? 'அனைத்தும்' : 'All Centres', primaryBtnBg, border, textPrimary),
                      _buildFilterChip('price', state.isTamil ? 'அதிக விலை' : 'Highest Price', primaryBtnBg, border, textPrimary),
                      _buildFilterChip('fastest', state.isTamil ? 'விரைவு இறக்குமதி' : 'Fastest Queue', primaryBtnBg, border, textPrimary),
                      _buildFilterChip('distance', state.isTamil ? 'அருகிலுள்ள மையம்' : 'Nearest Distance', primaryBtnBg, border, textPrimary),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // Centre Cards
                ...filteredCentres.map((centre) {
                  final Color tagColor = centre['tagColor'] as Color;
                  final double price = centre['price'] as double;
                  final double estPayout = price * reg.quantityKg;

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
                                centre['badge'] as String,
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w900,
                                  color: tagColor,
                                  letterSpacing: 0.3,
                                ),
                              ),
                            ),
                            Text(
                              '${(centre['score'] as num).toStringAsFixed(1)} Score',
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
                          centre['name'] as String,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          centre['address'] as String,
                          style: TextStyle(fontSize: 11, color: textMuted),
                        ),
                        const SizedBox(height: 12),

                        // Metric Grid Box
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: surfaceContainer,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: _buildMetricItem(
                                  label: state.isTamil ? 'விலை' : 'Price/KG',
                                  value: '₹${price.toStringAsFixed(2)}',
                                  color: primary,
                                  textMuted: textMuted,
                                ),
                              ),
                              Expanded(
                                child: _buildMetricItem(
                                  label: state.isTamil ? 'காத்திருப்பு' : 'Wait Time',
                                  value: '${centre['wait']} min',
                                  color: textPrimary,
                                  textMuted: textMuted,
                                ),
                              ),
                              Expanded(
                                child: _buildMetricItem(
                                  label: state.isTamil ? 'தொலைவு' : 'Distance',
                                  value: '${centre['distance']} km',
                                  color: textPrimary,
                                  textMuted: textMuted,
                                ),
                              ),
                              Expanded(
                                child: _buildMetricItem(
                                  label: state.isTamil ? 'மொத்த வரவு' : 'Est. Total',
                                  value: '₹${estPayout.toStringAsFixed(0)}',
                                  color: AppTheme.success,
                                  textMuted: textMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),

                        // Actions: Details & Book Slot
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) => ProcurementCentreDetailsScreen(
                                        centreData: centre,
                                        registration: reg,
                                      ),
                                    ),
                                  );
                                },
                                style: OutlinedButton.styleFrom(
                                  minimumSize: const Size(0, 40),
                                  side: BorderSide(color: border),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                                child: Text(
                                  state.isTamil ? 'விவரங்கள்' : 'View Details',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: textPrimary,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: ElevatedButton(
                                onPressed: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) => SlotBookingScreen(
                                        registration: reg,
                                        centreName: centre['name'] as String,
                                        centreAddress: centre['address'] as String,
                                        predictedPricePerKg: price,
                                        initialSlot: '2:00 PM - 3:00 PM',
                                      ),
                                    ),
                                  );
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: primaryBtnBg,
                                  foregroundColor: Colors.white,
                                  minimumSize: const Size(0, 40),
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                                child: Text(
                                  state.isTamil ? 'முன்பதிவு செய்' : 'Book Slot',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                }),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String key, String label, Color primaryBtnBg, Color border, Color textPrimary) {
    final isSelected = _activeFilter == key;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: InkWell(
        onTap: () => setState(() => _activeFilter = key),
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(
            color: isSelected ? primaryBtnBg : Colors.transparent,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: isSelected ? Colors.transparent : border),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: isSelected ? Colors.white : textPrimary,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMetricItem({
    required String label,
    required String value,
    required Color color,
    required Color textMuted,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(fontSize: 10, color: textMuted)),
        const SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w800,
            color: color,
          ),
        ),
      ],
    );
  }
}
