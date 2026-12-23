import 'package:flutter/material.dart';
import '../models/crop_lifecycle_model.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/crop_image_widget.dart';
import '../widgets/farm2home_header.dart';

// ============================================================
// CROP LIFECYCLE SCREEN — Farm2Home
// Matches Screenshot 7: Visual timeline from planting to harvest,
// crop-specific duration, dynamic growth stages, stage photos,
// ideal temperature, water, and soil requirements.
// ============================================================

class CropLifecycleScreen extends StatefulWidget {
  final String? initialCropName;

  const CropLifecycleScreen({super.key, this.initialCropName});

  @override
  State<CropLifecycleScreen> createState() => _CropLifecycleScreenState();
}

class _CropLifecycleScreenState extends State<CropLifecycleScreen> {
  late String _selectedCrop;
  final List<String> _selectableCrops = const ['Tomato', 'Paddy / Rice', 'Onion', 'Chilli'];

  @override
  void initState() {
    super.initState();
    _selectedCrop = widget.initialCropName ?? 'Tomato';
  }

  @override
  Widget build(BuildContext context) {
    final state = FarmFlowProvider.of(context);
    final isDark = state.isDarkMode;

    final cardBg = isDark ? AppTheme.darkSecondarySurface : AppTheme.lightCardSurface;
    final textPrimary = isDark ? AppTheme.darkTextPrimary : AppTheme.lightTextPrimary;
    final textMuted = isDark ? AppTheme.darkTextMuted : AppTheme.lightTextMuted;
    final border = isDark ? AppTheme.darkBorder : AppTheme.lightBorder;

    final lifecycle = CropLifecycleRepository.getLifecycleForCrop(_selectedCrop);

    return Scaffold(
      backgroundColor: isDark ? AppTheme.darkBg : AppTheme.lightBg,
      body: Column(
        children: [
          Farm2HomeHeader(
            title: state.isTamil
                ? '${lifecycle.cropNameTa} வாழ்க்கை சுழற்சி'
                : '${lifecycle.cropNameEn} Lifecycle',
            subtitle: 'From planting to peak harvest',
            onBack: () => Navigator.of(context).maybePop(),
          ),
          Expanded(
            child: ListView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              children: [
                // Quick Crop Selection Chips
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  child: Row(
                    children: _selectableCrops.map((crop) {
                      final isSelected = _selectedCrop.toLowerCase().contains(crop.toLowerCase().split(' ')[0]);
                      return Padding(
                        padding: const EdgeInsets.only(right: 8.0),
                        child: ChoiceChip(
                          avatar: ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: CropImageWidget(
                              cropName: crop,
                              size: 20,
                              borderRadius: 10,
                            ),
                          ),
                          label: Text(crop),
                          selected: isSelected,
                          selectedColor: const Color(0xFF1B4D2E),
                          labelStyle: TextStyle(
                            color: isSelected ? Colors.white : textPrimary,
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                            fontSize: 12,
                          ),
                          onSelected: (_) {
                            setState(() => _selectedCrop = crop);
                          },
                        ),
                      );
                    }).toList(),
                  ),
                ),

                const SizedBox(height: 16),

                // Lifecycle Progress Summary Card
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE8F5E9),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFF2E7D32).withValues(alpha: 0.3)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            state.isTamil ? 'தற்போதைய நிலை' : 'Current Progress',
                            style: const TextStyle(fontSize: 11, color: Color(0xFF2E7D32), fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Day ${lifecycle.defaultCurrentDay} / ${lifecycle.totalDays}',
                            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1B4D2E)),
                          ),
                          Text(
                            lifecycle.currentStage.stageNameEn,
                            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF2E7D32)),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                          color: const Color(0xFF1B4D2E),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          children: [
                            Text(
                              '${lifecycle.remainingDays} Days',
                              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white),
                            ),
                            const Text(
                              'to harvest',
                              style: TextStyle(fontSize: 10, color: Color(0xFFA3F69C)),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                Text(
                  state.isTamil ? 'வளர்ச்சி நிலைகள் காலவரிசை' : 'Growth Stages Timeline',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: textPrimary),
                ),

                const SizedBox(height: 14),

                // Vertical Timeline List
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: lifecycle.stages.length,
                  itemBuilder: (context, index) {
                    final stage = lifecycle.stages[index];
                    final isCurrent = lifecycle.defaultCurrentDay >= stage.startDay &&
                        lifecycle.defaultCurrentDay <= stage.endDay;
                    final isPassed = lifecycle.defaultCurrentDay > stage.endDay;
                    final isLast = index == lifecycle.stages.length - 1;

                    return IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Left Day & Connecting Line
                          SizedBox(
                            width: 60,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Day ${stage.startDay}',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: isCurrent ? FontWeight.bold : FontWeight.w600,
                                    color: isCurrent ? const Color(0xFF1B4D2E) : textMuted,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          // Timeline Dot & Vertical Line
                          Column(
                            children: [
                              Container(
                                width: 16,
                                height: 16,
                                decoration: BoxDecoration(
                                  color: isCurrent
                                      ? const Color(0xFF1B4D2E)
                                      : (isPassed ? const Color(0xFF2E7D32) : Colors.grey.shade400),
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: isCurrent ? const Color(0xFFA3F69C) : Colors.white,
                                    width: 2,
                                  ),
                                ),
                              ),
                              if (!isLast)
                                Expanded(
                                  child: Container(
                                    width: 2,
                                    color: isPassed ? const Color(0xFF2E7D32) : Colors.grey.shade300,
                                  ),
                                ),
                            ],
                          ),

                          const SizedBox(width: 14),

                          // Right Stage Card
                          Expanded(
                            child: Container(
                              margin: const EdgeInsets.only(bottom: 16),
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: cardBg,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: isCurrent ? const Color(0xFF1B4D2E) : border,
                                  width: isCurrent ? 1.5 : 0.8,
                                ),
                                boxShadow: isCurrent
                                    ? [
                                        BoxShadow(
                                          color: const Color(0xFF1B4D2E).withValues(alpha: 0.1),
                                          blurRadius: 8,
                                          offset: const Offset(0, 3),
                                        ),
                                      ]
                                    : null,
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Expanded(
                                              child: Text(
                                                state.isTamil ? stage.stageNameTa : stage.stageNameEn,
                                                style: TextStyle(
                                                  fontSize: 14,
                                                  fontWeight: FontWeight.bold,
                                                  color: isCurrent ? const Color(0xFF1B4D2E) : textPrimary,
                                                ),
                                              ),
                                            ),
                                            if (isCurrent)
                                              Container(
                                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                                decoration: BoxDecoration(
                                                  color: const Color(0xFFE8F5E9),
                                                  borderRadius: BorderRadius.circular(6),
                                                  border: Border.all(color: const Color(0xFF2E7D32)),
                                                ),
                                                child: const Text(
                                                  'Current Stage',
                                                  style: TextStyle(
                                                    fontSize: 9,
                                                    fontWeight: FontWeight.bold,
                                                    color: Color(0xFF1B4D2E),
                                                  ),
                                                ),
                                              ),
                                          ],
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          state.isTamil ? stage.descriptionTa : stage.descriptionEn,
                                          style: TextStyle(fontSize: 11, color: textMuted),
                                        ),
                                        const SizedBox(height: 6),
                                        Row(
                                          children: [
                                            const Icon(Icons.tips_and_updates_outlined,
                                                size: 13, color: Color(0xFFD97706)),
                                            const SizedBox(width: 4),
                                            Expanded(
                                              child: Text(
                                                state.isTamil ? stage.keyTaskTa : stage.keyTaskEn,
                                                style: const TextStyle(
                                                  fontSize: 10,
                                                  color: Color(0xFFD97706),
                                                  fontWeight: FontWeight.w600,
                                                ),
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(10),
                                    child: Image.network(
                                      stage.imageUrl,
                                      width: 58,
                                      height: 58,
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, error, stackTrace) => Container(
                                        width: 58,
                                        height: 58,
                                        color: Colors.grey.shade200,
                                        child: const Icon(Icons.eco, color: Color(0xFF1B4D2E)),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),

                const SizedBox(height: 10),

                // Bottom Summary Cards: Total Duration & Ideal Temperature
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: cardBg,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: border, width: 0.8),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              state.isTamil ? 'மொத்த காலம்' : 'Total Duration',
                              style: TextStyle(fontSize: 11, color: textMuted),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              lifecycle.totalDurationRange,
                              style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: textPrimary),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: cardBg,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: border, width: 0.8),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              state.isTamil ? 'உகந்த வெப்பநிலை' : 'Ideal Temperature',
                              style: TextStyle(fontSize: 11, color: textMuted),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              lifecycle.idealTemp,
                              style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: textPrimary),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 20),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
