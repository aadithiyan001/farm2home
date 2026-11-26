import 'dart:convert';
import 'package:flutter/foundation.dart';
import '../models/booking_model.dart';
import '../models/farmer_models.dart';
import 'notification_service.dart';
import 'farmer_repository.dart';

/// Event types supported by FarmFlow's event-driven notification architecture.
enum NotificationEventType {
  slotConfirmed,
  slotReminder,
  produceRegistered,
  farmerArrived,
  qualityVerified,
  procurementCompleted,
  paymentCompleted,
}

/// Domain event representing an actionable FarmFlow notification.
class FarmFlowNotificationEvent {
  final String id;
  final NotificationEventType type;
  final String title;
  final String body;
  final DateTime timestamp;
  final Map<String, dynamic> payload;

  const FarmFlowNotificationEvent({
    required this.id,
    required this.type,
    required this.title,
    required this.body,
    required this.timestamp,
    required this.payload,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'type': type.name,
    'title': title,
    'body': body,
    'timestamp': timestamp.toIso8601String(),
    'payload': payload,
  };
}

/// Service that coordinates FarmFlow business events with Android system notifications,
/// local scheduled reminders, in-app notification state, and server-side push triggers.
class NotificationEventService {
  static final NotificationEventService instance = NotificationEventService._internal();
  NotificationEventService._internal();

  /// Hook for triggering real-time server push notifications.
  /// When a backend (e.g. Firebase Cloud Functions / Firestore / Node.js API) is connected,
  /// this method forwards the event payload to the server-side trigger endpoint.
  Future<void> _sendToBackendTrigger(FarmFlowNotificationEvent event) async {
    // In local/mock architecture, this serves as the modular integration hook.
    // In production, this would make an HTTPS request or write to a Firestore 'notifications' collection:
    // await http.post(Uri.parse('https://api.farmflow.in/v1/notify'), body: jsonEncode(event.toJson()));
    debugPrint('[FarmFlow Event Dispatcher] Modular backend hook triggered for event: ${event.type.name}');
    debugPrint('[FarmFlow Event Dispatcher] Event Payload: ${jsonEncode(event.toJson())}');
  }

  /// Dispatches a notification event:
  /// 1. Displays REAL Android system notification in notification shade
  /// 2. Records notification in FarmerRepository for in-app history & badge count
  /// 3. Forwards to backend trigger hook
  Future<void> dispatchEvent(FarmFlowNotificationEvent event) async {
    // 1. Show real Android system notification
    await NotificationService.instance.showSystemNotification(
      id: event.id.hashCode.abs(),
      title: event.title,
      body: event.body,
      payload: jsonEncode(event.payload),
    );

    // 2. Synchronize with in-app repository notifications
    FarmerRepository.instance.addNotification(
      AppNotification(
        id: event.id,
        type: _mapToAppNotificationType(event.type),
        title: event.title,
        body: event.body,
        timestamp: event.timestamp,
      ),
    );

    // 3. Trigger backend dispatch hook
    await _sendToBackendTrigger(event);
  }

  /// Event 1: Farmer confirms a procurement slot.
  /// Generates the confirmed notification and schedules the 30-min approaching reminder.
  Future<void> onSlotConfirmed(SlotBooking booking) async {
    final event = FarmFlowNotificationEvent(
      id: 'NOTIF-SLOT-${booking.bookingId}',
      type: NotificationEventType.slotConfirmed,
      title: 'Procurement Slot Confirmed',
      body: 'Your ${booking.crop} • ${booking.quantityKg.toStringAsFixed(0)} kg slot is confirmed at ${booking.centreName} for ${booking.timeSlot}.',
      timestamp: DateTime.now(),
      payload: {
        'route': 'slot_confirmed',
        'bookingId': booking.bookingId,
        'centreName': booking.centreName,
        'timeSlot': booking.timeSlot,
      },
    );

    await dispatchEvent(event);

    // Schedule 30-minute approaching reminder
    _scheduleSlotApproachingReminder(booking);
  }

  /// Schedules a real Android system notification 30 minutes before the allocated slot.
  void _scheduleSlotApproachingReminder(SlotBooking booking) {
    final slotTime = _parseSlotTimeToDateTime(booking.timeSlot);
    if (slotTime == null) return;

    final reminderTime = slotTime.subtract(const Duration(minutes: 30));
    final now = DateTime.now();

    // If 30 minutes before is in the future, schedule it;
    // For immediate testing if the slot is very soon, schedule for 1 minute from now
    DateTime targetTime;
    if (reminderTime.isAfter(now)) {
      targetTime = reminderTime;
    } else if (slotTime.isAfter(now)) {
      // Slot is within 30 minutes: schedule reminder for next minute
      targetTime = now.add(const Duration(minutes: 1));
    } else {
      // Slot was earlier today: simulate reminder for next session or skip
      return;
    }

    final reminderEvent = FarmFlowNotificationEvent(
      id: 'REMINDER-${booking.bookingId}',
      type: NotificationEventType.slotReminder,
      title: 'Upcoming Procurement Slot',
      body: 'Your procurement slot at ${booking.centreName} starts at ${booking.timeSlot}.',
      timestamp: targetTime,
      payload: {
        'route': 'procurement_tracking',
        'bookingId': booking.bookingId,
      },
    );

    NotificationService.instance.scheduleSlotReminder(
      id: reminderEvent.id.hashCode.abs(),
      title: reminderEvent.title,
      body: reminderEvent.body,
      scheduledDate: targetTime,
      payload: jsonEncode(reminderEvent.payload),
    );
  }

