class MarketplaceListing {
  final String id;
  final String cropName;
  final String cropNameTa;
  final double quantityKg;
  final double pricePerKg;
  final String qualityGrade;
  final DateTime availableDate;
  final String location;
  final String farmerName;
  final String contactPhone;
  final String? description;
  final bool isFarmerListing;
  final DateTime createdAt;

  const MarketplaceListing({
    required this.id,
    required this.cropName,
    required this.cropNameTa,
    required this.quantityKg,
    required this.pricePerKg,
    required this.qualityGrade,
    required this.availableDate,
    required this.location,
    required this.farmerName,
    required this.contactPhone,
    this.description,
    this.isFarmerListing = true,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'cropName': cropName,
    'cropNameTa': cropNameTa,
    'quantityKg': quantityKg,
    'pricePerKg': pricePerKg,
    'qualityGrade': qualityGrade,
    'availableDate': availableDate.toIso8601String(),
    'location': location,
    'farmerName': farmerName,
    'contactPhone': contactPhone,
    'description': description,
    'isFarmerListing': isFarmerListing,
    'createdAt': createdAt.toIso8601String(),
  };

  factory MarketplaceListing.fromJson(Map<String, dynamic> json) => MarketplaceListing(
    id: json['id'] as String,
    cropName: json['cropName'] as String,
    cropNameTa: json['cropNameTa'] as String? ?? json['cropName'] as String,
    quantityKg: (json['quantityKg'] as num).toDouble(),
    pricePerKg: (json['pricePerKg'] as num).toDouble(),
    qualityGrade: json['qualityGrade'] as String? ?? 'Grade A',
    availableDate: DateTime.parse(json['availableDate'] as String),
    location: json['location'] as String,
    farmerName: json['farmerName'] as String,
    contactPhone: json['contactPhone'] as String? ?? '9443278102',
    description: json['description'] as String?,
    isFarmerListing: json['isFarmerListing'] as bool? ?? true,
    createdAt: DateTime.parse(json['createdAt'] as String),
  );
}
