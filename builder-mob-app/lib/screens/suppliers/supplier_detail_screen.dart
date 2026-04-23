import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../services/api_service.dart';
import '../../services/locale_service.dart';
import '../../utils/formatters.dart';
import '../../widgets/connectivity_banner.dart';

class SupplierDetailScreen extends StatefulWidget {
  const SupplierDetailScreen({super.key});

  @override
  State<SupplierDetailScreen> createState() => _SupplierDetailScreenState();
}

class _SupplierDetailScreenState extends State<SupplierDetailScreen> {
  final ApiService _api = ApiService();
  Map<String, dynamic>? _supplier;
  List<dynamic> _ledger = [];
  bool _isLoading = true;
  bool _ledgerLoading = true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_supplier == null) {
      final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
      if (args != null) {
        _supplier = Map<String, dynamic>.from(args);
        _loadDetail(args['id']);
      }
    }
  }

  Future<void> _loadDetail(int id) async {
    try {
      final data = await _api.getSupplierDetail(id);
      setState(() {
        _supplier = data['data'] ?? data;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
    _loadLedger(id);
  }

  Future<void> _loadLedger(int id) async {
    setState(() => _ledgerLoading = true);
    try {
      final data = await _api.getSupplierLedger(id);
      setState(() {
        _ledger = data['data'] ?? [];
        _ledgerLoading = false;
      });
    } catch (e) {
      setState(() => _ledgerLoading = false);
    }
  }

  double _parseDouble(dynamic value) {
    if (value == null) return 0;
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString()) ?? 0;
  }

  @override
  Widget build(BuildContext context) {
    final locale = context.watch<LocaleService>();
    final name = locale.tr(_supplier?['name'], _supplier?['name_ur']);
    final balance = _parseDouble(_supplier?['balance']);
    final totalPurchases = _parseDouble(_supplier?['total_purchases']);
    final totalPayments = _parseDouble(_supplier?['total_payments']);

    return Scaffold(
      appBar: AppBar(
        title: Text(locale.isUrdu ? 'سپلائر تفصیل' : 'Supplier Detail'),
      ),
      body: Column(
        children: [
          const ConnectivityBanner(),
          Expanded(
            child: _isLoading && _supplier == null
                ? const Center(child: CircularProgressIndicator())
                : RefreshIndicator(
                    onRefresh: () async {
                      if (_supplier?['id'] != null) {
                        await _loadDetail(_supplier!['id']);
                      }
                    },
                    child: ListView(
                      padding: const EdgeInsets.all(12),
                      children: [
                        // Gradient Header Card
                        _buildHeaderCard(name, locale),
                        const SizedBox(height: 12),

                        // Balance Summary Card
                        _buildBalanceCard(totalPurchases, totalPayments, balance, locale),
                        const SizedBox(height: 16),

                        // Quick Actions
                        _buildQuickActions(locale),
                        const SizedBox(height: 16),

                        // Ledger Section
                        _buildLedgerSection(locale),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderCard(String name, LocaleService locale) {
    final phone = _supplier?['phone'] ?? '';
    final business = _supplier?['business_name'] ?? '';
    final city = _supplier?['city'] ?? '';
    final balance = _parseDouble(_supplier?['balance']);
    final balanceColor = balance > 0 ? AppTheme.dangerColor : balance < 0 ? AppTheme.accentColor : Colors.white70;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppTheme.primaryColor, AppTheme.secondaryColor],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: Colors.white.withOpacity(0.2),
                child: Text(
                  name.isNotEmpty ? name[0].toUpperCase() : 'S',
                  style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    if (business.isNotEmpty)
                      Text(
                        business,
                        style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 12),
                      ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              if (phone.isNotEmpty) ...[
                Icon(Icons.phone, size: 14, color: Colors.white.withOpacity(0.8)),
                const SizedBox(width: 4),
                Text(phone, style: TextStyle(color: Colors.white.withOpacity(0.9), fontSize: 12)),
                const SizedBox(width: 16),
              ],
              if (city.isNotEmpty) ...[
                Icon(Icons.location_on, size: 14, color: Colors.white.withOpacity(0.8)),
                const SizedBox(width: 4),
                Text(city, style: TextStyle(color: Colors.white.withOpacity(0.9), fontSize: 12)),
              ],
            ],
          ),
          const Divider(color: Colors.white24, height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                locale.isUrdu ? 'بقایا رقم' : 'Balance',
                style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 12),
              ),
              Text(
                Formatters.currency(balance.abs()),
                style: TextStyle(color: balanceColor, fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBalanceCard(double totalPurchases, double totalPayments, double balance, LocaleService locale) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              locale.isUrdu ? 'مالی خلاصہ' : 'Financial Summary',
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
            ),
            const SizedBox(height: 12),
            _summaryRow(
              locale.isUrdu ? 'کل خریداری' : 'Total Purchases',
              Formatters.currency(totalPurchases),
              AppTheme.secondaryColor,
            ),
            const Divider(height: 16),
            _summaryRow(
              locale.isUrdu ? 'کل ادائیگی' : 'Total Payments',
              Formatters.currency(totalPayments),
              AppTheme.accentColor,
            ),
            const Divider(height: 16),
            _summaryRow(
              locale.isUrdu ? 'بقایا رقم' : 'Outstanding Balance',
              Formatters.currency(balance.abs()),
              balance > 0 ? AppTheme.dangerColor : balance < 0 ? AppTheme.accentColor : Colors.grey,
              isBold: true,
            ),
          ],
        ),
      ),
    );
  }

  Widget _summaryRow(String label, String value, Color color, {bool isBold = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(fontSize: 12, color: Colors.grey.shade700)),
        Text(
          value,
          style: TextStyle(
            fontSize: isBold ? 15 : 13,
            fontWeight: isBold ? FontWeight.bold : FontWeight.w500,
            color: color,
          ),
        ),
      ],
    );
  }

  Widget _buildQuickActions(LocaleService locale) {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: () {
              Navigator.pushNamed(context, '/daily-expenses');
            },
            icon: const Icon(Icons.receipt_long, size: 18),
            label: Text(
              locale.isUrdu ? 'اخراجات' : 'Daily Expenses',
              style: const TextStyle(fontSize: 12),
            ),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppTheme.secondaryColor,
              side: const BorderSide(color: AppTheme.secondaryColor),
              padding: const EdgeInsets.symmetric(vertical: 10),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: OutlinedButton.icon(
            onPressed: () {
              Navigator.pushNamed(context, '/payments/supplier', arguments: {
                'supplier_id': _supplier?['id'],
                'supplier_name': _supplier?['name'],
              });
            },
            icon: const Icon(Icons.payments, size: 18),
            label: Text(
              locale.isUrdu ? 'ادائیگی' : 'Make Payment',
              style: const TextStyle(fontSize: 12),
            ),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppTheme.accentColor,
              side: const BorderSide(color: AppTheme.accentColor),
              padding: const EdgeInsets.symmetric(vertical: 10),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLedgerSection(LocaleService locale) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          locale.isUrdu ? 'لیجر' : 'Ledger',
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
        ),
        const SizedBox(height: 8),
        if (_ledgerLoading)
          const Center(child: Padding(padding: EdgeInsets.all(20), child: CircularProgressIndicator()))
        else if (_ledger.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Center(
                child: Text(
                  locale.isUrdu ? 'کوئی لین دین نہیں' : 'No transactions found',
                  style: TextStyle(color: Colors.grey.shade500, fontSize: 13),
                ),
              ),
            ),
          )
        else
          Card(
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                // Header
                Container(
                  color: AppTheme.primaryColor.withOpacity(0.05),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 65,
                        child: Text(
                          locale.isUrdu ? 'تاریخ' : 'Date',
                          style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: Colors.grey.shade700),
                        ),
                      ),
                      Expanded(
                        child: Text(
                          locale.isUrdu ? 'تفصیل' : 'Description',
                          style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: Colors.grey.shade700),
                        ),
                      ),
                      SizedBox(
                        width: 65,
                        child: Text(
                          locale.isUrdu ? 'ڈیبٹ' : 'Debit',
                          style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: Colors.grey.shade700),
                          textAlign: TextAlign.right,
                        ),
                      ),
                      SizedBox(
                        width: 65,
                        child: Text(
                          locale.isUrdu ? 'کریڈٹ' : 'Credit',
                          style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: Colors.grey.shade700),
                          textAlign: TextAlign.right,
                        ),
                      ),
                      SizedBox(
                        width: 70,
                        child: Text(
                          locale.isUrdu ? 'بیلنس' : 'Balance',
                          style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: Colors.grey.shade700),
                          textAlign: TextAlign.right,
                        ),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1),
                // Rows
                ...List.generate(_ledger.length, (i) {
                  final entry = _ledger[i] as Map<String, dynamic>;
                  final debit = _parseDouble(entry['debit']);
                  final credit = _parseDouble(entry['credit']);
                  final bal = _parseDouble(entry['balance']);
                  final isEven = i % 2 == 0;

                  return Container(
                    color: isEven ? Colors.white : Colors.grey.shade50,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 65,
                          child: Text(
                            Formatters.dateShort(entry['date']?.toString()),
                            style: TextStyle(fontSize: 10, color: Colors.grey.shade700),
                          ),
                        ),
                        Expanded(
                          child: Text(
                            entry['description'] ?? '-',
                            style: const TextStyle(fontSize: 10),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        SizedBox(
                          width: 65,
                          child: Text(
                            debit > 0 ? Formatters.number(debit) : '-',
                            style: TextStyle(fontSize: 10, color: debit > 0 ? AppTheme.dangerColor : Colors.grey.shade400),
                            textAlign: TextAlign.right,
                          ),
                        ),
                        SizedBox(
                          width: 65,
                          child: Text(
                            credit > 0 ? Formatters.number(credit) : '-',
                            style: TextStyle(fontSize: 10, color: credit > 0 ? AppTheme.accentColor : Colors.grey.shade400),
                            textAlign: TextAlign.right,
                          ),
                        ),
                        SizedBox(
                          width: 70,
                          child: Text(
                            Formatters.number(bal.abs()),
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w500,
                              color: bal > 0 ? AppTheme.dangerColor : bal < 0 ? AppTheme.accentColor : Colors.grey.shade700,
                            ),
                            textAlign: TextAlign.right,
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ],
            ),
          ),
      ],
    );
  }
}
