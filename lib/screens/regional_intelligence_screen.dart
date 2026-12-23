import 'package:flutter/material.dart';
import '../models/produce_model.dart';
import '../services/ai_procurement_service.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/crop_image_widget.dart';
import 'ai_recommendation_screen.dart';
import 'demand_forecast_screen.dart';

class RegionalIntelligenceScreen extends StatefulWidget {
  const RegionalIntelligenceScreen({super.key});

  @override
  State<RegionalIntelligenceScreen> createState() =>
      _RegionalIntelligenceScreenState();
}

class _RegionalIntelligenceScreenState
    extends State<RegionalIntelligenceScreen> {
  int _selectedTab = 0;

  @override
  Widget build(BuildContext context) {
    final state = FarmFlowProvider.of(context);
    final isDark = state.isDarkMode;
    final district = state.selectedDistrict;

    final opportunities =
    AiProcurementService.getRegionalOpportunities(
      district: district,
    );

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(
        horizontal: 16.0,
        vertical: 14.0,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ============================================================
          // HEADER
          // ============================================================

          Text(
            state.tr('regionalTitle'),
            style: TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.bold,
              color: isDark
                  ? AppTheme.darkTextPrimary
                  : AppTheme.lightTextPrimary,
            ),
          ),

          const SizedBox(height: 4),

          Text(
            state.tr('regionalSubtitle'),
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 13,
              height: 1.35,
              color: isDark
                  ? AppTheme.darkTextMuted
                  : AppTheme.lightTextMuted,
            ),
          ),

          const SizedBox(height: 16),

          // ============================================================
          // DISTRICT SELECTION
          // ============================================================

          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: isDark
                  ? AppTheme.darkCardSurface
                  : AppTheme.lightCardSurface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: isDark
                    ? AppTheme.darkBorder
                    : AppTheme.lightBorder,
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Icon(
                  Icons.location_on,
                  color: isDark
                      ? AppTheme.darkLightGreenAccent
                      : AppTheme.lightPrimary,
                  size: 22,
                ),

                const SizedBox(width: 10),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        state.tr('selectDistrict'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11,
                          color: isDark
                              ? AppTheme.darkTextMuted
                              : AppTheme.lightTextMuted,
                        ),
                      ),

                      const SizedBox(height: 2),

                      Text(
                        '$district District Mandi Network',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: isDark
                              ? AppTheme.darkTextPrimary
                              : AppTheme.lightTextPrimary,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(width: 8),

                DropdownButton<String>(
                  value: district,
                  underline: const SizedBox(),
                  isDense: true,
                  icon: const Icon(Icons.keyboard_arrow_down),
                  dropdownColor: isDark
                      ? AppTheme.darkCardSurface
                      : AppTheme.lightCardSurface,
                  items: AiProcurementService.supportedDistricts.map(
                        (d) {
                      return DropdownMenuItem<String>(
                        value: d,
                        child: Text(
                          d,
                          style: TextStyle(
                            fontSize: 13,
                            color: isDark
                                ? AppTheme.darkTextPrimary
                                : AppTheme.lightTextPrimary,
                          ),
                        ),
                      );
                    },
                  ).toList(),
                  onChanged: (newDist) {
                    if (newDist != null) {
                      state.setDistrict(newDist);
                    }
                  },
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // ============================================================
          // FILTER PILLS
          // ============================================================

          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            child: Row(
              children: [
                _buildPill(
                  0,
                  state.tr('recommendedForRegion'),
                  isDark,
                ),
                _buildPill(
                  1,
                  state.tr('highDemandNearYou'),
                  isDark,
                ),
                _buildPill(
                  2,
                  state.tr('seasonalOpportunities'),
                  isDark,
                ),
                _buildPill(
                  3,
                  state.tr('freshnessPriority'),
                  isDark,
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // ============================================================
          // OPPORTUNITY LIST
          // ============================================================

          ..._getFilteredOpportunities(opportunities).map(
                (opp) {
              return _buildOpportunityCard(
                context,
                opp,
                state,
                isDark,
              );
            },
          ),

          const SizedBox(height: 20),
        ],
      ),
    );
  }

  // ==============================================================
  // FILTER PILL
  // ==============================================================

  Widget _buildPill(
      int index,
      String label,
      bool isDark,
      ) {
    final isSelected = _selectedTab == index;

    return Padding(
      padding: const EdgeInsets.only(right: 8.0),
      child: ChoiceChip(
        label: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        selected: isSelected,
        selectedColor: isDark
            ? AppTheme.darkPrimaryGreen
            : AppTheme.lightPrimary,
        backgroundColor: isDark
            ? AppTheme.darkSecondarySurface
            : AppTheme.lightSecondarySurface,
        labelStyle: TextStyle(
          color: isSelected
              ? Colors.white
              : isDark
              ? AppTheme.darkTextPrimary
              : AppTheme.lightTextPrimary,
          fontWeight:
          isSelected ? FontWeight.bold : FontWeight.w500,
          fontSize: 12,
        ),
        onSelected: (_) {
          setState(() {
            _selectedTab = index;
          });
        },
      ),
    );
  }

  // ==============================================================
  // FILTER OPPORTUNITIES
  // ==============================================================

  List<RegionalCropOpportunity> _getFilteredOpportunities(
      List<RegionalCropOpportunity> all,
      ) {
    final seen = <String>{};
    final uniqueAll = all.where((o) => seen.add(o.crop.nameEn.toLowerCase())).toList();

    switch (_selectedTab) {
      case 0:
        return uniqueAll.take(8).toList();

      case 1:
        return uniqueAll
            .where(
              (o) => o.demandLevel == 'VERY HIGH',
        )
            .take(8)
            .toList();

      case 2:
        return uniqueAll
            .where(
              (o) =>
          o.crop.season == 'Year-Round' ||
              o.crop.season == 'Kharif',
        )
            .take(8)
            .toList();

      case 3:
        return uniqueAll
            .where(
              (o) => o.crop.perishability == 'High',
        )
            .take(8)
            .toList();

      default:
        return uniqueAll.take(8).toList();
    }
  }

  // ==============================================================
  // OPPORTUNITY CARD
  // ==============================================================

  Widget _buildOpportunityCard(
      BuildContext context,
      RegionalCropOpportunity opp,
      FarmFlowState state,
      bool isDark,
      ) {
    final crop = opp.crop;

    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      elevation: 2,
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ========================================================
            // CROP HEADER + AI SCORE
            // ========================================================

            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Crop information gets flexible space.
                Expanded(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CropImageWidget(cropName: crop.nameEn, size: 44),

                      const SizedBox(width: 12),

                      Expanded(
                        child: Column(
                          crossAxisAlignment:
                          CrossAxisAlignment.start,
                          children: [
                            Text(
                              state.isTamil
                                  ? crop.nameTa
                                  : crop.nameEn,
                              maxLines: 1,
                              overflow:
                              TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight:
                                FontWeight.bold,
                                color: isDark
                                    ? AppTheme
                                    .darkTextPrimary
                                    : AppTheme
                                    .lightTextPrimary,
                              ),
                            ),

                            const SizedBox(height: 2),

                            Text(
                              '${crop.categoryNameEn} • '
                                  '${crop.preferredRegion} Cluster',
                              maxLines: 1,
                              overflow:
                              TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12,
                                color: isDark
                                    ? AppTheme
                                    .darkTextMuted
                                    : AppTheme
                                    .lightTextMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(width: 8),

                // ====================================================
                // AI SCORE BADGE
                // ====================================================

                Flexible(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: 105,
                    ),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: isDark
                            ? AppTheme.darkAiPurple
                            .withAlpha(40)
                            : Colors.purple.shade50,
                        borderRadius:
                        BorderRadius.circular(12),
                        border: Border.all(
                          color: isDark
                              ? AppTheme.darkAiPurple
                              : Colors.purple.shade300,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.auto_awesome,
                            size: 14,
                            color: isDark
                                ? AppTheme.darkAiPurple
                                : Colors.purple,
                          ),

                          const SizedBox(width: 4),

                          Flexible(
                            child: Text(
                              '${opp.score.toStringAsFixed(0)} Score',
                              maxLines: 1,
                              overflow:
                              TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight:
                                FontWeight.bold,
                                color: isDark
                                    ? AppTheme
                                    .darkAiPurple
                                    : Colors
                                    .purple.shade800,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 14),

            // ========================================================
            // KEY METRICS
            // ========================================================

            Row(
              children: [
                _buildMetricCol(
                  state.tr('expectedRealization'),
                  '₹${opp.expectedPrice.toStringAsFixed(0)}/kg',
                  isDark
                      ? AppTheme.darkLightGreenAccent
                      : AppTheme.lightPrimary,
                  isDark,
                ),

                _buildMetricCol(
                  state.tr('demand'),
                  opp.demandLevel,
                  opp.demandLevel == 'VERY HIGH'
                      ? Colors.green
                      : Colors.orange,
                  isDark,
                ),

                _buildMetricCol(
                  state.tr('availability'),
                  opp.availability,
                  isDark
                      ? AppTheme.darkTextPrimary
                      : AppTheme.lightTextPrimary,
                  isDark,
                ),
              ],
            ),

            const Divider(height: 20),

            // ========================================================
            // SUGGESTED CENTRE
            // ========================================================

            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.storefront,
                  size: 16,
                  color: isDark
                      ? AppTheme.darkTextMuted
                      : AppTheme.lightTextMuted,
                ),

                const SizedBox(width: 6),

                Expanded(
                  child: Text(
                    '${state.tr('suggestedCentre')}: '
                        '${opp.suggestedCentre}',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: isDark
                          ? AppTheme.darkTextPrimary
                          : AppTheme.lightTextPrimary,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 6),

            Text(
              state.isTamil
                  ? opp.reasonTa
                  : opp.reasonEn,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12,
                height: 1.35,
                color: isDark
                    ? AppTheme.darkTextMuted
                    : AppTheme.lightTextMuted,
              ),
            ),

            const SizedBox(height: 14),

            // ========================================================
            // AI MATCH BUTTON
            // ========================================================

            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => DemandForecastScreen(initialCrop: crop.nameEn),
                        ),
                      );
                    },
                    icon: const Icon(Icons.trending_up, size: 16),
                    label: Text(
                      state.isTamil ? 'முன்னறிவிப்பு' : 'Forecast',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(40),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () async {
                      final registration = ProduceRegistration(
                        farmerName: state.currentUser.name,
                        crop: crop.nameEn,
                        quantityKg: 500.0,
                        location: state.selectedDistrict,
                      );

                      final rec = await AiProcurementService.computeRecommendation(registration);

                      if (!context.mounted) return;

                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => AiRecommendationScreen(
                            registration: registration,
                            recommendation: rec,
                          ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.auto_awesome, size: 16),
                    label: Text(
                      state.isTamil ? 'AI பரிந்துரை' : 'AI Match',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size.fromHeight(40),
                      backgroundColor: isDark ? AppTheme.darkPrimaryGreen : AppTheme.lightPrimary,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ==============================================================
  // METRIC COLUMN
  // ==============================================================

  Widget _buildMetricCol(
      String label,
      String value,
      Color color,
      bool isDark,
      ) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.only(right: 8),
        child: Column(
          crossAxisAlignment:
          CrossAxisAlignment.start,
          children: [
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11,
                color: isDark
                    ? AppTheme.darkTextMuted
                    : AppTheme.lightTextMuted,
              ),
            ),

            const SizedBox(height: 2),

            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}