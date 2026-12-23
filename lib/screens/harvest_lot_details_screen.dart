import 'package:flutter/material.dart';
import '../models/farmer_models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import 'payment_status_screen.dart';

class HarvestLotDetailsScreen extends StatefulWidget {
  final HarvestLot lot;

  const HarvestLotDetailsScreen({super.key, required this.lot});

  @override
  State<HarvestLotDetailsScreen> createState() => _HarvestLotDetailsScreenState();
}

class _HarvestLotDetailsScreenState extends State<HarvestLotDetailsScreen> {
  late String _lotId;

  @override
  void initState() {
    super.initState();
    _lotId = widget.lot.id;
  }

  Color _getStatusColor(HarvestLotStatus status) {
    switch (status) {
      case HarvestLotStatus.registered:
        return Colors.blue;
      case HarvestLotStatus.slotConfirmed:
        return Colors.indigo;
      case HarvestLotStatus.pickupScheduled:
        return Colors.deepPurple.shade400;
      case HarvestLotStatus.inTransit:
        return Colors.orange;
      case HarvestLotStatus.arrived:
        return Colors.purple;
      case HarvestLotStatus.qualityVerified:
        return Colors.teal;
      case HarvestLotStatus.dispatched:
        return Colors.orange.shade700;
      case HarvestLotStatus.delivered:
        return Colors.blue.shade700;
      case HarvestLotStatus.procured:
        return AppTheme.primaryColor;
      case HarvestLotStatus.settled:
        return Colors.green.shade700;
    }
  }

