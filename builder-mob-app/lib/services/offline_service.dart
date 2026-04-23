import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import '../config/app_config.dart';
import 'api_service.dart';
import 'connectivity_service.dart';

class OfflineQueueItem {
  final String id;
  final String endpoint;
  final String method;
  final Map<String, dynamic> data;
  final DateTime createdAt;
  bool synced;

  OfflineQueueItem({
    required this.id,
    required this.endpoint,
    required this.method,
    required this.data,
    required this.createdAt,
    this.synced = false,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'endpoint': endpoint,
    'method': method,
    'data': data,
    'created_at': createdAt.toIso8601String(),
    'synced': synced,
  };

  factory OfflineQueueItem.fromJson(Map<String, dynamic> json) => OfflineQueueItem(
    id: json['id'],
    endpoint: json['endpoint'],
    method: json['method'],
    data: Map<String, dynamic>.from(json['data']),
    createdAt: DateTime.parse(json['created_at']),
    synced: json['synced'] ?? false,
  );
}

class OfflineService {
  final ApiService _api = ApiService();
  final ConnectivityService _connectivity = ConnectivityService();
  final List<OfflineQueueItem> _queue = [];

  List<OfflineQueueItem> get pendingItems => _queue.where((i) => !i.synced).toList();
  int get pendingCount => pendingItems.length;

  Future<void> init() async {
    await _loadQueue();
  }

  /// Queue a request for later sync if offline.
  Future<Map<String, dynamic>?> queueOrExecute({
    required String endpoint,
    required String method,
    required Map<String, dynamic> data,
  }) async {
    if (await _connectivity.isConnected) {
      try {
        // Try executing immediately
        final response = method == 'POST'
            ? await _api.dio.post(endpoint, data: data)
            : await _api.dio.put(endpoint, data: data);
        return response.data;
      } catch (e) {
        // If fails, queue it
        await _addToQueue(endpoint, method, data);
        return null;
      }
    } else {
      // Offline — queue it
      await _addToQueue(endpoint, method, data);
      return null;
    }
  }

  Future<void> _addToQueue(String endpoint, String method, Map<String, dynamic> data) async {
    final item = OfflineQueueItem(
      id: const Uuid().v4(),
      endpoint: endpoint,
      method: method,
      data: data,
      createdAt: DateTime.now(),
    );
    _queue.add(item);
    await _saveQueue();
  }

  /// Sync all pending items when online.
  Future<Map<String, int>> syncAll() async {
    if (!await _connectivity.isConnected) {
      return {'synced': 0, 'failed': 0};
    }

    int synced = 0;
    int failed = 0;

    for (final item in pendingItems) {
      try {
        if (item.method == 'POST') {
          await _api.dio.post(item.endpoint, data: item.data);
        } else {
          await _api.dio.put(item.endpoint, data: item.data);
        }
        item.synced = true;
        synced++;
      } catch (e) {
        failed++;
      }
    }

    // Remove synced items
    _queue.removeWhere((i) => i.synced);
    await _saveQueue();

    return {'synced': synced, 'failed': failed};
  }

  Future<void> _loadQueue() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString(AppConfig.offlineQueueKey);
    if (data != null) {
      final list = jsonDecode(data) as List;
      _queue.clear();
      _queue.addAll(list.map((e) => OfflineQueueItem.fromJson(e)));
    }
  }

  Future<void> _saveQueue() async {
    final prefs = await SharedPreferences.getInstance();
    final data = jsonEncode(_queue.map((e) => e.toJson()).toList());
    await prefs.setString(AppConfig.offlineQueueKey, data);
  }

  Future<void> clearQueue() async {
    _queue.clear();
    await _saveQueue();
  }
}
