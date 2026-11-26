// ============================================================
// FARMER REPOSITORY — Farm2Flow Mock Data Service
// Single source of truth for all farmer-side data
// Replace methods here when connecting to a real backend.
// ============================================================

import '../models/farmer_models.dart';
import 'market_data_service.dart';
import 'notification_event_service.dart';

class FarmerRepository {
  // ──────────────────────────────────────────
  // Singleton
  // ──────────────────────────────────────────
  static final FarmerRepository instance = FarmerRepository._internal();
  FarmerRepository._internal() {
    _seedDemoData();
  }

  // ──────────────────────────────────────────
  // In-Memory Store
  // ──────────────────────────────────────────
  final List<HarvestLot> _harvestLots = [];
  final List<SaleTransaction> _transactions = [];
  final List<BuyerFeedback> _feedbacks = [];
  final List<AppNotification> _notifications = [];
  final List<WeighbridgeToken> _tokens = [];

  // ──────────────────────────────────────────
  // HARVEST LOTS
  // ──────────────────────────────────────────

  List<HarvestLot> getHarvestLots({String? farmerId}) {
    if (farmerId != null) {
      return List.unmodifiable(
        _harvestLots.where((l) => l.farmerId == farmerId).toList(),
      );
    }
    return List.unmodifiable(_harvestLots);
  }

  HarvestLot? getLotById(String lotId) {
    try {
      return _harvestLots.firstWhere((l) => l.lotId == lotId);
    } catch (_) {
      return null;
    }
  }

  HarvestLot addHarvestLot({
    required String farmerId,
    required String farmerName,
    required String cropType,
    required String cropVariety,
    required double quantityKg,
    required DateTime harvestDate,
    required String qualityGrade,
    required String location,
    required String storageCondition,
  }) {
    final lot = HarvestLot(
      lotId: 'LOT-${DateTime.now().millisecondsSinceEpoch}',
      farmerId: farmerId,
      farmerName: farmerName,
      cropType: cropType,
      cropVariety: cropVariety,
      quantityKg: quantityKg,
      harvestDate: harvestDate,
      qualityGrade: qualityGrade,
      location: location,
      storageCondition: storageCondition,
      status: HarvestStatus.registered,
      freshnessIndex: _calculateFreshnessIndex(cropType, harvestDate),
      createdAt: DateTime.now(),
    );
    _harvestLots.insert(0, lot);

    // Dispatch real Android system notification and update repository
    NotificationEventService.instance.onProduceRegistered(
      lotId: lot.lotId,
      crop: lot.cropType,
      quantityKg: lot.quantityKg,
    );

    return lot;
  }

  void updateLotStatus(String lotId, HarvestStatus newStatus) {
    final index = _harvestLots.indexWhere((l) => l.lotId == lotId);
    if (index == -1) return;
    _harvestLots[index] = _harvestLots[index].copyWith(status: newStatus);
  }

  void assignCentreToLot(
    String lotId,
    String centreId,
    String centreName,
    String tokenNumber,
    String timeSlot,
  ) {
    final index = _harvestLots.indexWhere((l) => l.lotId == lotId);
    if (index == -1) return;
    _harvestLots[index] = _harvestLots[index].copyWith(
      assignedCentreId: centreId,
      assignedCentreName: centreName,
      tokenNumber: tokenNumber,
      timeSlot: timeSlot,
      status: HarvestStatus.slotConfirmed,
    );

    // Token confirmation notification
    _notifications.insert(
      0,
      AppNotification(
        id: 'NOTIF-${DateTime.now().millisecondsSinceEpoch}',
        type: NotificationType.tokenConfirmed,
        title: 'Weighbridge Token Confirmed',
        body: 'Token $tokenNumber assigned for $centreName at $timeSlot.',
        timestamp: DateTime.now(),
      ),
    );
  }

