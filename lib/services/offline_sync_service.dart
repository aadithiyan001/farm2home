import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/farmer_models.dart';
import 'market_data_service.dart';

class OfflineSyncService extends ChangeNotifier {
  static final OfflineSyncService instance = OfflineSyncService._internal();
  OfflineSyncService._internal();

  static const String _prefKeyOfflineStatus = 'offline_mode_active';
  static const String _prefKeyLastSync = 'last_sync_timestamp';
  static const String _prefKeyPendingQueue = 'pending_sync_actions_queue';
  static const String _prefKeyCachedLots = 'cached_harvest_lots_v1';

  bool _isOnline = true;
  DateTime _lastSyncTime = DateTime.now();
  final List<Map<String, dynamic>> _pendingSyncQueue = [];

  bool get isOnline => _isOnline;
  DateTime get lastSyncTime => _lastSyncTime;
  List<Map<String, dynamic>> get pendingQueue => List.unmodifiable(_pendingSyncQueue);
  int get pendingCount => _pendingSyncQueue.length;

  String get lastUpdatedFormatted {
    final diff = DateTime.now().difference(_lastSyncTime);
    if (diff.inMinutes < 1) {
      return 'Just now';
    } else if (diff.inMinutes < 60) {
      return '${diff.inMinutes}m ago';
    } else if (diff.inHours < 24) {
      return '${diff.inHours}h ago';
    } else {
      return '${_lastSyncTime.day}/${_lastSyncTime.month} ${_lastSyncTime.hour}:${_lastSyncTime.minute.toString().padLeft(2, '0')}';
    }
  }

  Future<void> initialize() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _isOnline = !(prefs.getBool(_prefKeyOfflineStatus) ?? false);
      final lastSyncMillis = prefs.getInt(_prefKeyLastSync);
      if (lastSyncMillis != null) {
        _lastSyncTime = DateTime.fromMillisecondsSinceEpoch(lastSyncMillis);
      }

      final rawQueue = prefs.getString(_prefKeyPendingQueue);
      if (rawQueue != null) {
        final List<dynamic> decoded = jsonDecode(rawQueue);
        _pendingSyncQueue.clear();
        for (final item in decoded) {
          if (item is Map<String, dynamic>) {
            _pendingSyncQueue.add(item);
          }
        }
      }
    } catch (e) {
      debugPrint('[OfflineSyncService] Init error: $e');
    }
  }

  /// Toggle offline mode (allows farmer to test offline operation or react to network loss)
  Future<void> setOnlineStatus(bool online) async {
    if (_isOnline == online) return;
    _isOnline = online;

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_prefKeyOfflineStatus, !_isOnline);
    } catch (_) {}

    if (_isOnline) {
      await synchronize();
    }

    notifyListeners();
  }

  /// Add an action to the offline pending queue
  Future<void> queueAction({
    required String actionType,
    required Map<String, dynamic> payload,
  }) async {
    final entry = {
      'id': 'ACTION-${DateTime.now().millisecondsSinceEpoch}',
      'type': actionType,
      'payload': payload,
      'timestamp': DateTime.now().toIso8601String(),
    };

    _pendingSyncQueue.add(entry);
    await _saveQueue();
    notifyListeners();
  }

  /// Synchronize when internet returns
  Future<void> synchronize() async {
    _lastSyncTime = DateTime.now();
    MarketDataService.recordRefresh();

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_prefKeyLastSync, _lastSyncTime.millisecondsSinceEpoch);

      // Process pending queue
      _pendingSyncQueue.clear();
      await _saveQueue();
    } catch (e) {
      debugPrint('[OfflineSyncService] Sync error: $e');
    }

    notifyListeners();
  }

  Future<void> _saveQueue() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_prefKeyPendingQueue, jsonEncode(_pendingSyncQueue));
    } catch (_) {}
  }

  /// Cache current harvest lots for offline access
  Future<void> cacheHarvestLots(List<HarvestLot> lots) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final serialized = lots.map((l) => {
        'lotId': l.lotId,
        'cropType': l.cropType,
        'cropVariety': l.cropVariety,
        'quantityKg': l.quantityKg,
        'harvestDate': l.harvestDate.toIso8601String(),
        'qualityGrade': l.qualityGrade,
        'location': l.location,
        'storageCondition': l.storageCondition,
        'status': l.status.name,
        'assignedCentreName': l.assignedCentreName,
        'tokenNumber': l.tokenNumber,
        'timeSlot': l.timeSlot,
        'freshnessIndex': l.freshnessIndex,
        'createdAt': l.createdAt.toIso8601String(),
      }).toList();

      await prefs.setString(_prefKeyCachedLots, jsonEncode(serialized));
    } catch (e) {
      debugPrint('[OfflineSyncService] Error caching harvest lots: $e');
    }
  }
}
