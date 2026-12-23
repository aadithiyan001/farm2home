import 'package:flutter/material.dart';
import '../models/farmer_models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import 'harvest_lot_details_screen.dart';
import 'register_produce_screen.dart';

class MyHarvestScreen extends StatefulWidget {
  const MyHarvestScreen({super.key});

  @override
  State<MyHarvestScreen> createState() => _MyHarvestScreenState();
}

class _MyHarvestScreenState extends State<MyHarvestScreen> {
  String _statusFilter = 'All';
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    final state = FarmFlowProvider.of(context);
    final isDark = state.isDarkMode;

    final primary = isDark ? AppTheme.darkLightGreenAccent : AppTheme.lightPrimary;
    final cardBg = isDark ? AppTheme.darkCardSurface : AppTheme.lightCardSurface;
    final textPrimary = isDark ? AppTheme.darkTextPrimary : AppTheme.lightTextPrimary;
    final textMuted = isDark ? AppTheme.darkTextMuted : AppTheme.lightTextMuted;
    final border = isDark ? AppTheme.darkBorder : AppTheme.lightBorder;

    final allLots = state.harvestLots;
    final filteredLots = allLots.where((lot) {
      if (_statusFilter == 'Active' && lot.status == HarvestStatus.procured) {
        return false;
      }
      if (_statusFilter == 'Procured' && lot.status != HarvestStatus.procured) {
        return false;
      }
      if (_searchQuery.trim().isNotEmpty) {
        final q = _searchQuery.trim().toLowerCase();
        return lot.cropType.toLowerCase().contains(q) ||
            lot.cropVariety.toLowerCase().contains(q) ||
            lot.lotId.toLowerCase().contains(q);
      }
      return true;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(state.isTamil ? 'என் விளைச்சல்' : 'My Harvest Lots'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle_outline),
            tooltip: state.isTamil ? 'புதிய பதிவு' : 'Register Produce',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const RegisterProduceScreen(),
                ),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Search & Filter Bar
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            color: isDark ? AppTheme.darkSecondarySurface : Colors.grey.shade50,
            child: Column(
              children: [
                TextField(
                  onChanged: (val) => setState(() => _searchQuery = val),
                  decoration: InputDecoration(
                    hintText: state.isTamil
                        ? 'பயிர் அல்லது தொகுதி எண் தேடுக...'
                        : 'Search by crop or lot ID...',
                    prefixIcon: const Icon(Icons.search, size: 20),
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(vertical: 10),
                  ),
                ),
                const SizedBox(height: 8),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: ['All', 'Active', 'Procured'].map((filter) {
                      final isSelected = _statusFilter == filter;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(
                            filter == 'All'
                                ? (state.isTamil ? 'அனைத்தும்' : 'All Lots')
                                : (filter == 'Active'
                                    ? (state.isTamil ? 'செயலில்' : 'Active')
                                    : (state.isTamil ? 'கொள்முதல் ஆனது' : 'Procured')),
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                              color: isSelected ? Colors.white : textPrimary,
                            ),
                          ),
                          selected: isSelected,
                          selectedColor: isDark ? AppTheme.darkPrimaryGreen : AppTheme.lightPrimary,
                          onSelected: (_) {
                            setState(() => _statusFilter = filter);
                          },
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),

          // Lots List
          Expanded(
            child: filteredLots.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.inventory_2_outlined, size: 56, color: textMuted),
                          const SizedBox(height: 12),
                          Text(
                            state.isTamil
                                ? 'விளைச்சல் பதிவுகள் எதுவும் இல்லை'
                                : 'No harvest lots found',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: textPrimary,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            state.isTamil
                                ? 'புதிய விளைபொருளை பதிவு செய்து AI பரிந்துரையை பெறவும்.'
                                : 'Register your harvested produce to get AI procurement recommendations.',
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 13, color: textMuted),
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton.icon(
                            onPressed: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => const RegisterProduceScreen(),
                                ),
                              );
                            },
                            icon: const Icon(Icons.add),
                            label: Text(
                              state.isTamil ? 'விளைபொருள் பதிவு செய்' : 'Register Produce',
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(14),
                    itemCount: filteredLots.length,
                    itemBuilder: (context, index) {
                      final lot = filteredLots[index];
                      return _buildLotCard(context, state, lot, isDark, primary, cardBg, textPrimary, textMuted, border);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildLotCard(
    BuildContext context,
    FarmFlowState state,
    HarvestLot lot,
    bool isDark,
    Color primary,
    Color cardBg,
    Color textPrimary,
    Color textMuted,
    Color border,
  ) {
    Color statusColor;
    switch (lot.status) {
      case HarvestStatus.registered: // alias: requested
        statusColor = Colors.blue;
        break;
      case HarvestStatus.slotConfirmed: // alias: confirmed
        statusColor = Colors.amber.shade800;
        break;
      case HarvestStatus.pickupScheduled:
        statusColor = Colors.deepPurple.shade400;
        break;
      case HarvestStatus.inTransit: // alias: pickedUp
        statusColor = Colors.purple;
        break;
      case HarvestStatus.arrived: // alias: atHub
        statusColor = Colors.indigo;
        break;
      case HarvestStatus.qualityVerified:
        statusColor = Colors.teal;
        break;
      case HarvestStatus.dispatched:
        statusColor = Colors.orange.shade700;
        break;
      case HarvestStatus.delivered:
        statusColor = Colors.blue.shade700;
        break;
      case HarvestStatus.procured: // alias: paymentProcessing
        statusColor = AppTheme.success;
        break;
      case HarvestStatus.settled:
        statusColor = Colors.green.shade800;
        break;
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 1.5,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: border, width: 0.8),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => HarvestLotDetailsScreen(lot: lot),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Row: Lot ID & Status Chip
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: primary.withAlpha(25),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(Icons.eco, color: primary, size: 20),
                      ),
                      const SizedBox(width: 10),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            lot.lotId,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              fontFamily: 'monospace',
                              color: textMuted,
                            ),
                          ),
                          Text(
                            '${lot.quantityKg.toStringAsFixed(0)} kg ${lot.cropType}',
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                              color: textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: statusColor.withAlpha(isDark ? 50 : 25),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: statusColor.withAlpha(120)),
                    ),
                    child: Text(
                      state.isTamil ? lot.status.labelTa : lot.status.label,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: statusColor,
                      ),
                    ),
                  ),
                ],
              ),
              const Divider(height: 20),

              // Details Grid: Freshness, Grade, Centre
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          state.isTamil ? 'புத்துணர்ச்சி' : 'Freshness Index',
                          style: TextStyle(fontSize: 11, color: textMuted),
                        ),
                        const SizedBox(height: 2),
                        Row(
                          children: [
                            Icon(
                              Icons.bolt,
                              size: 14,
                              color: lot.freshnessIndex >= 75 ? AppTheme.success : Colors.orange,
                            ),
                            Text(
                              '${lot.freshnessIndex.toStringAsFixed(0)}% (${lot.freshnessStatus})',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: textPrimary,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          state.isTamil ? 'தரம்' : 'Quality Grade',
                          style: TextStyle(fontSize: 11, color: textMuted),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          lot.qualityGrade,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          state.isTamil ? 'மையம்' : 'Assigned Hub',
                          style: TextStyle(fontSize: 11, color: textMuted),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          lot.assignedCentreName ?? (state.isTamil ? 'பரிந்துரைக்கப்படும்' : 'Recommended'),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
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

              const SizedBox(height: 12),

              // Footer row: Token pass + Arrow action
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  if (lot.tokenNumber != null)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: Colors.amber.shade50.withAlpha(isDark ? 40 : 255),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: Colors.amber.shade300),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.qr_code, size: 14, color: Colors.amber),
                          const SizedBox(width: 4),
                          Text(
                            lot.tokenNumber!,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: Colors.amber,
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    Text(
                      '${lot.harvestAgeHours}h since harvest',
                      style: TextStyle(fontSize: 11, color: textMuted),
                    ),
                  Row(
                    children: [
                      Text(
                        state.isTamil ? 'விவரங்கள்' : 'View Lifecycle',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: primary,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Icon(Icons.arrow_forward_ios, size: 12, color: primary),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