  String _getStatusText(HarvestLotStatus status) {
    switch (status) {
      case HarvestLotStatus.registered:
        return 'Registered';
      case HarvestLotStatus.slotConfirmed:
        return 'Slot Confirmed';
      case HarvestLotStatus.pickupScheduled:
        return 'Pickup Scheduled';
      case HarvestLotStatus.inTransit:
        return 'In Transit / Dispatched';
      case HarvestLotStatus.arrived:
        return 'Arrived at Centre';
      case HarvestLotStatus.qualityVerified:
        return 'Quality Verified';
      case HarvestLotStatus.dispatched:
        return 'Dispatched to Buyer';
      case HarvestLotStatus.delivered:
        return 'Delivered';
      case HarvestLotStatus.procured:
        return 'Procured by Centre';
      case HarvestLotStatus.settled:
        return 'Payment Settled';
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = FarmFlowProvider.of(context);
    final lot = state.harvestLots.firstWhere(
      (l) => l.id == _lotId,
      orElse: () => widget.lot,
    );

    final buyerMatch = state.getBuyerMatch(lot.id);
    final aggregation = state.getProduceAggregation(lot.id);
    final logistics = state.getLogisticsRecommendation(lot.id);
    final token = state.tokens.firstWhere(
      (t) => t.lotId == lot.id,
      orElse: () => WeighbridgeToken(
        tokenId: 'TKN-001',
        tokenNumber: 'WB-9021',
        lotId: lot.id,
        farmerId: lot.farmerId,
        farmerName: lot.farmerName,
        crop: lot.cropName,
        quantityKg: lot.quantityKg,
        centreName: 'Erode Central Hub',
        centreAddress: 'Perundurai Road, Erode',
        bookingDate: 'Today',
        timeSlot: '09:00 AM - 10:00 AM',
        status: 'Active',
        qrData: 'FARM2HOME-TOKEN-${lot.id}',
        createdAt: DateTime.now(),
      ),
    );

    final color = _getStatusColor(lot.status);

    return Scaffold(
      appBar: AppBar(
        title: Text('Lot: ${lot.id}'),
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Status & Freshness Header
            Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: color.withValues(alpha: 0.15),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(Icons.eco, color: color, size: 30),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                lot.cropName,
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                '${lot.variety} • Grade ${lot.grade}',
                                style: TextStyle(
                                  color: Colors.grey.shade600,
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: color.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: color),
                          ),
                          child: Text(
                            _getStatusText(lot.status),
                            style: TextStyle(
                              color: color,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const Divider(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildMetric(
                          'Quantity',
                          '${lot.quantityKg.toStringAsFixed(0)} kg',
                          Icons.scale,
                        ),
                        _buildMetric(
                          'Expected Price',
                          '₹${lot.expectedPricePerKg.toStringAsFixed(0)}/kg',
                          Icons.currency_rupee,
                        ),
                        _buildMetric(
                          'Freshness Index',
                          '${lot.freshnessIndex.toStringAsFixed(0)}%',
                          Icons.auto_awesome,
                          valueColor: Colors.green.shade700,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Timeline Tracker
            const Text(
              'Consignment Progress',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            _buildTimeline(lot.status),
            const SizedBox(height: 16),

            // Lifecycle Action Buttons
            _buildActionButtons(context, state, lot),
            const SizedBox(height: 20),

            // Weighbridge Token Card
            _buildTokenCard(context, state, token),
            const SizedBox(height: 16),

            // Buyer Match Card
            _buildBuyerMatchCard(context, buyerMatch, lot),
            const SizedBox(height: 16),

            // Aggregation & Logistics Card
            _buildAggregationCard(aggregation, logistics),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildMetric(String label, String value, IconData icon, {Color? valueColor}) {
    return Column(
      children: [
        Icon(icon, size: 20, color: Colors.grey.shade600),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: valueColor ?? Colors.black87,
          ),
        ),
        Text(
          label,
          style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
        ),
      ],
    );
  }

  Widget _buildTimeline(HarvestLotStatus currentStatus) {
    final steps = [
      HarvestLotStatus.registered,
      HarvestLotStatus.slotConfirmed,
      HarvestLotStatus.pickupScheduled,
      HarvestLotStatus.inTransit,
      HarvestLotStatus.arrived,
      HarvestLotStatus.qualityVerified,
      HarvestLotStatus.procured,
      HarvestLotStatus.dispatched,
      HarvestLotStatus.delivered,
      HarvestLotStatus.settled,
    ];

    final labels = [
      'Registered',
      'Confirmed',
      'Pickup',
      'In Transit',
      'At Hub',
      'Verified',
      'Procured',
      'Dispatched',
      'Delivered',
      'Settled',
    ];

    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          child: Row(
            children: List.generate(steps.length * 2 - 1, (index) {
              if (index.isOdd) {
                final stepIndex = index ~/ 2;
                final isPassed = currentStatus.stepIndex > steps[stepIndex].stepIndex;
                return Container(
                  width: 24,
                  height: 3,
                  color: isPassed ? AppTheme.primaryColor : Colors.grey.shade300,
                );
              }
              final stepIndex = index ~/ 2;
              final isReached = currentStatus.stepIndex >= steps[stepIndex].stepIndex;
              final isCurrent = currentStatus == steps[stepIndex];
              return Container(
                margin: const EdgeInsets.symmetric(horizontal: 2),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isReached ? AppTheme.primaryColor : Colors.grey.shade300,
                        border: isCurrent ? Border.all(color: Colors.white, width: 2) : null,
                        boxShadow: isCurrent
                            ? [
                                BoxShadow(
                                  color: AppTheme.primaryColor.withValues(alpha: 0.5),
                                  blurRadius: 6,
                                )
                              ]
                            : null,
                      ),
                      child: Icon(
                        isReached ? Icons.check : Icons.circle,
                        size: 14,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      labels[stepIndex],
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: isCurrent ? FontWeight.bold : FontWeight.normal,
                        color: isReached ? Colors.black87 : Colors.grey,
                      ),
                    ),
                  ],
                ),
              );
            }),
          ),
        ),
      ),
    );
  }

  void _showSchedulePickupDialog(BuildContext context, FarmFlowState state, HarvestLot lot) {
    String selectedVehicle = 'Tata Ace (Up to 1,000 kg)';
    String selectedWindow = 'Tomorrow, 07:00 AM – 09:00 AM';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        state.isTamil ? 'வாகனத்தை திட்டமிடுக' : 'Schedule Logistics Pickup',
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () => Navigator.pop(ctx),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    state.isTamil ? 'வாகன வகை' : 'Logistics Vehicle Type',
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  DropdownButtonFormField<String>(
                    initialValue: selectedVehicle,
                    decoration: const InputDecoration(isDense: true),
                    items: const [
                      DropdownMenuItem(value: 'Tata Ace (Up to 1,000 kg)', child: Text('Tata Ace (Up to 1,000 kg)')),
                      DropdownMenuItem(value: 'Mahindra Bolero (Up to 1,750 kg)', child: Text('Mahindra Bolero (Up to 1,750 kg)')),
                      DropdownMenuItem(value: 'Piaggio Ape Auto (Up to 500 kg)', child: Text('Piaggio Ape Auto (Up to 500 kg)')),
                    ],
                    onChanged: (val) {
                      if (val != null) setModalState(() => selectedVehicle = val);
                    },
                  ),
                  const SizedBox(height: 14),
                  Text(
                    state.isTamil ? 'நேர இடைவெளி' : 'Pickup Time Slot Window',
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  DropdownButtonFormField<String>(
                    initialValue: selectedWindow,
                    decoration: const InputDecoration(isDense: true),
                    items: const [
                      DropdownMenuItem(value: 'Tomorrow, 07:00 AM – 09:00 AM', child: Text('Tomorrow, 07:00 AM – 09:00 AM')),
                      DropdownMenuItem(value: 'Tomorrow, 09:00 AM – 11:00 AM', child: Text('Tomorrow, 09:00 AM – 11:00 AM')),
                      DropdownMenuItem(value: 'Tomorrow, 02:00 PM – 04:00 PM', child: Text('Tomorrow, 02:00 PM – 04:00 PM')),
                    ],
                    onChanged: (val) {
                      if (val != null) setModalState(() => selectedWindow = val);
                    },
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.deepPurple.shade700,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      icon: const Icon(Icons.check_circle_outline),
                      label: Text(
                        state.isTamil ? 'திட்டமிடலை உறுதி செய்' : 'Confirm & Schedule Pickup',
                        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                      ),
                      onPressed: () {
                        state.updateLotStatus(lot.id, HarvestLotStatus.pickupScheduled);
                        Navigator.pop(ctx);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              state.isTamil
                                  ? 'வாகனம் திட்டமிடப்பட்டது ($selectedVehicle - $selectedWindow)'
                                  : 'Pickup scheduled: $selectedVehicle ($selectedWindow)',
                            ),
                            backgroundColor: Colors.deepPurple.shade700,
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildActionButtons(BuildContext context, FarmFlowState state, HarvestLot lot) {
    if (lot.status == HarvestLotStatus.registered) {
      return SizedBox(
        width: double.infinity,
        height: 48,
        child: ElevatedButton.icon(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.blue.shade700,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
          icon: const Icon(Icons.confirmation_number_outlined),
          label: const Text('Confirm Hub Slot Booking', style: TextStyle(fontSize: 15)),
          onPressed: () {
            state.updateLotStatus(lot.id, HarvestLotStatus.slotConfirmed);
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Hub slot confirmed for consignment intake!')),
            );
          },
        ),
      );
    } else if (lot.status == HarvestLotStatus.slotConfirmed) {
      return SizedBox(
        width: double.infinity,
        height: 48,
        child: ElevatedButton.icon(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.deepPurple.shade600,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
          icon: const Icon(Icons.schedule),
          label: const Text('Schedule Logistics Pickup Vehicle', style: TextStyle(fontSize: 15)),
          onPressed: () {
            _showSchedulePickupDialog(context, state, lot);
          },
        ),
      );
    } else if (lot.status == HarvestLotStatus.pickupScheduled) {
      return SizedBox(
        width: double.infinity,
        height: 48,
        child: ElevatedButton.icon(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.purple.shade700,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
          icon: const Icon(Icons.local_shipping),
          label: const Text('Driver Arrived — Confirm Produce Pickup', style: TextStyle(fontSize: 15)),
          onPressed: () {
            state.updateLotStatus(lot.id, HarvestLotStatus.inTransit);
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Produce loaded onto vehicle. Consignment is now in transit!')),
            );
          },
        ),
      );
    } else if (lot.status == HarvestLotStatus.inTransit) {
      return SizedBox(
        width: double.infinity,
        height: 48,
        child: ElevatedButton.icon(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.indigo.shade700,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
          icon: const Icon(Icons.store),
          label: const Text('Mark Arrived at Hub Weighbridge', style: TextStyle(fontSize: 15)),
          onPressed: () {
            state.updateLotStatus(lot.id, HarvestLotStatus.arrived);
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Lot arrived at weighbridge for inspection and quality verification.')),
            );
          },
        ),
      );
    } else if (lot.status == HarvestLotStatus.arrived) {
      return Row(
        children: [
          Expanded(
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.teal.shade700,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              icon: const Icon(Icons.fact_check),
              label: const Text('Verify Quality (Grade A)'),
              onPressed: () {
                state.verifyQuality(lot.id);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Quality verified as Grade A! Ready for procurement.')),
                );
              },
            ),
          ),
        ],
      );
    } else if (lot.status == HarvestLotStatus.qualityVerified) {
      return SizedBox(
        width: double.infinity,
        height: 48,
        child: ElevatedButton.icon(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppTheme.primaryColor,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
          icon: const Icon(Icons.verified),
          label: const Text('Complete Procurement & Generate Invoice', style: TextStyle(fontSize: 15)),
          onPressed: () {
            final tx = state.procureLot(lot.id);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Procurement complete! Sale generated: ₹${tx.netPayout.toStringAsFixed(0)}'),
                action: SnackBarAction(
                  label: 'View Payment',
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const PaymentStatusScreen()),
                    );
                  },
                ),
              ),
            );
          },
        ),
      );
    } else if (lot.status == HarvestLotStatus.procured) {
      return SizedBox(
        width: double.infinity,
        height: 48,
        child: ElevatedButton.icon(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.orange.shade800,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
          icon: const Icon(Icons.send_rounded),
          label: const Text('Dispatch Consignment to Buyer', style: TextStyle(fontSize: 15)),
          onPressed: () {
            state.updateLotStatus(lot.id, HarvestLotStatus.dispatched);
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Lot dispatched from hub to verified buyer network!')),
            );
          },
        ),
      );
    } else if (lot.status == HarvestLotStatus.dispatched) {
      return SizedBox(
        width: double.infinity,
        height: 48,
        child: ElevatedButton.icon(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.blue.shade800,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
          icon: const Icon(Icons.check_box_outlined),
          label: const Text('Confirm Delivery Receipt at Buyer', style: TextStyle(fontSize: 15)),
          onPressed: () {
            state.updateLotStatus(lot.id, HarvestLotStatus.delivered);
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Buyer confirmed receipt of produce! Ready for payment settlement.')),
            );
          },
        ),
      );
    } else if (lot.status == HarvestLotStatus.delivered) {
      return SizedBox(
        width: double.infinity,
        height: 48,
        child: ElevatedButton.icon(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.green.shade800,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
          icon: const Icon(Icons.account_balance_wallet),
          label: const Text('Settle Payout to Bank Account', style: TextStyle(fontSize: 15)),
          onPressed: () {
            state.updateLotStatus(lot.id, HarvestLotStatus.settled);
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const PaymentStatusScreen()),
            );
          },
        ),
      );
    } else {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.green.shade50,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.green.shade300),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.check_circle, color: Colors.green.shade700),
            const SizedBox(width: 8),
            Text(
              'Settlement Complete • Paid via UPI/IMPS',
              style: TextStyle(
                color: Colors.green.shade800,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      );
    }
  }

  Widget _buildTokenCard(BuildContext context, FarmFlowState state, WeighbridgeToken token) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Weighbridge Priority Token',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.green.shade100,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    token.status,
                    style: TextStyle(
                      color: Colors.green.shade800,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: const Center(
                    child: Icon(Icons.qr_code_2, size: 56, color: AppTheme.primaryColor),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Token: ${token.tokenNumber}',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Hub: ${token.centreName}',
                        style: TextStyle(fontSize: 13, color: Colors.grey.shade700),
                      ),
                      Text(
                        'Slot: ${token.timeSlot}',
                        style: TextStyle(fontSize: 13, color: Colors.grey.shade700),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBuyerMatchCard(BuildContext context, BuyerMatch? buyerMatch, HarvestLot lot) {
    if (buyerMatch == null) return const SizedBox.shrink();

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Buyer Matching & Demand',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade100,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '${buyerMatch.matchPercentage.toInt()}% Match',
                    style: TextStyle(
                      color: Colors.blue.shade900,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              buyerMatch.buyerName,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              'Agreed Direct Purchase Price: ₹${buyerMatch.offeredPricePerKg.toStringAsFixed(0)}/kg',
              style: TextStyle(
                color: Colors.green.shade800,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
            Text(
              'Required Quantity: ${buyerMatch.requiredQuantityKg.toStringAsFixed(0)} kg (${buyerMatch.buyerType})',
              style: TextStyle(fontSize: 13, color: Colors.grey.shade700),
            ),
            const SizedBox(height: 8),
            Text(
              'Destination: ${buyerMatch.location}',
              style: TextStyle(fontSize: 13, color: Colors.grey.shade700),
            ),
            if (lot.status == HarvestLotStatus.registered || lot.status == HarvestLotStatus.slotConfirmed) ...[
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 40,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green.shade800,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  icon: const Icon(Icons.handshake, size: 16),
                  label: const Text(
                    'Accept Buyer Match & Schedule Pickup',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                  ),
                  onPressed: () {
                    final state = FarmFlowProvider.of(context);
                    state.updateLotStatus(lot.id, HarvestLotStatus.pickupScheduled);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Offer accepted! Pickup scheduled for ${buyerMatch.buyerName}.'),
                        backgroundColor: Colors.green.shade800,
                      ),
                    );
                  },
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildAggregationCard(ProduceAggregation? aggregation, LogisticsRecommendation? logistics) {
    if (aggregation == null) return const SizedBox.shrink();

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.groups, color: AppTheme.primaryColor),
                const SizedBox(width: 8),
                const Text(
                  'Cluster Aggregation & Logistics',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              'Batch: ${aggregation.aggregationId}',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            Text(
              'Total Batch Weight: ${aggregation.totalAggregatedKg.toStringAsFixed(0)} / ${aggregation.targetQuantityKg.toStringAsFixed(0)} kg (${aggregation.crop})',
              style: TextStyle(color: Colors.grey.shade800),
            ),
            const Text(
              'Cost Savings: ₹1,400 shared across cluster logistics',
              style: TextStyle(
                color: Colors.green,
                fontWeight: FontWeight.bold,
              ),
            ),
            const Divider(height: 20),
            const Text(
              'Participating Cluster Farmers:',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            ...aggregation.members.map(
              (m) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('${m.farmerName} (${m.location})', style: const TextStyle(fontSize: 13)),
                    Text('${m.quantityKg.toStringAsFixed(0)} kg', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                  ],
                ),
              ),
            ),
            if (logistics != null) ...[
              const Divider(height: 20),
              Row(
                children: [
                  const Icon(Icons.local_shipping_outlined, size: 18, color: Colors.grey),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'Vehicle: ${logistics.vehicleType} • ${logistics.distanceKm} km • ${logistics.notes}',
                      style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
