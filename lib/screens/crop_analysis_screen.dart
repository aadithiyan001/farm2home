import 'package:flutter/material.dart';
import '../services/crop_analysis_service.dart';
import '../services/device_permission_service.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/crop_image_widget.dart';
import '../widgets/farm2home_header.dart';

// ============================================================
// CROP IMAGE ANALYSIS SCREEN — Farm2Home
// Matches Screenshot 6: AI-powered crop diagnostic analysis,
// real crop image preview, progress state, detection confidence,
// growth stage, harvest estimate, crop health, and recommendations.
// ============================================================

class CropAnalysisScreen extends StatefulWidget {
  final String? initialCropName;
  final String? initialPhotoUrl;

  const CropAnalysisScreen({
    super.key,
    this.initialCropName,
    this.initialPhotoUrl,
  });

  @override
  State<CropAnalysisScreen> createState() => _CropAnalysisScreenState();
}

class _CropAnalysisScreenState extends State<CropAnalysisScreen> {
  bool _isAnalyzing = true;
  CropAnalysisResult? _analysisResult;
  late String _cropName;
  String? _photoUrl;

  @override
  void initState() {
    super.initState();
    _cropName = widget.initialCropName ?? 'Tomato';
    _photoUrl = widget.initialPhotoUrl;
    _runAnalysis();
  }

  Future<void> _runAnalysis() async {
    setState(() => _isAnalyzing = true);
    final result = await CropAnalysisService.analyzeCrop(cropHint: _cropName);
    if (!mounted) return;
    setState(() {
      _isAnalyzing = false;
      _analysisResult = result;
    });
  }

