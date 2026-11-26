import 'package:flutter/material.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import 'payment_status_screen.dart';
import 'todays_summary_screen.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    FarmFlowProvider.of(context);
    final notifications = [
      {
        'id': 'notif-1',
        'title': 'Payment Settled Successfully',
        'body': '₹16,500 has been credited to your SBI Account (••4589) for 500kg Tomato consignment.',
        'time': '10 mins ago',
        'icon': Icons.account_balance_wallet,
        'color': Colors.green,
        'action': 'payment',
      },
      {
        'id': 'notif-2',
        'title': 'Weighbridge Token Active',
        'body': 'Token WB-9021 confirmed for Bay 2 at Erode Central Hub. Scheduled: 09:00 AM - 10:00 AM.',
        'time': '1 hour ago',
        'icon': Icons.qr_code_scanner,
        'color': Colors.blue,
        'action': 'token',
      },
      {
        'id': 'notif-3',
        'title': 'High Buyer Match (94%)',
        'body': 'FreshMart Direct Retail matched your 500 kg Tomato harvest with +₹2/kg direct purchase bonus.',
        'time': '3 hours ago',
        'icon': Icons.handshake,
        'color': AppTheme.primaryColor,
        'action': 'buyer',
      },
      {
        'id': 'notif-4',
        'title': 'Cluster Aggregation Benefit',
        'body': 'Your lot was grouped with 2 nearby Erode farmers, cutting logistics costs by ₹1,400.',
        'time': '5 hours ago',
        'icon': Icons.local_shipping,
        'color': Colors.orange,
        'action': 'aggregation',
      },
      {
        'id': 'notif-5',
        'title': 'Freshness Alert',
        'body': 'Your Tomato lot freshness is currently at 96%. Dispatch now to preserve Grade A rating.',
        'time': 'Yesterday',
        'icon': Icons.eco,
        'color': Colors.teal,
        'action': 'freshness',
      },
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: notifications.length,
        separatorBuilder: (_, index) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final n = notifications[index];
          final icon = n['icon'] as IconData;
          final color = n['color'] as Color;

          return Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            elevation: 1,
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              leading: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: color, size: 24),
              ),
              title: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      n['title'] as String,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                    ),
                  ),
                  Text(
                    n['time'] as String,
                    style: TextStyle(color: Colors.grey.shade500, fontSize: 11),
                  ),
                ],
              ),
              subtitle: Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  n['body'] as String,
                  style: TextStyle(color: Colors.grey.shade700, fontSize: 13),
                ),
              ),
              onTap: () {
                final action = n['action'];
                if (action == 'payment') {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const PaymentStatusScreen()),
                  );
                } else {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const TodaysSummaryScreen()),
                  );
                }
              },
            ),
          );
        },
      ),
    );
  }
}
