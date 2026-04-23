import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../config/app_config.dart';

class ApiService {
  late Dio _dio;
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;

  ApiService._internal() {
    _initDio(AppConfig.baseUrl);
  }

  void _initDio(String baseUrl) {
    _dio = Dio(BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
    ));

    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        final token = await _storage.read(key: AppConfig.tokenKey);
        if (token != null) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        final locale = await _storage.read(key: AppConfig.localeKey) ?? 'en';
        options.headers['Accept-Language'] = locale;
        handler.next(options);
      },
      onError: (error, handler) {
        if (error.response?.statusCode == 401) {
          // Token expired — trigger re-login
          _storage.delete(key: AppConfig.tokenKey);
        }
        handler.next(error);
      },
    ));
  }

  Dio get dio => _dio;

  /// Update base URL at runtime (from settings/login screen)
  Future<void> updateBaseUrl(String newUrl) async {
    await AppConfig.setBaseUrl(newUrl);
    _initDio(newUrl);
  }

  /// Reload base URL from storage
  Future<void> reloadBaseUrl() async {
    await AppConfig.loadBaseUrl();
    _initDio(AppConfig.baseUrl);
  }

  // --- Auth ---
  Future<Map<String, dynamic>> login(String phone, String pin) async {
    final response = await _dio.post('/app-login', data: {
      'phone': phone,
      'pin': pin,
      'device_name': 'mobile-app',
    });
    return response.data;
  }

  Future<void> logout() async {
    try {
      await _dio.post('/logout');
    } finally {
      await _storage.delete(key: AppConfig.tokenKey);
    }
  }

  Future<Map<String, dynamic>> getUser() async {
    final response = await _dio.get('/user');
    return response.data;
  }

  // --- Dashboard ---
  Future<Map<String, dynamic>> getDashboard() async {
    final response = await _dio.get('/dashboard');
    return response.data;
  }

  Future<Map<String, dynamic>> getMultiDashboard() async {
    final response = await _dio.get('/multi-dashboard');
    return response.data;
  }

  // --- Projects ---
  Future<Map<String, dynamic>> getProjects({int page = 1, String? status}) async {
    final response = await _dio.get('/projects', queryParameters: {
      'page': page,
      if (status != null) 'status': status,
    });
    return response.data;
  }

  // --- Labor ---
  Future<Map<String, dynamic>> getLabor({int page = 1, bool activeOnly = true}) async {
    final response = await _dio.get('/labor', queryParameters: {
      'page': page,
      'active_only': activeOnly,
    });
    return response.data;
  }

  Future<Map<String, dynamic>> getLaborDetail(int id) async {
    final response = await _dio.get('/labor/$id');
    return response.data;
  }

  // --- Payments ---
  Future<Map<String, dynamic>> createLaborPayment(Map<String, dynamic> data) async {
    final response = await _dio.post('/payments/labor', data: data);
    return response.data;
  }

  Future<Map<String, dynamic>> createSupplierPayment(Map<String, dynamic> data) async {
    final response = await _dio.post('/payments/supplier', data: data);
    return response.data;
  }

  // --- Suppliers ---
  Future<Map<String, dynamic>> getSuppliers({int page = 1}) async {
    final response = await _dio.get('/suppliers', queryParameters: {'page': page});
    return response.data;
  }

  // --- Reports ---
  Future<Map<String, dynamic>> getLaborReport(String month, {int? projectId}) async {
    final response = await _dio.get('/reports/labor', queryParameters: {
      'month': month,
      if (projectId != null) 'project_id': projectId,
    });
    return response.data;
  }

  Future<Map<String, dynamic>> getExpenseReport(String from, String to, {int? projectId}) async {
    final response = await _dio.get('/reports/expenses', queryParameters: {
      'from': from,
      'to': to,
      if (projectId != null) 'project_id': projectId,
    });
    return response.data;
  }

  Future<Map<String, dynamic>> getProjectFinancial(int projectId) async {
    final response = await _dio.get('/reports/project-financial', queryParameters: {
      'project_id': projectId,
    });
    return response.data;
  }

  Future<Map<String, dynamic>> getCashFlow(String from, String to) async {
    final response = await _dio.get('/reports/cash-flow', queryParameters: {
      'from': from,
      'to': to,
    });
    return response.data;
  }

  // --- PDF Downloads ---
  Future<String> downloadPdf(String endpoint, String filename, Map<String, dynamic>? params) async {
    final dir = await _getDownloadDir();
    final path = '$dir/$filename';

    await _dio.download(
      endpoint,
      path,
      queryParameters: params,
    );

    return path;
  }

  Future<String> _getDownloadDir() async {
    // Will be resolved at runtime
    return '/tmp';
  }

  // --- File Upload ---
  Future<Map<String, dynamic>> uploadReceipt(String filePath) async {
    final formData = FormData.fromMap({
      'image': await MultipartFile.fromFile(filePath),
    });
    final response = await _dio.post('/upload/receipt', data: formData);
    return response.data;
  }

  Future<Map<String, dynamic>> uploadSiteImages(List<String> filePaths) async {
    final formData = FormData();
    for (final path in filePaths) {
      formData.files.add(MapEntry('images[]', await MultipartFile.fromFile(path)));
    }
    final response = await _dio.post('/upload/site-image', data: formData);
    return response.data;
  }

  // --- Daily Expenses ---
  Future<Map<String, dynamic>> getDailyExpenses({String? month, int? projectId}) async {
    final response = await _dio.get('/daily-expenses', queryParameters: {
      'month': month ?? DateTime.now().toString().substring(0, 7),
      if (projectId != null) 'project_id': projectId,
    });
    return response.data;
  }

  Future<Map<String, dynamic>> createDailyExpense(Map<String, dynamic> data) async {
    final response = await _dio.post('/daily-expenses', data: data);
    return response.data;
  }

  Future<void> deleteDailyExpense(int id) async {
    await _dio.delete('/daily-expenses/$id');
  }

  // --- Daily Wages ---
  Future<Map<String, dynamic>> getDailyWages({String? month, int? projectId}) async {
    final response = await _dio.get('/daily-wages', queryParameters: {
      'month': month ?? DateTime.now().toString().substring(0, 7),
      if (projectId != null) 'project_id': projectId,
    });
    return response.data;
  }

  Future<Map<String, dynamic>> createDailyWage(Map<String, dynamic> data) async {
    final response = await _dio.post('/daily-wages', data: data);
    return response.data;
  }

  Future<Map<String, dynamic>> updateDailyWage(int id, Map<String, dynamic> data) async {
    final response = await _dio.put('/daily-wages/$id', data: data);
    return response.data;
  }

  Future<void> deleteDailyWage(int id) async {
    await _dio.delete('/daily-wages/$id');
  }

  // --- Suppliers ---
  Future<Map<String, dynamic>> getSupplierDetail(int id) async {
    final response = await _dio.get('/suppliers/$id');
    return response.data;
  }

  Future<Map<String, dynamic>> getSupplierLedger(int id, {String? from, String? to}) async {
    final response = await _dio.get('/suppliers/$id/ledger', queryParameters: {
      if (from != null) 'from': from,
      if (to != null) 'to': to,
    });
    return response.data;
  }

  Future<Map<String, dynamic>> createSupplier(Map<String, dynamic> data) async {
    final response = await _dio.post('/suppliers', data: data);
    return response.data;
  }

  Future<Map<String, dynamic>> getSupplierBalances() async {
    final response = await _dio.get('/suppliers/balances');
    return response.data;
  }

  // --- Clients ---
  Future<Map<String, dynamic>> getClients({int page = 1, String? search}) async {
    final response = await _dio.get('/clients', queryParameters: {
      'page': page,
      if (search != null) 'search': search,
    });
    return response.data;
  }

  Future<Map<String, dynamic>> getClientDetail(int id) async {
    final response = await _dio.get('/clients/$id');
    return response.data;
  }

  Future<Map<String, dynamic>> createClient(Map<String, dynamic> data) async {
    final response = await _dio.post('/clients', data: data);
    return response.data;
  }

  Future<Map<String, dynamic>> updateClient(int id, Map<String, dynamic> data) async {
    final response = await _dio.put('/clients/$id', data: data);
    return response.data;
  }

  // --- Projects ---
  Future<Map<String, dynamic>> getProjectDetail(int id) async {
    final response = await _dio.get('/projects/$id');
    return response.data;
  }

  Future<Map<String, dynamic>> createProject(Map<String, dynamic> data) async {
    final response = await _dio.post('/projects', data: data);
    return response.data;
  }

  Future<Map<String, dynamic>> updateProject(int id, Map<String, dynamic> data) async {
    final response = await _dio.put('/projects/$id', data: data);
    return response.data;
  }

  // --- Payments ---
  Future<Map<String, dynamic>> getClientPayments({int page = 1}) async {
    final response = await _dio.get('/payments/client', queryParameters: {'page': page});
    return response.data;
  }

  Future<Map<String, dynamic>> getSupplierPayments({int page = 1}) async {
    final response = await _dio.get('/payments/supplier', queryParameters: {'page': page});
    return response.data;
  }

  Future<Map<String, dynamic>> getLaborPayments({int page = 1}) async {
    final response = await _dio.get('/payments/labor', queryParameters: {'page': page});
    return response.data;
  }

  Future<Map<String, dynamic>> createClientPayment(Map<String, dynamic> data) async {
    final response = await _dio.post('/payments/client', data: data);
    return response.data;
  }

  Future<Map<String, dynamic>> createTransfer(Map<String, dynamic> data) async {
    final response = await _dio.post('/payments/transfer', data: data);
    return response.data;
  }

  // --- Accounts ---
  Future<List<dynamic>> getAccounts() async {
    final response = await _dio.get('/accounts');
    if (response.data is List) return response.data;
    return response.data['data'] ?? [];
  }

  Future<Map<String, dynamic>> getAccountDetail(int id) async {
    final response = await _dio.get('/accounts/$id');
    return response.data;
  }

  Future<Map<String, dynamic>> getAccountStatement(int id, {String? from, String? to}) async {
    final response = await _dio.get('/accounts/$id/statement', queryParameters: {
      if (from != null) 'from': from,
      if (to != null) 'to': to,
    });
    return response.data;
  }

  Future<Map<String, dynamic>> createAccount(Map<String, dynamic> data) async {
    final response = await _dio.post('/accounts', data: data);
    return response.data;
  }

  // --- Quotations ---
  Future<Map<String, dynamic>> getQuotations({int page = 1}) async {
    final response = await _dio.get('/quotations', queryParameters: {'page': page});
    return response.data;
  }

  Future<Map<String, dynamic>> getQuotationDetail(int id) async {
    final response = await _dio.get('/quotations/$id');
    return response.data;
  }

  Future<Map<String, dynamic>> createQuotation(Map<String, dynamic> data) async {
    final response = await _dio.post('/quotations', data: data);
    return response.data;
  }

  Future<List<dynamic>> getQuotationTemplates() async {
    final response = await _dio.get('/quotation-templates');
    return response.data;
  }

  // --- Payment Milestones ---
  Future<Map<String, dynamic>> getPaymentMilestones({int page = 1, int? projectId}) async {
    final response = await _dio.get('/payment-milestones', queryParameters: {
      'page': page,
      if (projectId != null) 'project_id': projectId,
    });
    return response.data;
  }

  Future<Map<String, dynamic>> getPaymentMilestoneDetail(int id) async {
    final response = await _dio.get('/payment-milestones/$id');
    return response.data;
  }

  Future<Map<String, dynamic>> createPaymentMilestone(Map<String, dynamic> data) async {
    final response = await _dio.post('/payment-milestones', data: data);
    return response.data;
  }

  Future<Map<String, dynamic>> updatePaymentMilestone(int id, Map<String, dynamic> data) async {
    final response = await _dio.put('/payment-milestones/$id', data: data);
    return response.data;
  }

  Future<Map<String, dynamic>> getProjectMilestoneSummary({int? projectId}) async {
    final response = await _dio.get('/payment-milestones/project-summary', queryParameters: {
      if (projectId != null) 'project_id': projectId,
    });
    return response.data;
  }

  // --- Transactions ---
  Future<Map<String, dynamic>> getTransactions({int page = 1, int? accountId}) async {
    final response = await _dio.get('/transactions', queryParameters: {
      'page': page,
      if (accountId != null) 'account_id': accountId,
    });
    return response.data;
  }

  // --- Labor CRUD ---
  Future<Map<String, dynamic>> createLabor(Map<String, dynamic> data) async {
    final response = await _dio.post('/labor', data: data);
    return response.data;
  }

  // --- Profile ---
  Future<Map<String, dynamic>> updateProfile(Map<String, dynamic> data) async {
    final response = await _dio.put('/user', data: data);
    return response.data;
  }

  Future<Map<String, dynamic>> changePin(Map<String, dynamic> data) async {
    final response = await _dio.post('/user/change-pin', data: data);
    return response.data;
  }

  Future<Map<String, dynamic>> updateCompanySettings(Map<String, dynamic> data) async {
    final response = await _dio.put('/company', data: data);
    return response.data;
  }

  // --- Dashboard Cash Flow ---
  Future<Map<String, dynamic>> getDashboardCashFlow() async {
    final response = await _dio.get('/dashboard/cash-flow');
    return response.data;
  }

  // --- Consolidated Report ---
  Future<Map<String, dynamic>> getConsolidatedReport({String? from, String? to}) async {
    final response = await _dio.get('/reports/consolidated', queryParameters: {
      if (from != null) 'from': from,
      if (to != null) 'to': to,
    });
    return response.data;
  }

  // --- Supplier Report ---
  Future<Map<String, dynamic>> getSupplierReport() async {
    final response = await _dio.get('/reports/suppliers');
    return response.data;
  }
}