  Future<void> _handleRetakePhoto(BuildContext context) async {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Analyze New Crop Photo',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              ListTile(
                leading: const Icon(Icons.camera_alt, color: Color(0xFF1B4D2E)),
                title: const Text('Take New Photo (Camera)'),
                onTap: () async {
                  Navigator.pop(ctx);
                  final file = await DevicePermissionService.capturePhoto(context);
                  if (file != null && mounted) {
                    _runAnalysis();
                  }
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_library, color: Color(0xFF1B4D2E)),
                title: const Text('Select from Gallery'),
                onTap: () async {
                  Navigator.pop(ctx);
                  final file = await DevicePermissionService.pickImageFromGallery(context);
                  if (file != null && mounted) {
                    _runAnalysis();
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = FarmFlowProvider.of(context);
    final isDark = state.isDarkMode;

    final cardBg = isDark ? AppTheme.darkSecondarySurface : AppTheme.lightCardSurface;
    final textPrimary = isDark ? AppTheme.darkTextPrimary : AppTheme.lightTextPrimary;
    final textMuted = isDark ? AppTheme.darkTextMuted : AppTheme.lightTextMuted;
    final border = isDark ? AppTheme.darkBorder : AppTheme.lightBorder;

    final res = _analysisResult;

    return Scaffold(
      backgroundColor: isDark ? AppTheme.darkBg : AppTheme.lightBg,
      body: Column(
        children: [
          Farm2HomeHeader(
            title: state.isTamil ? 'பயிர் நுண்ணறிவு ஆய்வு' : 'Crop Analysis',
            subtitle: 'AI powered agricultural insights',
            onBack: () => Navigator.of(context).maybePop(),
          ),
          Expanded(
            child: ListView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              children: [
                // 1. Prominent Crop Photograph Preview
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Stack(
                    alignment: Alignment.bottomCenter,
                    children: [
                      CropImageWidget(
                        cropName: _cropName,
                        imageUrl: _photoUrl,
                        width: double.infinity,
                        height: 200,
                        fit: BoxFit.cover,
                        borderRadius: 16,
                      ),
                      if (_isAnalyzing)
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                          color: const Color(0xCC000000),
                          child: Row(
                            children: const [
                              SizedBox(
                                width: 14,
                                height: 14,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                ),
                              ),
                              SizedBox(width: 10),
                              Text(
                                'Analyzing leaf health & fruit clusters...',
                                style: TextStyle(color: Colors.white, fontSize: 12),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // 2. Diagnostic Results Card
                if (_isAnalyzing)
                  Container(
                    padding: const EdgeInsets.all(28),
                    decoration: BoxDecoration(
                      color: cardBg,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: border, width: 0.8),
                    ),
                    child: Column(
                      children: const [
                        CircularProgressIndicator(
                          valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF1B4D2E)),
                        ),
                        SizedBox(height: 16),
                        Text(
                          'Analyzing Crop Photograph...',
                          style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                        ),
                        SizedBox(height: 6),
                        Text(
                          'Detecting crop species, growth stage, and foliage vigor',
                          style: TextStyle(fontSize: 12, color: Colors.grey),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  )
                else if (res != null)
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: cardBg,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: border, width: 0.8),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Detected Crop & Confidence Pill
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  state.isTamil ? 'கண்டறியப்பட்ட பயிர்' : 'Detected Crop',
                                  style: TextStyle(fontSize: 11, color: textMuted, fontWeight: FontWeight.w500),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  state.isTamil
                                      ? '${res.detectedCropTa} (${res.detectedCrop})'
                                      : '${res.detectedCrop} (${res.detectedCropTa})',
                                  style: const TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFFD32F2F),
                                  ),
                                ),
                              ],
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: const Color(0xFFE8F5E9),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: const Color(0xFF2E7D32).withValues(alpha: 0.4)),
                              ),
                              child: Row(
                                children: [
                                  Text(
                                    state.isTamil ? 'துல்லியம்: ' : 'Confidence: ',
                                    style: const TextStyle(fontSize: 10, color: Color(0xFF2E7D32)),
                                  ),
                                  Text(
                                    '${res.confidencePercent}%',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF1B4D2E),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),

                        const Divider(height: 24),

                        // Growth Stage
                        _buildInsightRow(
                          icon: Icons.grass_rounded,
                          title: state.isTamil ? 'வளர்ச்சி நிலை' : 'Growth Stage',
                          value: res.growthStage,
                          textPrimary: textPrimary,
                          textMuted: textMuted,
                        ),

                        const SizedBox(height: 12),

                        // Estimated Harvest
                        _buildInsightRow(
                          icon: Icons.calendar_month_outlined,
                          title: state.isTamil ? 'எதிர்பார்க்கும் அறுவடை' : 'Estimated Harvest',
                          value: res.estimatedHarvestDays,
                          textPrimary: textPrimary,
                          textMuted: textMuted,
                        ),

                        const SizedBox(height: 12),

                        // Crop Health
                        _buildInsightRow(
                          icon: Icons.verified_user_outlined,
                          title: state.isTamil ? 'பயிர் ஆரோக்கியம்' : 'Crop Health',
                          value: res.cropHealth,
                          isHealthBadge: true,
                          textPrimary: textPrimary,
                          textMuted: textMuted,
                        ),

                        const SizedBox(height: 12),

                        // Possible Issues
                        _buildInsightRow(
                          icon: Icons.warning_amber_rounded,
                          title: state.isTamil ? 'கவனிக்க வேண்டியவை' : 'Possible Issues',
                          value: res.possibleIssues,
                          valueColor: const Color(0xFFD97706),
                          textPrimary: textPrimary,
                          textMuted: textMuted,
                        ),

                        const Divider(height: 24),

                        // Recommendation Box
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: const Color(0xFFE8F5E9),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(Icons.check_circle_outline, color: Color(0xFF1B4D2E), size: 18),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      state.isTamil ? 'பரிந்துரைக்கப்பட்ட நடவடிக்கை' : 'Recommendation',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFF1B4D2E),
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      res.recommendation,
                                      style: const TextStyle(fontSize: 12, color: Color(0xFF1B4D2E)),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                const SizedBox(height: 24),

                // 3. Bottom Actions: Save to My Crop & Retake Photo
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1B4D2E),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Crop analysis saved to your farm records!'),
                        backgroundColor: AppTheme.success,
                      ),
                    );
                    Navigator.of(context).maybePop();
                  },
                  icon: const Icon(Icons.save_outlined, size: 18),
                  label: Text(
                    state.isTamil ? 'எனது பயிரில் சேமிக்கவும்' : 'Save to My Crop',
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                  ),
                ),

                const SizedBox(height: 10),

                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    side: BorderSide(color: border),
                  ),
                  onPressed: () => _handleRetakePhoto(context),
                  icon: const Icon(Icons.camera_alt_outlined, size: 18, color: Color(0xFF1B4D2E)),
                  label: Text(
                    state.isTamil ? 'மீண்டும் படம் எடு' : 'Retake Photo',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: textPrimary),
                  ),
                ),

                const SizedBox(height: 20),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static Widget _buildInsightRow({
    required IconData icon,
    required String title,
    required String value,
    Color? valueColor,
    bool isHealthBadge = false,
    required Color textPrimary,
    required Color textMuted,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: const Color(0xFF1B4D2E)),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(fontSize: 11, color: textMuted, fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 2),
              if (isHealthBadge)
                Row(
                  children: [
                    const Icon(Icons.check_circle, size: 14, color: Color(0xFF2E7D32)),
                    const SizedBox(width: 4),
                    Text(
                      value,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF2E7D32),
                      ),
                    ),
                  ],
                )
              else
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: valueColor ?? textPrimary,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