  /// Event 2: Produce/Harvest lot registration accepted.
  Future<void> onProduceRegistered({
    required String lotId,
    required String crop,
    required double quantityKg,
  }) async {
    final event = FarmFlowNotificationEvent(
      id: 'NOTIF-REG-${DateTime.now().millisecondsSinceEpoch}',
      type: NotificationEventType.produceRegistered,
      title: 'Produce Registration Accepted',
      body: '${quantityKg.toStringAsFixed(0)} kg of $crop registered as $lotId.',
      timestamp: DateTime.now(),
      payload: {
        'route': 'procurement_tracking',
        'lotId': lotId,
      },
    );

    await dispatchEvent(event);
  }

  /// Event 3: Farmer arrives at procurement centre.
  Future<void> onFarmerArrived({
    required String lotId,
    required String centreName,
  }) async {
    final event = FarmFlowNotificationEvent(
      id: 'NOTIF-ARRIVE-${DateTime.now().millisecondsSinceEpoch}',
      type: NotificationEventType.farmerArrived,
      title: 'Farmer Arrived at Centre',
      body: 'Produce for $lotId has arrived at $centreName and queued for weighbridge inspection.',
      timestamp: DateTime.now(),
      payload: {
        'route': 'procurement_tracking',
        'lotId': lotId,
      },
    );

    await dispatchEvent(event);
  }

  /// Event 4: Produce quality inspection verified.
  Future<void> onQualityVerified({
    required String lotId,
    required String crop,
    String grade = 'Grade A',
  }) async {
    final event = FarmFlowNotificationEvent(
      id: 'NOTIF-QUAL-${DateTime.now().millisecondsSinceEpoch}',
      type: NotificationEventType.qualityVerified,
      title: 'Produce Accepted — $grade',
      body: 'Your $crop lot ($lotId) has passed mandi quality inspection with $grade (99% Freshness).',
      timestamp: DateTime.now(),
      payload: {
        'route': 'produce_accepted',
        'lotId': lotId,
      },
    );

    await dispatchEvent(event);
  }

  /// Event 5: Produce procurement completed.
  Future<void> onProcurementCompleted({
    required String lotId,
    required String crop,
    required double quantityKg,
    required double pricePerKg,
    required double totalAmount,
  }) async {
    final event = FarmFlowNotificationEvent(
      id: 'NOTIF-PROC-${DateTime.now().millisecondsSinceEpoch}',
      type: NotificationEventType.procurementCompleted,
      title: 'Procurement Completed — $crop',
      body: '${quantityKg.toStringAsFixed(0)} kg procured at ₹${pricePerKg.toStringAsFixed(2)}/kg. Total ₹${totalAmount.toStringAsFixed(0)} is processing.',
      timestamp: DateTime.now(),
      payload: {
        'route': 'payment_summary',
        'lotId': lotId,
      },
    );

    await dispatchEvent(event);
  }

  /// Event 6: Consignment payment credited/settled.
  Future<void> onPaymentCompleted({
    required String transactionId,
    required String crop,
    required double amount,
  }) async {
    final event = FarmFlowNotificationEvent(
      id: 'NOTIF-PAY-${DateTime.now().millisecondsSinceEpoch}',
      type: NotificationEventType.paymentCompleted,
      title: 'Payment Received',
      body: 'DBT bank transfer of ₹${amount.toStringAsFixed(0)} for $crop (Ref: $transactionId) credited to your account.',
      timestamp: DateTime.now(),
      payload: {
        'route': 'payment_received',
        'transactionId': transactionId,
      },
    );

    await dispatchEvent(event);
  }

  /// Helper to convert string time slot (e.g. "2:30 PM" or "2:00 PM - 3:00 PM") to today's DateTime.
  DateTime? _parseSlotTimeToDateTime(String slot) {
    try {
      final startTimeStr = slot.split('-').first.trim();
      final parts = startTimeStr.split(' ');
      if (parts.length != 2) return null;

      final timeParts = parts[0].split(':');
      var hour = int.parse(timeParts[0]);
      final minute = int.parse(timeParts[1]);
      final isPm = parts[1].toUpperCase() == 'PM';

      if (isPm && hour < 12) hour += 12;
      if (!isPm && hour == 12) hour = 0;

      final now = DateTime.now();
      return DateTime(now.year, now.month, now.day, hour, minute);
    } catch (_) {
      return null;
    }
  }

  NotificationType _mapToAppNotificationType(NotificationEventType type) {
    switch (type) {
      case NotificationEventType.slotConfirmed:
      case NotificationEventType.slotReminder:
        return NotificationType.tokenConfirmed;
      case NotificationEventType.paymentCompleted:
        return NotificationType.paymentUpdate;
      case NotificationEventType.produceRegistered:
      case NotificationEventType.farmerArrived:
      case NotificationEventType.qualityVerified:
      case NotificationEventType.procurementCompleted:
        return NotificationType.procurementStatus;
    }
  }
}
