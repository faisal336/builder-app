import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../providers/app_provider.dart';
import '../../services/api_service.dart';
import '../../services/locale_service.dart';
import '../../utils/formatters.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  final ApiService _api = ApiService();

  @override
  Widget build(BuildContext context) {
    final locale = context.watch<LocaleService>();
    final projects = context.watch<AppProvider>().projects;

    return Scaffold(
      appBar: AppBar(title: Text(locale.isUrdu ? 'رپورٹس' : 'Reports')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _reportCard(
            icon: Icons.people,
            title: locale.isUrdu ? 'مزدور رپورٹ' : 'Labor Report',
            subtitle: locale.isUrdu ? 'حاضری، اجرت، پیشگی، بقایا' : 'Attendance, wages, advances, balance',
            color: Colors.blue,
            onTap: () => _showLaborReport(locale),
          ),
          _reportCard(
            icon: Icons.receipt_long,
            title: locale.isUrdu ? 'اخراجات رپورٹ' : 'Expense Report',
            subtitle: locale.isUrdu ? 'زمرہ وار، پروجیکٹ وار' : 'Category-wise, project-wise totals',
            color: Colors.orange,
            onTap: () => _showExpenseReport(locale),
          ),
          _reportCard(
            icon: Icons.account_balance_wallet,
            title: locale.isUrdu ? 'پروجیکٹ مالیات' : 'Project Financial',
            subtitle: locale.isUrdu ? 'تخمینی بمقابلہ اصل، نفع/نقصان' : 'Estimated vs actual, profit/loss',
            color: Colors.green,
            onTap: () => _showProjectReport(locale, projects),
          ),
          _reportCard(
            icon: Icons.swap_vert,
            title: locale.isUrdu ? 'کیش فلو' : 'Cash Flow',
            subtitle: locale.isUrdu ? 'آمدنی بمقابلہ اخراجات' : 'Incoming vs outgoing',
            color: Colors.purple,
            onTap: () => _showCashFlowReport(locale),
          ),
          _reportCard(
            icon: Icons.local_shipping,
            title: locale.isUrdu ? 'سپلائر ادھار' : 'Supplier Udhaar',
            subtitle: locale.isUrdu ? 'تمام سپلائرز کا بقایا' : 'All suppliers outstanding balance',
            color: Colors.red,
            onTap: () => _showSupplierReport(locale),
          ),

          const Divider(height: 32),

          // PDF Downloads section
          Text(
            locale.isUrdu ? 'پی ڈی ایف ڈاؤنلوڈ' : 'PDF Downloads',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            locale.isUrdu ? 'ویب سے پی ڈی ایف رپورٹس ڈاؤنلوڈ کریں' : 'Download PDF reports from the web dashboard',
            style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
          ),
        ],
      ),
    );
  }

  Widget _reportCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color.withOpacity(0.1),
          child: Icon(icon, color: color),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(subtitle, style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: onTap,
      ),
    );
  }

  void _showLaborReport(LocaleService locale) async {
    _showLoadingDialog();
    try {
      final data = await _api.getLaborReport(Formatters.currentMonth());
      if (mounted) Navigator.pop(context); // dismiss loading
      if (mounted) {
        _showReportDialog(
          title: locale.isUrdu ? 'مزدور رپورٹ' : 'Labor Report — ${Formatters.currentMonth()}',
          child: _buildLaborReportContent(data, locale),
        );
      }
    } catch (e) {
      if (mounted) Navigator.pop(context);
      _showError(e.toString());
    }
  }

  Widget _buildLaborReportContent(Map<String, dynamic> data, LocaleService locale) {
    final laborList = data['labor'] as List? ?? [];
    final totals = data['totals'] ?? {};

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Totals
        _summaryRow(locale.isUrdu ? 'کل کمائی' : 'Total Earned', Formatters.currency(totals['total_earned'])),
        _summaryRow(locale.isUrdu ? 'کل ادائیگی' : 'Total Paid', Formatters.currency(totals['total_paid'])),
        _summaryRow(locale.isUrdu ? 'کل بقایا' : 'Total Balance', Formatters.currency(totals['total_balance']), bold: true),
        const Divider(),
        // List
        ...laborList.map((l) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(
            children: [
              Expanded(child: Text(l['name'] ?? '', style: const TextStyle(fontSize: 13))),
              Text('P:${l['present_days']} A:${l['absent_days']}', style: TextStyle(fontSize: 11, color: Colors.grey.shade600)),
              const SizedBox(width: 8),
              Text(Formatters.currency(l['balance']), style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: (l['balance'] ?? 0) > 0 ? AppTheme.dangerColor : AppTheme.accentColor)),
            ],
          ),
        )),
      ],
    );
  }

  void _showExpenseReport(LocaleService locale) async {
    _showLoadingDialog();
    try {
      final data = await _api.getExpenseReport(Formatters.monthStart(), Formatters.today());
      if (mounted) Navigator.pop(context);
      if (mounted) {
        _showReportDialog(
          title: locale.isUrdu ? 'اخراجات رپورٹ' : 'Expense Report',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _summaryRow(locale.isUrdu ? 'اخراجات' : 'Expenses', Formatters.currency(data['expenses_total'])),
              _summaryRow(locale.isUrdu ? 'خریداری' : 'Purchases', Formatters.currency(data['purchases_total'])),
              _summaryRow(locale.isUrdu ? 'کل' : 'Grand Total', Formatters.currency(data['grand_total']), bold: true),
            ],
          ),
        );
      }
    } catch (e) {
      if (mounted) Navigator.pop(context);
      _showError(e.toString());
    }
  }

  void _showProjectReport(LocaleService locale, List<dynamic> projects) {
    if (projects.isEmpty) {
      _showError('No projects available');
      return;
    }
    // Show project picker then report
    showDialog(
      context: context,
      builder: (_) => SimpleDialog(
        title: Text(locale.isUrdu ? 'پروجیکٹ منتخب کریں' : 'Select Project'),
        children: projects.map((p) => SimpleDialogOption(
          child: Text(p['name'] ?? ''),
          onPressed: () {
            Navigator.pop(context);
            _loadProjectFinancial(p['id'], locale);
          },
        )).toList(),
      ),
    );
  }

  void _loadProjectFinancial(int projectId, LocaleService locale) async {
    _showLoadingDialog();
    try {
      final data = await _api.getProjectFinancial(projectId);
      if (mounted) Navigator.pop(context);
      if (mounted) {
        _showReportDialog(
          title: data['project']?['name'] ?? 'Project',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _summaryRow(locale.isUrdu ? 'تخمینی' : 'Estimated', Formatters.currency(data['estimated_cost'])),
              _summaryRow(locale.isUrdu ? 'اصل' : 'Actual', Formatters.currency(data['actual_cost']?['total'])),
              _summaryRow(locale.isUrdu ? 'وصول' : 'Received', Formatters.currency(data['client_payments_received'])),
              const Divider(),
              _summaryRow(
                (data['profit_loss'] ?? 0) >= 0 ? (locale.isUrdu ? 'نفع' : 'Profit') : (locale.isUrdu ? 'نقصان' : 'Loss'),
                Formatters.currency((data['profit_loss'] as num?)?.abs()),
                bold: true,
              ),
            ],
          ),
        );
      }
    } catch (e) {
      if (mounted) Navigator.pop(context);
      _showError(e.toString());
    }
  }

  void _showCashFlowReport(LocaleService locale) async {
    _showLoadingDialog();
    try {
      final data = await _api.getCashFlow(Formatters.monthStart(), Formatters.today());
      if (mounted) Navigator.pop(context);
      if (mounted) {
        _showReportDialog(
          title: locale.isUrdu ? 'کیش فلو' : 'Cash Flow',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _summaryRow(locale.isUrdu ? 'آمدنی' : 'Incoming', Formatters.currency(data['incoming']?['total']), color: AppTheme.accentColor),
              _summaryRow(locale.isUrdu ? 'اخراجات' : 'Outgoing', Formatters.currency(data['outgoing']?['total']), color: AppTheme.dangerColor),
              const Divider(),
              _summaryRow(locale.isUrdu ? 'خالص' : 'Net', Formatters.currency(data['net_cash_flow']), bold: true),
            ],
          ),
        );
      }
    } catch (e) {
      if (mounted) Navigator.pop(context);
      _showError(e.toString());
    }
  }

  void _showSupplierReport(LocaleService locale) async {
    _showLoadingDialog();
    try {
      final response = await _api.dio.get('/reports/suppliers');
      final data = response.data;
      if (mounted) Navigator.pop(context);
      if (mounted) {
        final suppliers = data['suppliers'] as List? ?? [];
        _showReportDialog(
          title: locale.isUrdu ? 'سپلائر ادھار' : 'Supplier Udhaar',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _summaryRow(locale.isUrdu ? 'کل ادھار' : 'Total Udhaar', Formatters.currency(data['totals']?['total_balance']), bold: true, color: AppTheme.dangerColor),
              const Divider(),
              ...suppliers.map((s) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: Row(
                  children: [
                    Expanded(child: Text(s['name'] ?? '', style: const TextStyle(fontSize: 13))),
                    Text(Formatters.currency(s['balance']), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppTheme.dangerColor)),
                  ],
                ),
              )),
            ],
          ),
        );
      }
    } catch (e) {
      if (mounted) Navigator.pop(context);
      _showError(e.toString());
    }
  }

  Widget _summaryRow(String label, String value, {bool bold = false, Color? color}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(fontSize: 14, fontWeight: bold ? FontWeight.bold : FontWeight.normal)),
          Text(value, style: TextStyle(fontSize: 14, fontWeight: bold ? FontWeight.bold : FontWeight.w600, color: color)),
        ],
      ),
    );
  }

  void _showLoadingDialog() {
    showDialog(context: context, barrierDismissible: false, builder: (_) => const Center(child: CircularProgressIndicator()));
  }

  void _showReportDialog({required String title, required Widget child}) {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              ConstrainedBox(
                constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.6),
                child: SingleChildScrollView(child: child),
              ),
              const SizedBox(height: 16),
              Align(alignment: Alignment.centerRight, child: TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close'))),
            ],
          ),
        ),
      ),
    );
  }

  void _showError(String msg) {
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $msg'), backgroundColor: AppTheme.dangerColor));
  }
}
