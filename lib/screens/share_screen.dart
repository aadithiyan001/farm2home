import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../state/app_state.dart';
import '../theme/app_theme.dart';

class ShareScreen extends StatelessWidget {
  final String? tokenNumber;
  final String? centreName;
  final String? timeSlot;
  final String? cropName;
  final double? quantityKg;

  const ShareScreen({
    super.key,
    this.tokenNumber,
    this.centreName,
    this.timeSlot,
    this.cropName,
    this.quantityKg,
  });

  String _getReferralCode(String userId) {
    final clean = userId.replaceAll(RegExp(r'[^A-Za-z0-9]'), '').toUpperCase();
    final suffix = clean.length >= 6 ? clean.substring(clean.length - 6) : 'F2H842';
    return 'FARM-$suffix';
  }

  String _getShareMessage(FarmFlowState state, String code, String link) {
    if (tokenNumber != null) {
      return state.isTamil
          ? 'Farm2Home மின்னணு வாயில் அனுமதிச்சீட்டு (Gate Pass)\nடோக்கன்: $tokenNumber\nகொள்முதல் மையம்: ${centreName ?? "Erode Hub"}\nநேர இடைவெளி: ${timeSlot ?? "Today"}\nவிளைபொருள்: ${cropName ?? "Agri Produce"} (${quantityKg?.toStringAsFixed(0) ?? "500"} kg)\nநேரடி சரிபார்ப்பு: $link'
          : 'Farm2Home Digital Mandi Gate Pass\nToken: $tokenNumber\nIntake Hub: ${centreName ?? "Erode Central Hub"}\nSlot: ${timeSlot ?? "Today"}\nProduce: ${cropName ?? "Agri Produce"} (${quantityKg?.toStringAsFixed(0) ?? "500"} kg)\nDirect Intake Pass: $link';
    }
    return state.isTamil
          ? 'வணக்கம்! Farm2Home செயலி மூலம் இடைத்தரகர்கள் இன்றி மண்டிகளில் அதிக விலைக்கு விளைபொருட்களை விற்கலாம். எனது பரிந்துரை குறியீடு: $code\nபதிவிறக்க: $link'
          : 'Join Farm2Home for direct APMC mandi procurement, fair weighing & instant DBT payment! Use my referral code: $code\nDownload app: $link';
  }

  void _copyToClipboard(BuildContext context, String text, String label) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(label),
        backgroundColor: AppTheme.success,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<void> _shareNatively(String message) async {
    try {
      await SharePlus.instance.share(
        ShareParams(
          text: message,
          subject: 'Farm2Home Agricultural Mandi Network',
        ),
      );
    } catch (e) {
      debugPrint('[ShareScreen] Native share error: $e');
    }
  }

