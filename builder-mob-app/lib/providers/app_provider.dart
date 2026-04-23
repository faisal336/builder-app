import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';
import '../services/connectivity_service.dart';
import '../services/offline_service.dart';

class AppProvider extends ChangeNotifier {
  final AuthService auth = AuthService();
  final ApiService api = ApiService();
  final OfflineService offline = OfflineService();
  final ConnectivityService connectivity = ConnectivityService();

  bool _isLoading = false;
  bool _isOnline = true;
  String? _error;

  bool get isLoading => _isLoading;
  bool get isOnline => _isOnline;
  String? get error => _error;

  // Dashboard data
  Map<String, dynamic>? dashboardData;
  Map<String, dynamic>? multiDashboardData;

  // Cached lists
  List<dynamic> projects = [];
  List<dynamic> suppliers = [];

  Future<void> init() async {
    await offline.init();

    // Listen to connectivity changes
    connectivity.onConnectivityChanged.listen((isConnected) async {
      _isOnline = isConnected;
      notifyListeners();

      if (isConnected && offline.pendingCount > 0) {
        await syncOfflineData();
      }
    });

    _isOnline = await connectivity.isConnected;
  }

  Future<bool> tryAutoLogin() async {
    _isLoading = true;
    notifyListeners();

    final result = await auth.tryAutoLogin();

    _isLoading = false;
    notifyListeners();

    if (result) {
      await loadInitialData();
    }

    return result;
  }

  Future<bool> login(String phone, String pin) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    final result = await auth.login(phone, pin);

    if (result) {
      await loadInitialData();
    } else {
      _error = 'Invalid phone or PIN';
    }

    _isLoading = false;
    notifyListeners();
    return result;
  }

  Future<void> logout() async {
    await auth.logout();
    dashboardData = null;
    multiDashboardData = null;
    projects = [];
    suppliers = [];
    notifyListeners();
  }

  Future<void> loadInitialData() async {
    try {
      final results = await Future.wait([
        api.getDashboard(),
        api.getProjects(),
      ]);

      dashboardData = results[0] as Map<String, dynamic>;
      final projectsResponse = results[1] as Map<String, dynamic>;
      projects = projectsResponse['data'] ?? [];

      notifyListeners();
    } catch (e) {
      // Might be offline — that's ok
      print('Failed to load initial data: $e');
    }
  }

  Future<void> refreshDashboard() async {
    try {
      dashboardData = await api.getDashboard();
      notifyListeners();
    } catch (e) {
      // ignore
    }
  }

  Future<Map<String, int>> syncOfflineData() async {
    final result = await offline.syncAll();
    if (result['synced']! > 0) {
      await refreshDashboard();
    }
    notifyListeners();
    return result;
  }
}