  void advanceLotStatus(String lotId) {
    final index = _harvestLots.indexWhere((l) => l.lotId == lotId);
    if (index == -1) return;
    final current = _harvestLots[index];
    HarvestStatus? next;
    switch (current.status) {
      case HarvestStatus.registered:
        next = HarvestStatus.slotConfirmed;
        break;
      case HarvestStatus.slotConfirmed:
        next = HarvestStatus.pickupScheduled;
        break;
      case HarvestStatus.pickupScheduled:
        next = HarvestStatus.inTransit;
        break;
      case HarvestStatus.inTransit:
        next = HarvestStatus.arrived;
        break;
      case HarvestStatus.arrived:
        next = HarvestStatus.qualityVerified;
        break;
      case HarvestStatus.qualityVerified:
        procureLot(lotId);
        return;
      case HarvestStatus.procured:
        next = HarvestStatus.dispatched;
        break;
      case HarvestStatus.dispatched:
        next = HarvestStatus.delivered;
        break;
      case HarvestStatus.delivered:
        next = HarvestStatus.settled;
        break;
      case HarvestStatus.settled:
        return;
    }
    _harvestLots[index] = current.copyWith(status: next);

    if (next == HarvestStatus.arrived) {
      NotificationEventService.instance.onFarmerArrived(
        lotId: current.lotId,
        centreName: current.assignedCentreName ?? 'Erode Procurement Centre',
      );
    } else if (next == HarvestStatus.qualityVerified) {
      NotificationEventService.instance.onQualityVerified(
        lotId: current.lotId,
        crop: current.cropType,
      );
    } else {
      _notifications.insert(
        0,
        AppNotification(
          id: 'NOTIF-${DateTime.now().millisecondsSinceEpoch}',
          type: NotificationType.procurementStatus,
          title: 'Consignment Status: ${next.label}',
          body: 'Lot ${current.lotId} is now marked as ${next.label}.',
          timestamp: DateTime.now(),
        ),
      );
    }
  }

  void verifyQuality(String lotId) {
    final index = _harvestLots.indexWhere((l) => l.lotId == lotId);
    if (index == -1) return;
    _harvestLots[index] = _harvestLots[index].copyWith(status: HarvestStatus.qualityVerified);

    NotificationEventService.instance.onQualityVerified(
      lotId: lotId,
      crop: _harvestLots[index].cropType,
    );
  }

  SaleTransaction procureLot(
    String lotId, {
    double? pricePerKg,
    String? buyerName,
    String? buyerType,
  }) {
    final index = _harvestLots.indexWhere((l) => l.lotId == lotId);
    if (index == -1) throw Exception('Lot not found');
    final lot = _harvestLots[index];
    _harvestLots[index] = lot.copyWith(status: HarvestStatus.procured);

    final effectivePrice = pricePerKg ??
        (getPriceForCrop(lot.cropType)?.currentPrice ?? 35.37);
    final total = lot.quantityKg * effectivePrice;
    final buyer = buyerName ?? 'ABC Fresh Procurement';
    final bType = buyerType ?? 'Wholesaler';
    final centre = lot.assignedCentreName ?? 'Tiruppur Agri Procurement';

    final txn = SaleTransaction(
      transactionId: 'TXN-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}',
      lotId: lot.lotId,
      farmerId: lot.farmerId,
      cropType: lot.cropType,
      cropVariety: lot.cropVariety,
      quantityKg: lot.quantityKg,
      pricePerKg: effectivePrice,
      totalAmount: total,
      buyerName: buyer,
      buyerType: bType,
      centreName: centre,
      transactionDate: DateTime.now(),
      paymentStatus: PaymentStatus.processing,
    );

    _transactions.insert(0, txn);

    // Dispatch real Android system notification for completed procurement
    NotificationEventService.instance.onProcurementCompleted(
      lotId: lot.lotId,
      crop: lot.cropType,
      quantityKg: lot.quantityKg,
      pricePerKg: effectivePrice,
      totalAmount: total,
    );

    return txn;
  }

  void settlePayment(String transactionId) {
    final index = _transactions.indexWhere((t) => t.transactionId == transactionId);
    if (index == -1) return;
    final oldTxn = _transactions[index];
    _transactions[index] = SaleTransaction(
      transactionId: oldTxn.transactionId,
      lotId: oldTxn.lotId,
      farmerId: oldTxn.farmerId,
      cropType: oldTxn.cropType,
      cropVariety: oldTxn.cropVariety,
      quantityKg: oldTxn.quantityKg,
      pricePerKg: oldTxn.pricePerKg,
      totalAmount: oldTxn.totalAmount,
      buyerName: oldTxn.buyerName,
      buyerType: oldTxn.buyerType,
      centreName: oldTxn.centreName,
      transactionDate: DateTime.now(),
      paymentStatus: PaymentStatus.paid,
    );

    // Dispatch real Android system notification for credited payment
    NotificationEventService.instance.onPaymentCompleted(
      transactionId: oldTxn.transactionId,
      crop: oldTxn.cropType,
      amount: oldTxn.totalAmount,
    );
  }

