enum MilestoneState { completed, inProgress, upcoming }

class MilestoneItem {
  final String titleKey;
  final String descKey;
  final MilestoneState state;
  final String? timestamp;

  const MilestoneItem({
    required this.titleKey,
    required this.descKey,
    required this.state,
    this.timestamp,
  });

  Map<String, dynamic> toJson() => {
    'title_key': titleKey,
    'desc_key': descKey,
    'state': state.name,
    'timestamp': timestamp,
  };

  factory MilestoneItem.fromJson(Map<String, dynamic> json) => MilestoneItem(
    titleKey: json['title_key'] as String,
    descKey: json['desc_key'] as String,
    state: MilestoneState.values.firstWhere(
      (e) => e.name == json['state'],
      orElse: () => MilestoneState.upcoming,
    ),
    timestamp: json['timestamp'] as String?,
  );
}

class SlotBooking {
  final String bookingId;
  final String tokenNumber;
  final String farmerName;
  final String crop;
  final double quantityKg;
  final String location;
  final String centreName;
  final String centreAddress;
  final String timeSlot;
  final String vehicleType;
  final String? vehicleNumber;
  final double predictedPricePerKg;
  final double estimatedTotalAmount;
  final String status;
  final DateTime bookingTime;
  final List<MilestoneItem> milestones;

  SlotBooking({
    required this.bookingId,
    required this.tokenNumber,
    required this.farmerName,
    required this.crop,
    required this.quantityKg,
    required this.location,
    required this.centreName,
    required this.centreAddress,
    required this.timeSlot,
    required this.vehicleType,
    this.vehicleNumber,
    required this.predictedPricePerKg,
    required this.estimatedTotalAmount,
    this.status = 'Confirmed',
    DateTime? bookingTime,
    List<MilestoneItem>? milestones,
  })  : bookingTime = bookingTime ?? DateTime.now(),
        milestones = milestones ?? defaultMilestones(bookingId: bookingId);

  static List<MilestoneItem> defaultMilestones({required String bookingId}) {
    return [
      MilestoneItem(
        titleKey: 'stepBooked',
        descKey: 'stepBookedDesc',
        state: MilestoneState.completed,
        timestamp: 'Today, 10:30 AM',
      ),
      const MilestoneItem(
        titleKey: 'stepTransit',
        descKey: 'stepTransitDesc',
        state: MilestoneState.inProgress,
        timestamp: 'Estimated: 1:30 PM',
      ),
      const MilestoneItem(
        titleKey: 'stepGate',
        descKey: 'stepGateDesc',
        state: MilestoneState.upcoming,
      ),
      const MilestoneItem(
        titleKey: 'stepQuality',
        descKey: 'stepQualityDesc',
        state: MilestoneState.upcoming,
      ),
      const MilestoneItem(
        titleKey: 'stepWeigh',
        descKey: 'stepWeighDesc',
        state: MilestoneState.upcoming,
      ),
      const MilestoneItem(
        titleKey: 'stepPayment',
        descKey: 'stepPaymentDesc',
        state: MilestoneState.upcoming,
      ),
    ];
  }

  Map<String, dynamic> toJson() => {
    'booking_id': bookingId,
    'token_number': tokenNumber,
    'farmer_name': farmerName,
    'crop': crop,
    'quantity_kg': quantityKg,
    'location': location,
    'centre_name': centreName,
    'centre_address': centreAddress,
    'time_slot': timeSlot,
    'vehicle_type': vehicleType,
    'vehicle_number': vehicleNumber,
    'predicted_price_per_kg': predictedPricePerKg,
    'estimated_total_amount': estimatedTotalAmount,
    'status': status,
    'booking_time': bookingTime.toIso8601String(),
    'milestones': milestones.map((m) => m.toJson()).toList(),
  };

  factory SlotBooking.fromJson(Map<String, dynamic> json) => SlotBooking(
    bookingId: json['booking_id'] as String,
    tokenNumber: json['token_number'] as String,
    farmerName: json['farmer_name'] as String,
    crop: json['crop'] as String,
    quantityKg: (json['quantity_kg'] as num).toDouble(),
    location: json['location'] as String,
    centreName: json['centre_name'] as String,
    centreAddress: json['centre_address'] as String,
    timeSlot: json['time_slot'] as String,
    vehicleType: json['vehicle_type'] as String,
    vehicleNumber: json['vehicle_number'] as String?,
    predictedPricePerKg: (json['predicted_price_per_kg'] as num).toDouble(),
    estimatedTotalAmount: (json['estimated_total_amount'] as num).toDouble(),
    status: json['status'] as String? ?? 'Confirmed',
    bookingTime: DateTime.parse(json['booking_time'] as String),
    milestones: (json['milestones'] as List?)
        ?.map((m) => MilestoneItem.fromJson(m as Map<String, dynamic>))
        .toList(),
  );
}
