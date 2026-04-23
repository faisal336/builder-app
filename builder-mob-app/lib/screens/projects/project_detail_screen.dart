import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../services/api_service.dart';
import '../../services/locale_service.dart';
import '../../utils/formatters.dart';
import '../../widgets/connectivity_banner.dart';

class ProjectDetailScreen extends StatefulWidget {
  const ProjectDetailScreen({super.key});

  @override
  State<ProjectDetailScreen> createState() => _ProjectDetailScreenState();
}

class _ProjectDetailScreenState extends State<ProjectDetailScreen> {
  final ApiService _api = ApiService();
  Map<String, dynamic>? _detail;
  bool _isLoading = true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_detail == null) {
      final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
      if (args != null) {
        _loadDetail(args['id']);
      }
    }
  }

  Future<void> _loadDetail(int id) async {
    setState(() => _isLoading = true);
    try {
      final data = await _api.getProjectDetail(id);
      setState(() {
        _detail = data['data'] ?? data;
        _isLoading = false;
      });
    } catch (e) {
      final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
      setState(() {
        _detail = args;
        _isLoading = false;
      });
    }
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'in_progress':
        return AppTheme.accentColor;
      case 'completed':
        return AppTheme.secondaryColor;
      case 'on_hold':
        return AppTheme.warningColor;
      case 'pending':
        return Colors.grey;
      case 'cancelled':
        return AppTheme.dangerColor;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final locale = context.watch<LocaleService>();
    final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>? ?? {};
    final projectName = locale.tr(
      _detail?['name'] ?? args['name'],
      _detail?['name_ur'] ?? args['name_ur'],
    );
    final status = _detail?['status'] ?? args['status'] ?? 'pending';

    return Scaffold(
      appBar: AppBar(
        title: Text(locale.isUrdu ? 'پروجیکٹ تفصیلات' : 'Project Detail'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: () => _loadDetail(_detail?['id'] ?? args['id']),
              child: ListView(
                padding: const EdgeInsets.all(12),
                children: [
                  const ConnectivityBanner(),
                  // Gradient header
                  _buildHeaderCard(projectName, status, locale),
                  const SizedBox(height: 12),
                  // Financial P&L card
                  _buildFinancialCard(locale),
                  const SizedBox(height: 12),
                  // Info card
                  _buildInfoCard(locale),
                  const SizedBox(height: 12),
                  // Quick actions
                  _buildQuickActions(locale),
                ],
              ),
            ),
    );
  }

  Widget _buildHeaderCard(String name, String status, LocaleService locale) {
    final statusColor = _statusColor(status);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        gradient: const LinearGradient(
          colors: [AppTheme.primaryColor, AppTheme.secondaryColor],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  status.replaceAll('_', ' ').toUpperCase(),
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: statusColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          if (_detail?['client'] != null)
            Row(
              children: [
                const Icon(Icons.person, size: 14, color: Colors.white70),
                const SizedBox(width: 4),
                Text(
                  locale.tr(_detail!['client']['name'], _detail!['client']['name_ur']),
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ],
            ),
          if (_detail?['location'] != null && (_detail!['location'] as String).isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Row(
                children: [
                  const Icon(Icons.location_on, size: 14, color: Colors.white70),
                  const SizedBox(width: 4),
                  Text(
                    _detail!['location'],
                    style: const TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildFinancialCard(LocaleService locale) {
    final budget = _toDouble(_detail?['budget']);
    final income = _toDouble(_detail?['total_income'] ?? _detail?['income']);
    final expenses = _toDouble(_detail?['total_expenses'] ?? _detail?['expenses']);
    final profit = income - expenses;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.account_balance_wallet, size: 16, color: AppTheme.primaryColor),
                const SizedBox(width: 6),
                Text(
                  locale.isUrdu ? 'مالی خلاصہ' : 'Financial Summary',
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppTheme.primaryColor),
                ),
              ],
            ),
            const Divider(height: 16),
            _financialRow(
              locale.isUrdu ? 'بجٹ' : 'Budget',
              Formatters.currency(budget),
              AppTheme.primaryColor,
            ),
            const SizedBox(height: 8),
            _financialRow(
              locale.isUrdu ? 'آمدنی' : 'Income',
              Formatters.currency(income),
              AppTheme.accentColor,
            ),
            const SizedBox(height: 8),
            _financialRow(
              locale.isUrdu ? 'اخراجات' : 'Expenses',
              Formatters.currency(expenses),
              AppTheme.dangerColor,
            ),
            const Divider(height: 16),
            _financialRow(
              locale.isUrdu ? 'نفع / نقصان' : 'Profit / Loss',
              Formatters.currency(profit),
              profit >= 0 ? AppTheme.accentColor : AppTheme.dangerColor,
              isBold: true,
            ),
          ],
        ),
      ),
    );
  }

  Widget _financialRow(String label, String value, Color valueColor, {bool isBold = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(fontSize: 12, color: Colors.grey.shade700)),
        Text(
          value,
          style: TextStyle(
            fontSize: 13,
            fontWeight: isBold ? FontWeight.w700 : FontWeight.w600,
            color: valueColor,
          ),
        ),
      ],
    );
  }

  Widget _buildInfoCard(LocaleService locale) {
    final clientName = _detail?['client'] != null
        ? locale.tr(_detail!['client']['name'], _detail!['client']['name_ur'])
        : '-';
    final location = _detail?['location'] ?? '-';
    final startDate = Formatters.date(_detail?['start_date']?.toString());
    final status = _detail?['status'] ?? 'pending';
    final statusColor = _statusColor(status);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            _infoRow(Icons.person_outline, locale.isUrdu ? 'کلائنٹ' : 'Client', clientName),
            const Divider(height: 16),
            _infoRow(Icons.location_on_outlined, locale.isUrdu ? 'مقام' : 'Location', location),
            const Divider(height: 16),
            _infoRow(Icons.calendar_today, locale.isUrdu ? 'شروع' : 'Start Date', startDate),
            const Divider(height: 16),
            Row(
              children: [
                Icon(Icons.flag_outlined, size: 16, color: Colors.grey.shade500),
                const SizedBox(width: 8),
                SizedBox(
                  width: 80,
                  child: Text(
                    locale.isUrdu ? 'حیثیت' : 'Status',
                    style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    status.replaceAll('_', ' '),
                    style: TextStyle(fontSize: 11, color: statusColor, fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 16, color: Colors.grey.shade500),
        const SizedBox(width: 8),
        SizedBox(
          width: 80,
          child: Text(label, style: TextStyle(fontSize: 11, color: Colors.grey.shade600)),
        ),
        Expanded(
          child: Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
        ),
      ],
    );
  }

  Widget _buildQuickActions(LocaleService locale) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.bolt, size: 16, color: AppTheme.primaryColor),
                const SizedBox(width: 6),
                Text(
                  locale.isUrdu ? 'فوری اقدامات' : 'Quick Actions',
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppTheme.primaryColor),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _actionButton(
                    icon: Icons.add_shopping_cart,
                    label: locale.isUrdu ? 'خرچہ شامل کریں' : 'Add Expense',
                    color: AppTheme.dangerColor,
                    onTap: () {
                      Navigator.pushNamed(context, '/expenses/form');
                    },
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _actionButton(
                    icon: Icons.note_add,
                    label: locale.isUrdu ? 'سائٹ لاگ' : 'Add Site Log',
                    color: AppTheme.secondaryColor,
                    onTap: () {
                      Navigator.pushNamed(context, '/site-logs/form');
                    },
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _actionButton(
                    icon: Icons.bar_chart,
                    label: locale.isUrdu ? 'رپورٹس' : 'View Reports',
                    color: AppTheme.accentColor,
                    onTap: () {
                      Navigator.pushNamed(context, '/reports');
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _actionButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          children: [
            Icon(icon, size: 22, color: color),
            const SizedBox(height: 4),
            Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 10, color: color, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }

  double _toDouble(dynamic value) {
    if (value == null) return 0;
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0;
    return 0;
  }
}