  WeighbridgeToken generateWeighbridgeToken({
    required HarvestLot lot,
    required String centreName,
    required String centreAddress,
    required String timeSlot,
    required String vehicleType,
    String? vehicleNumber,
  }) {
    final tknNum = 'TKN-${DateTime.now().year}-${(DateTime.now().millisecondsSinceEpoch % 10000).toString().padLeft(4, '0')}';
    final token = WeighbridgeToken(
      tokenId: 'TOKEN-${DateTime.now().millisecondsSinceEpoch}',
      tokenNumber: tknNum,
      lotId: lot.lotId,
      farmerId: lot.farmerId,
      farmerName: lot.farmerName,
      crop: lot.cropType,
      quantityKg: lot.quantityKg,
      centreName: centreName,
      centreAddress: centreAddress,
      bookingDate: 'Today',
      timeSlot: timeSlot,
      status: 'CONFIRMED',
      qrData: 'FARMFLOW-GATE-PASS|$tknNum|${lot.lotId}|${lot.farmerName}|${lot.cropType}|${lot.quantityKg}KG|$timeSlot',
      createdAt: DateTime.now(),
    );

    _tokens.insert(0, token);
    assignCentreToLot(lot.lotId, 'CENTRE-1', centreName, tknNum, timeSlot);
    return token;
  }

  List<WeighbridgeToken> getWeighbridgeTokens({String? farmerId}) {
    if (farmerId != null) {
      return List.unmodifiable(_tokens.where((t) => t.farmerId == farmerId).toList());
    }
    return List.unmodifiable(_tokens);
  }

  BuyerMatch getBuyerMatch(HarvestLot lot) {
    final crop = lot.cropType;
    final price = getPriceForCrop(crop)?.currentPrice ?? 35.37;
    return BuyerMatch(
      buyerId: 'BUYER-ABC-01',
      buyerName: 'ABC Fresh Procurement',
      buyerType: 'Corporate Wholesaler',
      crop: crop,
      requiredQuantityKg: lot.quantityKg >= 500 ? 1000.0 : 500.0,
      offeredPricePerKg: price,
      distanceKm: 14.5,
      matchPercentage: 94.0,
      location: 'Tiruppur District Hub',
      timingWindow: 'Today 1:00 PM – 5:00 PM',
    );
  }

  ProduceAggregation getProduceAggregation(HarvestLot lot) {
    final crop = lot.cropType;
    final currentQty = lot.quantityKg;
    final target = currentQty >= 1000 ? currentQty * 1.5 : 1000.0;
    final remaining = (target - currentQty).clamp(0.0, 5000.0);
    final half = (remaining / 2).roundToDouble();

    return ProduceAggregation(
      aggregationId: 'AGGR-${DateTime.now().millisecondsSinceEpoch}',
      buyerName: 'ABC Fresh Procurement',
      crop: crop,
      targetQuantityKg: target,
      members: [
        AggregationMember(
          farmerName: 'Farmer A (Shanmugam)',
          quantityKg: half > 0 ? half : 250.0,
          location: 'Perundurai West',
        ),
        AggregationMember(
          farmerName: 'Farmer B (Ganesan)',
          quantityKg: half > 0 ? half : 250.0,
          location: 'Erode East Cluster',
        ),
        AggregationMember(
          farmerName: '${lot.farmerName} (You)',
          quantityKg: currentQty,
          location: lot.location,
          isCurrentFarmer: true,
        ),
      ],
      status: 'MATCHED',
    );
  }

  LogisticsRecommendation getLogisticsRecommendation(HarvestLot lot, String centreName) {
    return const LogisticsRecommendation(
      vehicleType: 'Shared Mini Truck (Tata Ace)',
      distanceKm: 12.0,
      travelTimeMinutes: 30,
      estimatedTransportCost: 500.0,
      estimatedHandlingCost: 100.0,
      isSharedTransport: true,
      nearbyFarmersSharing: 3,
      notes: 'Save 40% fuel expense by sharing route with nearby farmers.',
    );
  }

  // ──────────────────────────────────────────
  // TRANSACTIONS
  // ──────────────────────────────────────────

