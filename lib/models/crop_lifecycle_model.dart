// ============================================================
// CROP LIFECYCLE MODEL — Farm2Home
// Centralized multi-stage crop growth models for Tamil Nadu agriculture.
// ============================================================

class CropGrowthStage {
  final String stageNameEn;
  final String stageNameTa;
  final int startDay;
  final int endDay;
  final double progressPercent;
  final String descriptionEn;
  final String descriptionTa;
  final String imageUrl;
  final String keyTaskEn;
  final String keyTaskTa;

  const CropGrowthStage({
    required this.stageNameEn,
    required this.stageNameTa,
    required this.startDay,
    required this.endDay,
    required this.progressPercent,
    required this.descriptionEn,
    required this.descriptionTa,
    required this.imageUrl,
    required this.keyTaskEn,
    required this.keyTaskTa,
  });
}

class CropLifecycleInfo {
  final String cropId;
  final String cropNameEn;
  final String cropNameTa;
  final String totalDurationRange;
  final int totalDays;
  final String idealTemp;
  final String waterRequirement;
  final String soilRequirement;
  final String suitableDistricts;
  final List<CropGrowthStage> stages;
  final int defaultCurrentDay;

  const CropLifecycleInfo({
    required this.cropId,
    required this.cropNameEn,
    required this.cropNameTa,
    required this.totalDurationRange,
    required this.totalDays,
    required this.idealTemp,
    required this.waterRequirement,
    required this.soilRequirement,
    required this.suitableDistricts,
    required this.stages,
    this.defaultCurrentDay = 40,
  });

  CropGrowthStage get currentStage {
    for (final s in stages) {
      if (defaultCurrentDay >= s.startDay && defaultCurrentDay <= s.endDay) {
        return s;
      }
    }
    return stages.last;
  }

  int get remainingDays => (totalDays - defaultCurrentDay).clamp(0, totalDays);
}

class CropLifecycleRepository {
  CropLifecycleRepository._();

