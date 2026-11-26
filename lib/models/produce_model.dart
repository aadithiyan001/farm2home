class ProduceRegistration {
  final String farmerName;
  final String crop;
  final double quantityKg;
  final String location;
  final String readyStatus;
  final String harvestTime;
  final String expectedSellingDate;
  final String qualityGrade;
  final DateTime registeredAt;

  ProduceRegistration({
    required this.farmerName,
    required this.crop,
    required this.quantityKg,
    required this.location,
    this.readyStatus = 'Harvested & Ready for Transport',
    this.harvestTime = 'Harvested 2 hours ago (இன்று காலை)',
    this.expectedSellingDate = 'Today / இன்று',
    this.qualityGrade = 'Grade A (Premium Mandi Quality)',
    DateTime? registeredAt,
  }) : registeredAt = registeredAt ?? DateTime.now();

  Map<String, dynamic> toJson() {
    return {
      'farmer_name': farmerName,
      'crop': crop,
      'quantity_kg': quantityKg,
      'location': location,
      'ready_status': readyStatus,
      'harvest_time': harvestTime,
      'expected_selling_date': expectedSellingDate,
      'quality_grade': qualityGrade,
      'registered_at': registeredAt.toIso8601String(),
    };
  }

  factory ProduceRegistration.fromJson(Map<String, dynamic> json) {
    return ProduceRegistration(
      farmerName: json['farmer_name'] as String? ?? 'Ravi Kumar',
      crop: json['crop'] as String? ?? 'Tomato',
      quantityKg: (json['quantity_kg'] as num?)?.toDouble() ?? 500.0,
      location: json['location'] as String? ?? 'Erode',
      readyStatus: json['ready_status'] as String? ?? 'Harvested & Ready for Transport',
      harvestTime: json['harvest_time'] as String? ?? 'Harvested 2 hours ago',
      expectedSellingDate: json['expected_selling_date'] as String? ?? 'Today',
      qualityGrade: json['quality_grade'] as String? ?? 'Grade A',
      registeredAt: json['registered_at'] != null
          ? DateTime.parse(json['registered_at'] as String)
          : DateTime.now(),
    );
  }
}