  List<SaleTransaction> getTransactions({String? farmerId}) {
    if (farmerId != null) {
      return List.unmodifiable(
        _transactions.where((t) => t.farmerId == farmerId).toList(),
      );
    }
    return List.unmodifiable(_transactions);
  }

  /// Compute today's summary
  DailySummary getSummary({required String farmerId, required String period}) {
    final now = DateTime.now();
    DateTime cutoff;
    switch (period) {
      case '1W':
        cutoff = now.subtract(const Duration(days: 7));
        break;
      case '1M':
        cutoff = now.subtract(const Duration(days: 30));
        break;
      default:
        cutoff = DateTime(now.year, now.month, now.day);
    }

    final filtered = _transactions
        .where(
          (t) =>
              t.farmerId == farmerId &&
              t.paymentStatus == PaymentStatus.paid &&
              t.transactionDate.isAfter(cutoff),
        )
        .toList();

    double total = 0;
    double totalQty = 0;
    final Map<String, double> cropQty = {};
    final Map<String, double> cropAmt = {};

    for (final t in filtered) {
      total += t.totalAmount;
      totalQty += t.quantityKg;
      cropQty[t.cropType] = (cropQty[t.cropType] ?? 0) + t.quantityKg;
      cropAmt[t.cropType] = (cropAmt[t.cropType] ?? 0) + t.totalAmount;
    }

    final cropSales = <CropSalesSummary>[];
    int colorIdx = 0;
    cropQty.forEach((crop, qty) {
      cropSales.add(
        CropSalesSummary(
          cropName: crop,
          quantityKg: qty,
          amount: cropAmt[crop] ?? 0,
          percentage: totalQty > 0 ? (qty / totalQty) * 100 : 0,
          colorIndex: colorIdx++,
        ),
      );
    });

    return DailySummary(
      totalQuantityKg: totalQty,
      totalEarnings: total,
      completedTransactions: filtered.length,
      cropSales: cropSales,
    );
  }

  // ──────────────────────────────────────────
  // BUYER FEEDBACK
  // ──────────────────────────────────────────

  List<BuyerFeedback> getFeedbacks({String? farmerId}) {
    // In a real system farmerId would filter, here all feedback is visible
    return List.unmodifiable(_feedbacks);
  }

  // ──────────────────────────────────────────
  // NOTIFICATIONS
  // ──────────────────────────────────────────

  List<AppNotification> getNotifications() =>
      List.unmodifiable(_notifications);

  int get unreadCount => _notifications.where((n) => !n.isRead).length;

  void markAllRead() {
    for (final n in _notifications) {
      n.isRead = true;
    }
  }

  void markRead(String id) {
    final n = _notifications.firstWhere((n) => n.id == id);
    n.isRead = true;
  }

  void addNotification(AppNotification notification) {
    _notifications.insert(0, notification);
  }

  // ──────────────────────────────────────────
  // PRICE INSIGHTS
  // ──────────────────────────────────────────

  List<CropPrice> getPriceInsights() => _cropPrices;

  CropPrice? getPriceForCrop(String cropName) {
    try {
      return _cropPrices.firstWhere(
        (p) => p.cropName.toLowerCase() == cropName.toLowerCase(),
      );
    } catch (_) {
      return _cropPrices.isNotEmpty ? _cropPrices.first : null;
    }
  }

  // ──────────────────────────────────────────
  // CENTRE RECOMMENDATIONS
  // ──────────────────────────────────────────

  List<CentreRecommendation> getCentreRecommendations({
    required String cropName,
    required String location,
  }) {
    // Mock: returns centres sorted by score, filtered loosely by crop
    return List.unmodifiable(_centreRecommendations);
  }

  // ──────────────────────────────────────────
  // FRESHNESS CALCULATION
  // ──────────────────────────────────────────

  static double _calculateFreshnessIndex(String crop, DateTime harvestDate) {
    final hours = DateTime.now().difference(harvestDate).inHours.abs();
    // Crop-specific decay rates (hours to reach 50% freshness)
    final halfLifeHours = _cropHalfLife[crop.toLowerCase()] ?? 48.0;
    // Exponential decay model
    final index = 100.0 * (0.5.toDouble()) * (hours / halfLifeHours);
    // Clamp — freshness at harvest is 99.5%
    return (99.5 - index).clamp(0.0, 99.5);
  }

