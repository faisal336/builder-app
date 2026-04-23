import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../services/api_service.dart';
import '../../services/locale_service.dart';
import '../../utils/formatters.dart';

class PaymentListScreen extends StatefulWidget {
  const PaymentListScreen({super.key});

  @override
  State<PaymentListScreen> createState() => _PaymentListScreenState();
}

class _PaymentListScreenState extends State<PaymentListScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final ApiService _api = ApiService();

  List<dynamic> _clientPayments = [];
  List<dynamic> _supplierPayments = [];
  List<dynamic> _laborPayments = [];
  bool _loadingClient = false;
  bool _loadingSupplier = false;
  bool _loadingLabor = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) _loadTabData(_tabController.index);
    });
    _loadTabData(0);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadTabData(int index) async {
    switch (index) {
      case 0: await _loadClientPayments(); break;
      case 1: await _loadSupplierPayments(); break;
      case 2: await _loadLaborPayments(); break;
    }
  }

  Future<void> _loadClientPayments() async {
    if (_loadingClient) return;
    setState(() => _loadingClient = true);
    try {
      final data = await _api.getClientPayments();
      setState(() => _clientPayments = (data['data'] as List<dynamic>?) ?? []);
    } catch (e) { _showError(e.toString()); }
    finally { setState(() => _loadingClient = false); }
  }

  Future<void> _loadSupplierPayments() async {
    if (_loadingSupplier) return;
    setState(() => _loadingSupplier = true);
    try {
      final data = await _api.getSupplierPayments();
      setState(() => _supplierPayments = (data['data'] as List<dynamic>?) ?? []);
    } catch (e) { _showError(e.toString()); }
    finally { setState(() => _loadingSupplier = false); }
  }

  Future<void> _loadLaborPayments() async {
    if (_loadingLabor) return;
    setState(() => _loadingLabor = true);
    try {
      final data = await _api.getLaborPayments();
      setState(() => _laborPayments = (data['data'] as List<dynamic>?) ?? []);
    } catch (e) { _showError(e.toString()); }
    finally { setState(() => _loadingLabor = false); }
  }

  void _showError(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg), backgroundColor: AppTheme.dangerColor));
  }

  void _showCreatePaymentSheet() {
    final locale = context.read<LocaleService>();
    final isUrdu = locale.isUrdu;
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(16),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(isUrdu ? 'ادائیگی کی قسم منتخب کریں' : 'Select Payment Type',
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: AppTheme.primaryColor)),
          const SizedBox(height: 12),
          _payTypeOption(Icons.person, isUrdu ? 'کلائنٹ ادائیگی' : 'Client Payment', AppTheme.secondaryColor, () {
            Navigator.pop(ctx); Navigator.pushNamed(context, '/payments/form', arguments: 'client');
          }),
          _payTypeOption(Icons.store, isUrdu ? 'سپلائر ادائیگی' : 'Supplier Payment', AppTheme.warningColor, () {
            Navigator.pop(ctx); Navigator.pushNamed(context, '/payments/form', arguments: 'supplier');
          }),
          _payTypeOption(Icons.engineering, isUrdu ? 'مزدور ادائیگی' : 'Labor Payment', AppTheme.accentColor, () {
            Navigator.pop(ctx); Navigator.pushNamed(context, '/payments/form', arguments: 'labor');
          }),
          const SizedBox(height: 8),
        ]),
      ),
    );
  }

  Widget _payTypeOption(IconData icon, String label, Color color, VoidCallback onTap) {
    return ListTile(
      dense: true, contentPadding: const EdgeInsets.symmetric(horizontal: 4),
      leading: CircleAvatar(radius: 18, backgroundColor: color.withOpacity(0.1), child: Icon(icon, size: 18, color: color)),
      title: Text(label, style: const TextStyle(fontSize: 13)),
      trailing: const Icon(Icons.chevron_right, size: 18), onTap: onTap,
    );
  }

  @override
  Widget build(BuildContext context) {
    final locale = context.watch<LocaleService>();
    final isUrdu = locale.isUrdu;

    return Scaffold(
      appBar: AppBar(
        title: Text(isUrdu ? 'ادائیگیاں' : 'Payments', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
        backgroundColor: AppTheme.primaryColor, foregroundColor: Colors.white, elevation: 0,
        bottom: TabBar(
          controller: _tabController, indicatorColor: Colors.white, indicatorWeight: 2.5,
          labelStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600), unselectedLabelStyle: const TextStyle(fontSize: 12),
          labelColor: Colors.white, unselectedLabelColor: Colors.white70,
          tabs: [Tab(text: isUrdu ? 'کلائنٹ' : 'Client'), Tab(text: isUrdu ? 'سپلائر' : 'Supplier'), Tab(text: isUrdu ? 'مزدور' : 'Labor')],
        ),
      ),
      body: TabBarView(controller: _tabController, children: [
        _buildPaymentTab(_clientPayments, _loadingClient, _loadClientPayments, isUrdu),
        _buildPaymentTab(_supplierPayments, _loadingSupplier, _loadSupplierPayments, isUrdu),
        _buildPaymentTab(_laborPayments, _loadingLabor, _loadLaborPayments, isUrdu),
      ]),
      floatingActionButton: FloatingActionButton(backgroundColor: AppTheme.secondaryColor, onPressed: _showCreatePaymentSheet, child: const Icon(Icons.add, color: Colors.white)),
    );
  }

  Widget _buildPaymentTab(List<dynamic> payments, bool loading, Future<void> Function() onRefresh, bool isUrdu) {
    if (loading && payments.isEmpty) return const Center(child: CircularProgressIndicator());
    if (payments.isEmpty) return Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
      Icon(Icons.payment, size: 48, color: Colors.grey[300]), const SizedBox(height: 8),
      Text(isUrdu ? 'کوئی ادائیگی نہیں' : 'No payments found', style: TextStyle(fontSize: 13, color: Colors.grey[500])),
    ]));
    return RefreshIndicator(onRefresh: onRefresh, child: ListView.builder(
      padding: const EdgeInsets.all(12), itemCount: payments.length,
      itemBuilder: (ctx, i) => _buildPaymentCard(payments[i], isUrdu),
    ));
  }

  Widget _buildPaymentCard(dynamic payment, bool isUrdu) {
    final name = payment['name'] ?? payment['payer_name'] ?? payment['payee_name'] ?? '-';
    final amount = payment['amount'] ?? 0;
    final date = payment['date'] ?? payment['payment_date'] ?? '';
    final payType = payment['payment_type']?.toString().toLowerCase() ?? 'cash';
    final accountName = payment['account_name'] ?? '-';
    final isCash = payType == 'cash';

    return Card(
      margin: const EdgeInsets.only(bottom: 8), elevation: 0.5,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: Padding(padding: const EdgeInsets.all(12), child: Row(children: [
        CircleAvatar(radius: 18,
          backgroundColor: (isCash ? AppTheme.accentColor : AppTheme.secondaryColor).withOpacity(0.1),
          child: Icon(isCash ? Icons.money : Icons.account_balance, size: 16, color: isCash ? AppTheme.accentColor : AppTheme.secondaryColor)),
        const SizedBox(width: 10),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(name.toString(), style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppTheme.primaryColor), maxLines: 1, overflow: TextOverflow.ellipsis),
          const SizedBox(height: 2),
          Row(children: [
            Text(date.toString(), style: TextStyle(fontSize: 11, color: Colors.grey[600])),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
              decoration: BoxDecoration(color: (isCash ? AppTheme.accentColor : AppTheme.secondaryColor).withOpacity(0.1), borderRadius: BorderRadius.circular(4)),
              child: Text(isCash ? (isUrdu ? 'نقد' : 'Cash') : (isUrdu ? 'بینک' : 'Bank'),
                  style: TextStyle(fontSize: 10, color: isCash ? AppTheme.accentColor : AppTheme.secondaryColor, fontWeight: FontWeight.w500)),
            ),
            const SizedBox(width: 6),
            Flexible(child: Text(accountName.toString(), style: TextStyle(fontSize: 10, color: Colors.grey[500]), overflow: TextOverflow.ellipsis)),
          ]),
        ])),
        Text(Formatters.currency(amount), style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppTheme.primaryColor)),
      ])),
    );
  }
}