  Future<void> _shareOnWhatsApp(BuildContext context, String message) async {
    final whatsappUri = Uri.parse('whatsapp://send?text=${Uri.encodeComponent(message)}');
    final webWhatsappUri = Uri.parse('https://api.whatsapp.com/send?text=${Uri.encodeComponent(message)}');

    try {
      if (await canLaunchUrl(whatsappUri)) {
        await launchUrl(whatsappUri, mode: LaunchMode.externalApplication);
      } else if (await canLaunchUrl(webWhatsappUri)) {
        await launchUrl(webWhatsappUri, mode: LaunchMode.externalApplication);
      } else {
        await _shareNatively(message);
      }
    } catch (e) {
      await _shareNatively(message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = FarmFlowProvider.of(context);
    final isDark = state.isDarkMode;

    final primary = isDark ? AppTheme.darkLightGreenAccent : AppTheme.lightPrimary;
    final textPrimary = isDark ? AppTheme.darkTextPrimary : AppTheme.lightTextPrimary;
    final textMuted = isDark ? AppTheme.darkTextMuted : AppTheme.lightTextMuted;
    final border = isDark ? AppTheme.darkBorder : AppTheme.lightBorder;

    final refCode = _getReferralCode(state.currentUser.id);
    final inviteLink = 'https://farm2home.app/join?ref=$refCode';
    final shareMessage = _getShareMessage(state, refCode, inviteLink);

    return Scaffold(
      appBar: AppBar(
        title: Text(tokenNumber != null ? state.tr('shareToken') : state.tr('shareTitle')),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Hero Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: isDark
                      ? [const Color(0xFF1B4D2E), const Color(0xFF00361A)]
                      : [const Color(0xFF2E7D32), const Color(0xFF1B5E20)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.green.withValues(alpha: 0.3),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.share, color: Colors.white, size: 28),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              tokenNumber != null
                                  ? (state.isTamil ? 'மின்னணு வாயில் அனுமதிச்சீட்டு' : 'Digital Gate Pass Sharing')
                                  : (state.isTamil ? 'விவசாயிகளை இணைத்திடுக' : 'Share Farm2Home with Farmers'),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              state.isTamil
                                  ? 'நேரடி கொள்முதல் & கூடுதல் விலை வாய்ப்பு'
                                  : 'Direct APMC Mandi Procurement & Fair Payouts',
                              style: const TextStyle(color: Colors.white70, fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  if (tokenNumber != null) ...[
                    const Divider(color: Colors.white24, height: 24),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.25),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('TOKEN NUMBER', style: TextStyle(color: Colors.white60, fontSize: 10, letterSpacing: 1)),
                              Text(tokenNumber!, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold, fontFamily: 'monospace')),
                            ],
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.greenAccent.withValues(alpha: 0.3),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              centreName ?? 'Erode Central Hub',
                              style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Referral Code Card
            Card(
              elevation: 1.5,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(color: border),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      state.tr('referralCode'),
                      style: TextStyle(fontSize: 13, color: textMuted, fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      decoration: BoxDecoration(
                        color: isDark ? AppTheme.darkSecondarySurface : Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: border),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            refCode,
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              fontFamily: 'monospace',
                              letterSpacing: 1.5,
                              color: primary,
                            ),
                          ),
                          ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: primary,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                              minimumSize: Size.zero,
                            ),
                            icon: const Icon(Icons.copy, size: 14),
                            label: Text(state.tr('copyCode'), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                            onPressed: () => _copyToClipboard(context, refCode, state.tr('codeCopied')),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 14),

            // Shareable Invite Link Card
            Card(
              elevation: 1.5,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(color: border),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      state.isTamil ? 'அழைப்பு இணைப்பு (Invite Link)' : 'Shareable Invite Link',
                      style: TextStyle(fontSize: 13, color: textMuted, fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      decoration: BoxDecoration(
                        color: isDark ? AppTheme.darkSecondarySurface : Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: border),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              inviteLink,
                              style: TextStyle(fontSize: 13, color: textPrimary),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 8),
                          IconButton(
                            icon: Icon(Icons.copy, size: 18, color: primary),
                            tooltip: state.tr('copyLink'),
                            onPressed: () => _copyToClipboard(context, inviteLink, state.tr('linkCopied')),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Direct Native Sharing Options
            Text(
              state.isTamil ? 'பகிர்வு வழிகள்' : 'Sharing Options',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: textPrimary),
            ),
            const SizedBox(height: 12),

            // WhatsApp Share Button
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF25D366),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  elevation: 2,
                ),
                icon: const Icon(Icons.chat, size: 20),
                label: Text(
                  state.tr('shareViaWhatsapp'),
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                ),
                onPressed: () => _shareOnWhatsApp(context, shareMessage),
              ),
            ),

            const SizedBox(height: 12),

            // Native System Share Sheet Button
            SizedBox(
              width: double.infinity,
              height: 48,
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: primary,
                  side: BorderSide(color: primary, width: 1.5),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                icon: const Icon(Icons.share_outlined, size: 20),
                label: Text(
                  state.tr('shareApp'),
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                ),
                onPressed: () => _shareNatively(shareMessage),
              ),
            ),

            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
