// ============================================================
// CROP ANALYSIS SERVICE — Farm2Home
// Diagnostic image analysis abstraction layer for crop health.
// ============================================================

class CropAnalysisResult {
  final String detectedCrop;
  final String detectedCropTa;
  final int confidencePercent;
  final String growthStage;
  final String estimatedHarvestDays;
  final String cropHealth;
  final String possibleIssues;
  final String recommendation;
  final bool isHealthy;

  const CropAnalysisResult({
    required this.detectedCrop,
    required this.detectedCropTa,
    required this.confidencePercent,
    required this.growthStage,
    required this.estimatedHarvestDays,
    required this.cropHealth,
    required this.possibleIssues,
    required this.recommendation,
    this.isHealthy = true,
  });
}

class CropAnalysisService {
  CropAnalysisService._();

  static Future<CropAnalysisResult> analyzeCrop({String? cropHint}) async {
    // Realistic AI diagnostic simulation delay
    await Future.delayed(const Duration(milliseconds: 1400));

    final hint = (cropHint ?? 'tomato').toLowerCase();

    if (hint.contains('rice') || hint.contains('paddy')) {
      return const CropAnalysisResult(
        detectedCrop: 'Paddy / Rice',
        detectedCropTa: 'நெல்',
        confidencePercent: 96,
        growthStage: 'Panicle Heading Stage',
        estimatedHarvestDays: '28 - 35 days',
        cropHealth: 'Good (Healthy Canopy)',
        possibleIssues: 'Early stem borer traces on outer border',
        recommendation: 'Apply Neem kernel seed extract spray and maintain water level.',
        isHealthy: true,
      );
    } else if (hint.contains('onion')) {
      return const CropAnalysisResult(
        detectedCrop: 'Onion',
        detectedCropTa: 'வெங்காயம்',
        confidencePercent: 93,
        growthStage: 'Bulb Formation',
        estimatedHarvestDays: '22 - 30 days',
        cropHealth: 'Healthy (Strong Root Base)',
        possibleIssues: 'Minor tip yellowing due to dry heat',
        recommendation: 'Provide light evening irrigation; avoid water logging.',
        isHealthy: true,
      );
    } else if (hint.contains('chilli')) {
      return const CropAnalysisResult(
        detectedCrop: 'Chilli',
        detectedCropTa: 'மிளகாய்',
        confidencePercent: 95,
        growthStage: 'Flowering & Fruiting',
        estimatedHarvestDays: '14 - 20 days',
        cropHealth: 'Vigorous',
        possibleIssues: 'Mild thrips warning on upper young leaves',
        recommendation: 'Spray yellow sticky traps and bio-organic fungicide.',
        isHealthy: true,
      );
    }

    // Default Tomato diagnostic matching Screenshot 6
    return const CropAnalysisResult(
      detectedCrop: 'Tomato',
      detectedCropTa: 'தக்காளி',
      confidencePercent: 94,
      growthStage: 'Flowering',
      estimatedHarvestDays: '18 - 24 days',
      cropHealth: 'Healthy',
      possibleIssues: 'Mild leaf stress from temperature fluctuation',
      recommendation: 'Continue regular morning drip irrigation monitoring.',
      isHealthy: true,
    );
  }
}