  static const Map<String, double> _cropHalfLife = {
    'tomato': 72.0,
    'onion': 240.0,
    'banana': 48.0,
    'turmeric': 480.0,
    'chilli': 96.0,
    'tapioca': 36.0,
    'coconut': 720.0,
    'shallots': 300.0,
    'groundnut': 600.0,
  };

  // ──────────────────────────────────────────
  // DYNAMIC PRICE INSIGHTS — Master Source of Truth
  // ──────────────────────────────────────────

  static List<CropPrice> get _cropPrices {
    final now = DateTime.now();
    return MarketDataService.allEntries.take(15).map((entry) {
      final historyRaw = MarketDataService.getPriceHistory(entry.nameEn, days: 14);
      final history = List.generate(
        historyRaw.length,
        (i) => PriceDataPoint(
          date: now.subtract(Duration(days: historyRaw.length - 1 - i)),
          price: historyRaw[i],
        ),
      );
      final centrePrices = [
        CentrePrice(
          centreName: 'Erode Regulated Hub',
          location: 'Erode',
          price: entry.directHubPrice,
          demand: entry.demandLevel,
        ),
        CentrePrice(
          centreName: 'Tiruppur Agri Procurement',
          location: 'Tiruppur',
          price: entry.regionalMandiPrice,
          demand: 'Moderate',
        ),
        CentrePrice(
          centreName: 'Local Mandi (${entry.region})',
          location: entry.region,
          price: entry.localMandiPrice,
          demand: 'Standard',
        ),
      ];
      return CropPrice(
        cropName: entry.nameEn,
        cropNameTa: entry.nameTa,
        currentPrice: entry.pricePerKg,
        trend: entry.trend == 'up' ? 'rising' : (entry.trend == 'down' ? 'falling' : 'stable'),
        demandLevel: entry.demandLevel,
        aiInsight:
            'Current hub spot rate of ₹${entry.pricePerKg.toStringAsFixed(0)}/kg at Erode Regulated Hub offers direct realization with 0% middleman commission.',
        history: history,
        centrePrices: centrePrices,
      );
    }).toList();
  }

  // ──────────────────────────────────────────
  // STATIC MOCK DATA — CENTRE RECOMMENDATIONS
  // ──────────────────────────────────────────

  static const List<CentreRecommendation> _centreRecommendations = [
    CentreRecommendation(
      centreId: 'CENTRE-TPR-01',
      centreName: 'Tiruppur Agri Procurement',
      location: 'Tiruppur, Tamil Nadu',
      distanceKm: 38.5,
      score: 81,
      pricePerKg: 35.37,
      waitingTimeMinutes: 30,
      demandLevel: 'High',
      availability: 'High',
      tag: 'BEST MATCH',
    ),
    CentreRecommendation(
      centreId: 'CENTRE-UZH-01',
      centreName: 'Uzhavar Sandhai Hub',
      location: 'Erode, Tamil Nadu',
      distanceKm: 12.3,
      score: 78,
      pricePerKg: 34.72,
      waitingTimeMinutes: 20,
      demandLevel: 'High',
      availability: 'Medium',
      tag: 'FASTEST',
    ),
    CentreRecommendation(
      centreId: 'CENTRE-PRD-01',
      centreName: 'Perundurai APMC',
      location: 'Perundurai, Tamil Nadu',
      distanceKm: 22.0,
      score: 72,
      pricePerKg: 33.90,
      waitingTimeMinutes: 45,
      demandLevel: 'Moderate',
      availability: 'High',
      tag: 'BEST VALUE',
    ),
    CentreRecommendation(
      centreId: 'CENTRE-COI-01',
      centreName: 'Coimbatore APMC',
      location: 'Coimbatore, Tamil Nadu',
      distanceKm: 67.0,
      score: 65,
      pricePerKg: 34.10,
      waitingTimeMinutes: 60,
      demandLevel: 'Moderate',
      availability: 'Medium',
      tag: 'ALTERNATIVE',
    ),
  ];

  // ──────────────────────────────────────────
  // SEED DEMO DATA
  // ──────────────────────────────────────────