  static final Map<String, CropLifecycleInfo> _lifecycles = {
    'tomato': const CropLifecycleInfo(
      cropId: 'tomato',
      cropNameEn: 'Tomato',
      cropNameTa: 'தக்காளி',
      totalDurationRange: '80 - 100 days',
      totalDays: 90,
      idealTemp: '20 - 30°C',
      waterRequirement: 'Medium (Drip recommended)',
      soilRequirement: 'Well-drained red loam or sandy loam',
      suitableDistricts: 'Erode, Salem, Dharmapuri, Dindigul, Coimbatore',
      defaultCurrentDay: 40,
      stages: [
        CropGrowthStage(
          stageNameEn: 'Seed / Nursery',
          stageNameTa: 'விதை / நாற்றுப்பண்ணை',
          startDay: 0,
          endDay: 6,
          progressPercent: 0.08,
          descriptionEn: 'Seed germination and healthy seedling growth in pro-trays.',
          descriptionTa: 'தட்டுகளில் விதை முளைப்பு மற்றும் ஆரோக்கியமான நாற்று வளர்ச்சி.',
          imageUrl: 'https://images.unsplash.com/photo-1592924357228-91a4daadcfea?w=400&auto=format&fit=crop&q=80',
          keyTaskEn: 'Ensure light misting twice daily',
          keyTaskTa: 'நாளைக்கு இருமுறை நீர் தெளிக்கவும்',
        ),
        CropGrowthStage(
          stageNameEn: 'Transplanting',
          stageNameTa: 'மறுநடவு',
          startDay: 7,
          endDay: 19,
          progressPercent: 0.22,
          descriptionEn: 'Field transplanting with proper spacing and basal manure.',
          descriptionTa: 'முறையான இடைவெளியில் அடி உரம் இட்டு நிலத்தில் நடவு செய்தல்.',
          imageUrl: 'https://images.unsplash.com/photo-1592924357228-91a4daadcfea?w=400&auto=format&fit=crop&q=80',
          keyTaskEn: 'Apply root stimulant bio-fertilizer',
          keyTaskTa: 'வேர் வளர்ச்சி ஊக்கி உரமிடுங்கள்',
        ),
        CropGrowthStage(
          stageNameEn: 'Vegetative Growth',
          stageNameTa: 'வளர்ச்சி நிலை',
          startDay: 20,
          endDay: 39,
          progressPercent: 0.44,
          descriptionEn: 'Sturdy stem branching and vigorous canopy expansion.',
          descriptionTa: 'வலுவான தண்டு கிளைத்தல் மற்றும் பசுமை இலை வளர்ச்சி.',
          imageUrl: 'https://images.unsplash.com/photo-1592924357228-91a4daadcfea?w=400&auto=format&fit=crop&q=80',
          keyTaskEn: 'Staking support and weed removal',
          keyTaskTa: 'தாங்கு குச்சிகள் நடுதல் மற்றும் களையெடுத்தல்',
        ),
        CropGrowthStage(
          stageNameEn: 'Flowering',
          stageNameTa: 'பூக்கும் நிலை',
          startDay: 40,
          endDay: 59,
          progressPercent: 0.65,
          descriptionEn: 'Yellow flower blossoms ready for fruit setting.',
          descriptionTa: 'காய் பிடிப்பதற்காக பூக்கள் மலரும் உச்சகட்ட நிலை.',
          imageUrl: 'https://images.unsplash.com/photo-1592924357228-91a4daadcfea?w=400&auto=format&fit=crop&q=80',
          keyTaskEn: 'Maintain constant soil moisture; monitor blossom end rot',
          keyTaskTa: 'சீரான ஈரப்பதம் பராமரிக்கவும்; பூ உதிர்வை கண்காணிக்கவும்',
        ),
        CropGrowthStage(
          stageNameEn: 'Fruit Development',
          stageNameTa: 'காய் வளர்ச்சி',
          startDay: 60,
          endDay: 79,
          progressPercent: 0.88,
          descriptionEn: 'Green fruits maturing to breaker turning stage.',
          descriptionTa: 'பச்சை காய்கள் மெதுவாக பழுக்கும் தொடக்க நிலை.',
          imageUrl: 'https://images.unsplash.com/photo-1592924357228-91a4daadcfea?w=400&auto=format&fit=crop&q=80',
          keyTaskEn: 'Potash supplementation for fruit firming and sheen',
          keyTaskTa: 'பொட்டாஷ் உரம் அளித்து நிறம் மற்றும் திரட்சியை கூட்டவும்',
        ),
        CropGrowthStage(
          stageNameEn: 'Harvest',
          stageNameTa: 'அறுவடை',
          startDay: 80,
          endDay: 100,
          progressPercent: 1.0,
          descriptionEn: 'Firm, glossy ripe red tomatoes ready for APMC Mandi dispatch.',
          descriptionTa: 'விற்பனைக்கு தயாரான பழுத்த செழுமையான தக்காளி அறுவடை.',
          imageUrl: 'https://images.unsplash.com/photo-1592924357228-91a4daadcfea?w=400&auto=format&fit=crop&q=80',
          keyTaskEn: 'Harvest early morning and pack in ventilated plastic crates',
          keyTaskTa: 'காலை வேளையில் பறித்து தரம் பிரித்து பெட்டிகளில் அடுக்கவும்',
        ),
      ],
    ),
    'rice': const CropLifecycleInfo(
      cropId: 'rice',
      cropNameEn: 'Paddy / Rice',
      cropNameTa: 'நெல்',
      totalDurationRange: '120 - 140 days',
      totalDays: 130,
      idealTemp: '22 - 35°C',
      waterRequirement: 'High (Canal / River basin flooded irrigation)',
      soilRequirement: 'Clayey loam / fertile Delta alluvium',
      suitableDistricts: 'Thanjavur, Tiruvarur, Nagapattinam, Tiruchirappalli, Madurai',
      defaultCurrentDay: 55,
      stages: [
        CropGrowthStage(
          stageNameEn: 'Seedling Nursery',
          stageNameTa: 'நாற்றங்கால்',
          startDay: 0,
          endDay: 20,
          progressPercent: 0.15,
          descriptionEn: 'Wet nursery sprouted seed bed preparation.',
          descriptionTa: 'முளைகட்டிய விதை நாற்றங்கால் தயாரிப்பு.',
          imageUrl: 'https://images.unsplash.com/photo-1586201375761-83865001e31c?w=400&auto=format&fit=crop&q=80',
          keyTaskEn: 'Thin layer water maintenance',
          keyTaskTa: 'மெல்லிய நீர் மட்டம் காக்கவும்',
        ),
        CropGrowthStage(
          stageNameEn: 'Transplanting & Tillering',
          stageNameTa: 'நடவு & தூர்கட்டுதல்',
          startDay: 21,
          endDay: 50,
          progressPercent: 0.38,
          descriptionEn: 'Main field puddled transplantation and active tiller branching.',
          descriptionTa: 'சேற்று வயலில் நடுதல் மற்றும் தூர் வெடித்தல்.',
          imageUrl: 'https://images.unsplash.com/photo-1586201375761-83865001e31c?w=400&auto=format&fit=crop&q=80',
          keyTaskEn: 'Cono-weeder passing and urea split application',
          keyTaskTa: 'கோனோ வீடர் மூலம் களையெடுத்தல்',
        ),
        CropGrowthStage(
          stageNameEn: 'Panicle Initiation',
          stageNameTa: 'கதிர் உருவாவதல்',
          startDay: 51,
          endDay: 75,
          progressPercent: 0.58,
          descriptionEn: 'Microscopic panicle forming inside the boot leaf.',
          descriptionTa: 'குருத்து இலையினுள் கதிர் உருவாகும் முக்கிய நிலை.',
          imageUrl: 'https://images.unsplash.com/photo-1586201375761-83865001e31c?w=400&auto=format&fit=crop&q=80',
          keyTaskEn: 'Prevent stem borer pest with bio-pesticide',
          keyTaskTa: 'தண்டு துளைப்பான் பூச்சிகளை கட்டுப்படுத்தவும்',
        ),
        CropGrowthStage(
          stageNameEn: 'Flowering & Heading',
          stageNameTa: 'பால் பிடிக்கும் நிலை',
          startDay: 76,
          endDay: 100,
          progressPercent: 0.77,
          descriptionEn: 'Emerged earheads with milky grain formation.',
          descriptionTa: 'வெளிவந்த கதிர்களில் பால் பிடித்து மணி முற்றுதல்.',
          imageUrl: 'https://images.unsplash.com/photo-1586201375761-83865001e31c?w=400&auto=format&fit=crop&q=80',
          keyTaskEn: 'Maintain 5cm standing water in the field',
          keyTaskTa: 'வயலில் 5 செ.மீ நீர் தொடர்ந்து நிறுத்துங்கள்',
        ),
        CropGrowthStage(
          stageNameEn: 'Grain Ripening & Harvest',
          stageNameTa: 'முதிர்வு & அறுவடை',
          startDay: 101,
          endDay: 130,
          progressPercent: 1.0,
          descriptionEn: 'Golden yellow mature paddy panicles ready for combined harvester.',
          descriptionTa: 'பொன்னிறமாக முற்றிய நெற்கதிர்கள் இயந்திர அறுவடைக்கு தயார்.',
          imageUrl: 'https://images.unsplash.com/photo-1586201375761-83865001e31c?w=400&auto=format&fit=crop&q=80',
          keyTaskEn: 'Drain water 10 days before combine harvest',
          keyTaskTa: 'அறுவடைக்கு 10 நாள் முன் தண்ணீரை வடிக்கவும்',
        ),
      ],
    ),
    'onion': const CropLifecycleInfo(
      cropId: 'onion',
      cropNameEn: 'Onion (Shallots / Bellary)',
      cropNameTa: 'வெங்காயம் (சின்ன வெங்காயம்)',
      totalDurationRange: '90 - 110 days',
      totalDays: 95,
      idealTemp: '15 - 30°C',
      waterRequirement: 'Moderate (Frequent light irrigations)',
      soilRequirement: 'Deep crumbly red soil / alluvial loam',
      suitableDistricts: 'Perambalur, Tiruppur, Dindigul, Namakkal, Erode',
      defaultCurrentDay: 35,
      stages: [
        CropGrowthStage(
          stageNameEn: 'Bulb Set Planting',
          stageNameTa: 'விதை வெங்காயம் நடுதல்',
          startDay: 0,
          endDay: 12,
          progressPercent: 0.12,
          descriptionEn: 'Planting healthy mother bulbs in raised ridges.',
          descriptionTa: 'பார்களில் தரமான தாய் வெங்காயம் நடுதல்.',
          imageUrl: 'https://images.unsplash.com/photo-1618512496248-a07fe83aa8cb?w=400&auto=format&fit=crop&q=80',
          keyTaskEn: 'Trichoderma viride bulb treatment',
          keyTaskTa: 'பூஞ்சான விதை நேர்த்தி செய்யவும்',
        ),
        CropGrowthStage(
          stageNameEn: 'Foliage Development',
          stageNameTa: 'தாள் வளர்ச்சி',
          startDay: 13,
          endDay: 40,
          progressPercent: 0.42,
          descriptionEn: 'Lush green tubular shoots and root system growth.',
          descriptionTa: 'பசுமையான வெங்காய தாள் மற்றும் வேர் வளர்ச்சி.',
          imageUrl: 'https://images.unsplash.com/photo-1618512496248-a07fe83aa8cb?w=400&auto=format&fit=crop&q=80',
          keyTaskEn: 'Hand weeding and micronutrient spray',
          keyTaskTa: 'கைக்களையெடுத்து நுண்ணூட்ட உரம் தெளிக்கவும்',
        ),
        CropGrowthStage(
          stageNameEn: 'Bulb Swelling',
          stageNameTa: 'கிழங்கு பருத்தல்',
          startDay: 41,
          endDay: 75,
          progressPercent: 0.78,
          descriptionEn: 'Underground shallot cluster enlargement.',
          descriptionTa: 'பூமிக்கடியில் வெங்காயக் கொத்து பெரிதாகும் நிலை.',
          imageUrl: 'https://images.unsplash.com/photo-1618512496248-a07fe83aa8cb?w=400&auto=format&fit=crop&q=80',
          keyTaskEn: 'Avoid water stagnation; apply potassium sulfate',
          keyTaskTa: 'தண்ணீர் தேங்காமல் காக்கவும்',
        ),
        CropGrowthStage(
          stageNameEn: 'Neck Fall & Harvest',
          stageNameTa: 'தாள் சாய்வு & அறுவடை',
          startDay: 76,
          endDay: 95,
          progressPercent: 1.0,
          descriptionEn: '50% top tops fall over signaling peak bulb maturity.',
          descriptionTa: '50% தாள்கள் சாய்ந்ததும் அறுவடை செய்து உலர்த்தவும்.',
          imageUrl: 'https://images.unsplash.com/photo-1618512496248-a07fe83aa8cb?w=400&auto=format&fit=crop&q=80',
          keyTaskEn: 'Sun shade curing for 4 days before Mandi lotting',
          keyTaskTa: '4 நாட்கள் நிழலில் உலர்த்தி தரம் பிரிக்கவும்',
        ),
      ],
    ),
    'chilli': const CropLifecycleInfo(
      cropId: 'chilli',
      cropNameEn: 'Chilli',
      cropNameTa: 'மிளகாய்',
      totalDurationRange: '120 - 150 days',
      totalDays: 135,
      idealTemp: '20 - 32°C',
      waterRequirement: 'Moderate',
      soilRequirement: 'Well-drained black cotton / red loamy soil',
      suitableDistricts: 'Ramanathapuram, Thoothukudi, Virudhunagar, Erode',
      defaultCurrentDay: 45,
      stages: [
        CropGrowthStage(
          stageNameEn: 'Nursery & Seedling',
          stageNameTa: 'நாற்றுப் பருவம்',
          startDay: 0,
          endDay: 25,
          progressPercent: 0.18,
          descriptionEn: 'Shade net nursery seedling cultivation.',
          descriptionTa: 'நிழல் வலை குடிலில் நாற்று வளர்ப்பு.',
          imageUrl: 'https://images.unsplash.com/photo-1588252303782-cb80119abd6d?w=400&auto=format&fit=crop&q=80',
          keyTaskEn: 'Hardening seedlings before field planting',
          keyTaskTa: 'நடவுக்கு முன் நாற்றுகளை பக்குவப்படுத்தவும்',
        ),
        CropGrowthStage(
          stageNameEn: 'Field Establishment',
          stageNameTa: 'நிலத்தில் வேரூன்றுதல்',
          startDay: 26,
          endDay: 55,
          progressPercent: 0.40,
          descriptionEn: 'Rapid vegetative branching and canopy setting.',
          descriptionTa: 'விறுவிறுப்பான கிளை பரவுதல் மற்றும் இலை வளர்ச்சி.',
          imageUrl: 'https://images.unsplash.com/photo-1588252303782-cb80119abd6d?w=400&auto=format&fit=crop&q=80',
          keyTaskEn: 'Neem oil spray to deter thrips and leaf curl',
          keyTaskTa: 'இலை சுருட்டைக்கு வேப்பெண்ணெய் தெளிக்கவும்',
        ),
        CropGrowthStage(
          stageNameEn: 'Flowering & Fruit Setting',
          stageNameTa: 'பூத்து பிஞ்சு விடுதல்',
          startDay: 56,
          endDay: 90,
          progressPercent: 0.67,
          descriptionEn: 'Abundant white flowers and emerald green chillies formation.',
          descriptionTa: 'வெள்ளை மலர்கள் தோன்றி பச்சை மிளகாய் காய்த்தல்.',
          imageUrl: 'https://images.unsplash.com/photo-1588252303782-cb80119abd6d?w=400&auto=format&fit=crop&q=80',
          keyTaskEn: 'Balanced NPK fertigation through drip line',
          keyTaskTa: 'சொட்டு நீர் வழியாக சரிவிகித சத்து வழங்கவும்',
        ),
        CropGrowthStage(
          stageNameEn: 'Green & Red Pod Harvest',
          stageNameTa: 'மிளகாய் பறிப்பு',
          startDay: 91,
          endDay: 135,
          progressPercent: 1.0,
          descriptionEn: 'Regular pickings for fresh green chilli or sun-drying for red chilli.',
          descriptionTa: 'பச்சை மிளகாய் அல்லது காய்ந்த வத்தல் அறுவடை.',
          imageUrl: 'https://images.unsplash.com/photo-1588252303782-cb80119abd6d?w=400&auto=format&fit=crop&q=80',
          keyTaskEn: 'Weekly picking rounds to stimulate continued flowering',
          keyTaskTa: 'தொடர்ந்து பூக்க வாரம் ஒருமுறை பறிப்பு செய்யவும்',
        ),
      ],
    ),
  };

  static CropLifecycleInfo getLifecycleForCrop(String cropName) {
    final lower = cropName.trim().toLowerCase();
    for (final key in _lifecycles.keys) {
      if (lower == key || lower.contains(key)) return _lifecycles[key]!;
    }
    if (lower.contains('paddy') || lower.contains('rice') || lower.contains('நெல்')) {
      return _lifecycles['rice']!;
    }
    if (lower.contains('onion') || lower.contains('வெங்காயம்')) {
      return _lifecycles['onion']!;
    }
    if (lower.contains('chilli') || lower.contains('மிளகாய்')) {
      return _lifecycles['chilli']!;
    }
    // Default safe fallback is Tomato
    return _lifecycles['tomato']!;
  }
}
