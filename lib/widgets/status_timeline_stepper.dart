import 'package:flutter/material.dart';
import '../models/booking_model.dart';
import '../theme/app_theme.dart';
import '../state/app_state.dart';

class StatusTimelineStepper extends StatelessWidget {
  final List<MilestoneItem> milestones;

  const StatusTimelineStepper({
    super.key,
    required this.milestones,
  });

  @override
  Widget build(BuildContext context) {
    final state = FarmFlowProvider.of(context);
    final isDark = state.isDarkMode;

    return Column(
      children: List.generate(milestones.length, (index) {
        final item = milestones[index];
        final isLast = index == milestones.length - 1;

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Left column: Icon indicator and vertical line
            Column(
              children: [
                _buildIndicator(item.state),
                if (!isLast)
                  Container(
                    width: 2.5,
                    height: 52,
                    color: item.state == MilestoneState.completed
                        ? (isDark ? AppTheme.darkLightGreenAccent : AppTheme.primaryGreen)
                        : (isDark ? Colors.white24 : Colors.grey.shade300),
                  ),
              ],
            ),
            const SizedBox(width: 14),
            // Right column: Title, desc, timestamp
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            state.tr(item.titleKey),
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: item.state == MilestoneState.inProgress
                                  ? FontWeight.bold
                                  : FontWeight.w600,
                              color: item.state == MilestoneState.upcoming
                                  ? (isDark ? AppTheme.darkTextMuted : Colors.grey.shade600)
                                  : (isDark ? AppTheme.darkTextPrimary : AppTheme.lightTextPrimary),
                            ),
                          ),
                        ),
                        if (item.state == MilestoneState.inProgress)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: AppTheme.warningOrange.withAlpha(30),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: AppTheme.warningOrange,
                                width: 1,
                              ),
                            ),
                            child: const Text(
                              'CURRENT',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.warningOrange,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      state.tr(item.descKey),
                      style: TextStyle(
                        fontSize: 13,
                        color: isDark ? AppTheme.darkTextMuted : Colors.grey.shade700,
                        height: 1.3,
                      ),
                    ),
                    if (item.timestamp != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        item.timestamp!,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: isDark ? AppTheme.darkLightGreenAccent : AppTheme.primaryGreen,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        );
      }),
    );
  }

  Widget _buildIndicator(MilestoneState state) {
    switch (state) {
      case MilestoneState.completed:
        return Container(
          width: 30,
          height: 30,
          decoration: const BoxDecoration(
            color: AppTheme.primaryGreen,
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.check, color: Colors.white, size: 18),
        );
      case MilestoneState.inProgress:
        return Container(
          width: 30,
          height: 30,
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            border: Border.all(color: AppTheme.warningOrange, width: 3),
            boxShadow: [
              BoxShadow(
                color: AppTheme.warningOrange.withAlpha(60),
                blurRadius: 8,
                spreadRadius: 1,
              ),
            ],
          ),
          child: Center(
            child: Container(
              width: 12,
              height: 12,
              decoration: const BoxDecoration(
                color: AppTheme.warningOrange,
                shape: BoxShape.circle,
              ),
            ),
          ),
        );
      case MilestoneState.upcoming:
        return Container(
          width: 30,
          height: 30,
          decoration: BoxDecoration(
            color: Colors.grey.shade100,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.grey.shade400, width: 2),
          ),
          child: Center(
            child: Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: Colors.grey.shade400,
                shape: BoxShape.circle,
              ),
            ),
          ),
        );
    }
  }
}