  void _seedDemoData() {
    final now = DateTime.now();

    // Seed pre-existing harvest lots for Murugan Velu demo
    final lot1 = HarvestLot(
      lotId: 'LOT-MRG-001',
      farmerId: 'FARMER-MRG-001',
      farmerName: 'Murugan Velu',
      cropType: 'Tomato',
      cropVariety: 'Hybrid Tomato (PKM-1)',
      quantityKg: 500,
      harvestDate: now.subtract(const Duration(hours: 3)),
      qualityGrade: 'Grade A',
      location: 'Erode, Tamil Nadu',
      storageCondition: 'Ambient (Room Temp)',
      status: HarvestStatus.procured,
      assignedCentreId: 'CENTRE-TPR-01',
      assignedCentreName: 'Tiruppur Agri Procurement',
      tokenNumber: 'TKN-2024-0847',
      timeSlot: 'Today, 2:00 PM – 3:00 PM',
      freshnessIndex: 94.5,
      createdAt: now.subtract(const Duration(hours: 5)),
    );

    final lot2 = HarvestLot(
      lotId: 'LOT-MRG-002',
      farmerId: 'FARMER-MRG-001',
      farmerName: 'Murugan Velu',
      cropType: 'Onion',
      cropVariety: 'Red Onion (Bangalore Rose)',
      quantityKg: 320,
      harvestDate: now.subtract(const Duration(days: 2)),
      qualityGrade: 'Grade A',
      location: 'Erode, Tamil Nadu',
      storageCondition: 'Dry Storage',
      status: HarvestStatus.slotConfirmed,
      assignedCentreId: 'CENTRE-UZH-01',
      assignedCentreName: 'Uzhavar Sandhai Hub',
      tokenNumber: 'TKN-2024-0923',
      timeSlot: 'Tomorrow, 10:00 AM – 11:00 AM',
      freshnessIndex: 87.2,
      createdAt: now.subtract(const Duration(days: 2)),
    );

    final lot3 = HarvestLot(
      lotId: 'LOT-RK-001',
      farmerId: 'FARMER-ERD-101',
      farmerName: 'Ravi Kumar',
      cropType: 'Turmeric',
      cropVariety: 'Erode Turmeric',
      quantityKg: 200,
      harvestDate: now.subtract(const Duration(days: 1)),
      qualityGrade: 'Grade A',
      location: 'Erode, Tamil Nadu',
      storageCondition: 'Cool & Dry',
      status: HarvestStatus.inTransit,
      assignedCentreId: 'CENTRE-PRD-01',
      assignedCentreName: 'Perundurai APMC',
      tokenNumber: 'TKN-2024-0798',
      timeSlot: 'Today, 4:00 PM – 5:00 PM',
      freshnessIndex: 91.0,
      createdAt: now.subtract(const Duration(days: 1)),
    );

    _harvestLots.addAll([lot1, lot2, lot3]);

    // Seed completed transactions
    _transactions.addAll([
      SaleTransaction(
        transactionId: 'TXN-MRG-001',
        lotId: 'LOT-MRG-001',
        farmerId: 'FARMER-MRG-001',
        cropType: 'Tomato',
        cropVariety: 'Hybrid Tomato (PKM-1)',
        quantityKg: 500,
        pricePerKg: 35.37,
        totalAmount: 17685,
        buyerName: 'Karthik Buyer',
        buyerType: 'Wholesaler',
        centreName: 'Tiruppur Agri Procurement',
        transactionDate: now.subtract(const Duration(hours: 1)),
        paymentStatus: PaymentStatus.paid,
      ),
      SaleTransaction(
        transactionId: 'TXN-MRG-002',
        lotId: 'LOT-MRG-002',
        farmerId: 'FARMER-MRG-001',
        cropType: 'Shallots',
        cropVariety: 'Small Shallots',
        quantityKg: 150,
        pricePerKg: 45.50,
        totalAmount: 6825,
        buyerName: 'Priya Agro Exports',
        buyerType: 'Exporter',
        centreName: 'Uzhavar Sandhai Hub',
        transactionDate: now.subtract(const Duration(days: 6)),
        paymentStatus: PaymentStatus.paid,
      ),
      SaleTransaction(
        transactionId: 'TXN-MRG-003',
        lotId: 'LOT-MRG-003',
        farmerId: 'FARMER-MRG-001',
        cropType: 'Coconut',
        cropVariety: 'Hybrid Coconut',
        quantityKg: 200,
        pricePerKg: 22.40,
        totalAmount: 4480,
        buyerName: 'Sai Foods',
        buyerType: 'Processor',
        centreName: 'Erode Regulated Hub',
        transactionDate: now.subtract(const Duration(days: 20)),
        paymentStatus: PaymentStatus.processing,
      ),
      SaleTransaction(
        transactionId: 'TXN-MRG-004',
        lotId: 'LOT-MRG-004',
        farmerId: 'FARMER-MRG-001',
        cropType: 'Tomato',
        cropVariety: 'Hybrid Tomato (PKM-1)',
        quantityKg: 300,
        pricePerKg: 32.00,
        totalAmount: 9600,
        buyerName: 'City Fresh Mart',
        buyerType: 'Retailer',
        centreName: 'Tiruppur Agri Procurement',
        transactionDate: now.subtract(const Duration(days: 15)),
        paymentStatus: PaymentStatus.paid,
      ),
    ]);

    // Seed buyer feedback
    _feedbacks.addAll([
      BuyerFeedback(
        feedbackId: 'FB-001',
        transactionId: 'TXN-MRG-001',
        buyerName: 'Karthik Buyer',
        buyerType: 'Wholesaler',
        rating: 5.0,
        review:
            'Excellent quality tomatoes, delivered fresh this morning. Uniform size and colour, very good shelf life. Will buy again!',
        cropPurchased: 'Tomato',
        date: now.subtract(const Duration(hours: 30)),
      ),
      BuyerFeedback(
        feedbackId: 'FB-002',
        transactionId: 'TXN-MRG-002',
        buyerName: 'Priya Agro Exports',
        buyerType: 'Exporter',
        rating: 4.0,
        review:
            'Good quality shallots, met export standards. Moisture content was slightly high but acceptable. Overall satisfied.',
        cropPurchased: 'Shallots',
        date: now.subtract(const Duration(days: 5)),
      ),
      BuyerFeedback(
        feedbackId: 'FB-003',
        transactionId: 'TXN-MRG-004',
        buyerName: 'City Fresh Mart',
        buyerType: 'Retailer',
        rating: 4.5,
        review:
            'Very fresh produce, customers loved it. Grade A classification was accurate.',
        cropPurchased: 'Tomato',
        date: now.subtract(const Duration(days: 14)),
      ),
    ]);

    // Seed notifications
    _notifications.addAll([
      AppNotification(
        id: 'NOTIF-001',
        type: NotificationType.paymentUpdate,
        title: 'Payment Received — ₹17,685',
        body:
            'Payment for Tomato (500 kg) from Karthik Buyer has been credited to your account.',
        timestamp: now.subtract(const Duration(hours: 1)),
        isRead: false,
      ),
      AppNotification(
        id: 'NOTIF-002',
        type: NotificationType.tokenConfirmed,
        title: 'Weighbridge Token Confirmed',
        body:
            'Token TKN-2024-0923 confirmed for Uzhavar Sandhai Hub on Tomorrow, 10:00 AM.',
        timestamp: now.subtract(const Duration(hours: 2)),
        isRead: false,
      ),
      AppNotification(
        id: 'NOTIF-003',
        type: NotificationType.priceChange,
        title: 'Tomato Price Rising — ₹35/kg',
        body:
            'Tomato prices in Erode district have risen 12% today. Optimal selling window is now.',
        timestamp: now.subtract(const Duration(hours: 4)),
        isRead: false,
      ),
      AppNotification(
        id: 'NOTIF-004',
        type: NotificationType.highDemand,
        title: 'High Demand — Turmeric',
        body:
            'Turmeric demand at Erode Hub is very high. Get best prices by booking today.',
        timestamp: now.subtract(const Duration(days: 1)),
        isRead: true,
      ),
      AppNotification(
        id: 'NOTIF-005',
        type: NotificationType.upcomingSlot,
        title: 'Upcoming Slot Reminder',
        body:
            'Your weighbridge slot at Uzhavar Sandhai Hub is tomorrow at 10:00 AM. Prepare your lot.',
        timestamp: now.subtract(const Duration(hours: 6)),
        isRead: true,
      ),
      AppNotification(
        id: 'NOTIF-006',
        type: NotificationType.freshnessWarning,
        title: 'Freshness Advisory — Banana',
        body:
            'Any banana lots older than 48 hours should be dispatched immediately to prevent quality loss.',
        timestamp: now.subtract(const Duration(days: 2)),
        isRead: true,
      ),
    ]);
  }
}
