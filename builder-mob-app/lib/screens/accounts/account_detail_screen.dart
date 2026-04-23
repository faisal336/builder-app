import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../services/api_service.dart';
import '../../services/locale_service.dart';
import '../../utils/formatters.dart';

class AccountDetailScreen extends StatefulWidget {
  const AccountDetailScreen({super.key});

  @override
  State<AccountDetailScreen> createState() => _AccountDetailScreenState();
}

class _AccountDetailScreenState extends State<AccountDetailScreen> {
  final ApiService _api = ApiService();

  dynamic _account;
  List<dynamic> _transactions = [];
  bool _loading = false;
  bool _initialized = false;

  DateTime? _dateFrom;
  DateTime? _dateTo;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _account = ModalRoute.of(context)?.settings.arguments;
      if (_account != null) _loadStatement();
      _initialized = true;
    }
  }

  Future<void> _loadStatement() async {
    if (_account == null) return;
    setState(() => _loading = true);
    try {
      final id = _account['id'];
      final fromStr = _dateFrom != null
          ? '${_dateFrom!.year}-${_dateFrom!.month.toString().padLeft(2, '0')}-${_dateFrom!.day.toString().padLeft(2, '0')}'
          : null;
      final toStr = _dateTo != null
          ? '${_dateTo!.year}-${_dateTo!.month.toString().padLeft(2, '0')}-${_dateTo!.day.toString().padLeft(2, '0')}'
          : null;
      final data = await _api.getAccountStatement(id, from: fromStr, to: toStr);
      setState(() => _transactions = (data['data'] as List<dynamic>?) ?? []);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString()), backgroundColor: AppTheme.dangerColor),
        );
      }
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _pickDate(bool isFrom) async {
    final locale = context.read<LocaleService>();
    final picked = await showDatePicker(
      context: context,
      initialDate: isFrom
          ? (_dateFrom ?? DateTime.now().subtract(const Duration(days: 30)))
          : (_dateTo ?? DateTime.now()),
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 1)),
      helpText: isFrom
          ? (locale.isUrdu ? 'شروع کی تاریخ' : 'From Date')
          : (locale.isUrdu ? 'آخری تاریخ' : 'To Date'),
    );
    if (picked != null) {
      setState(() {
        if (isFrom) _dateFrom = picked;
        else _dateTo = picked;
      });
      _loadStatement();
    }
  }

  String _fmtDate(DateTime? d) {
    if (d == null) return '--';
    return '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';
  }

  @override
  Widget build(BuildContext context) {
    final locale = context.watch<LocaleService>();
    final isUrdu = locale.isUrdu;

    if (_account == null) {
      return Scaffold(
        appBar: AppBar(title: Text(isUrdu ? 'اکاؤنٹ تفصیل' : 'Account Detail'), backgroundColor: AppTheme.primaryColor),
        body: const Center(child: Text('No account data')),
      );
    }

    final name = _account['name']?.toString() ?? '-';
    final type = _account['type']?.toString() ?? 'cash';
    final balance = _account['balance'] ?? _account['current_balance'] ?? 0;
    final isCash = type.toLowerCase() == 'cash';
    final gradColors = isCash
        ? [AppTheme.accentColor, const Color(0xFF2ECC71)]
        : [AppTheme.secondaryColor, const Color(0xFF2980B9)];

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: _loadStatement,
        child: CustomScrollView(
          slivers: [
            SliverAppBar(
              expandedHeight: 150,
              pinned: true,
              backgroundColor: gradColors[0],
              foregroundColor: Colors.white,
              flexibleSpace: FlexibleSpaceBar(
                background: Container(
                  decoration: BoxDecoration(gradient: LinearGradient(colors: gradColors)),
                  child: SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 56, 16, 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Row(children: [
                            Text(name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.white)),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), borderRadius: BorderRadius.circular(4)),
                              child: Text(isCash ? (isUrdu ? 'نقد' : 'Cash') : (isUrdu ? 'بینک' : 'Bank'),
                                  style: const TextStyle(fontSize: 10, color: Colors.white, fontWeight: FontWeight.w500)),
                            ),
                          ]),
                          const SizedBox(height: 4),
                          Text(isUrdu ? 'موجودہ بیلنس' : 'Current Balance',
                              style: TextStyle(fontSize: 11, color: Colors.white.withOpacity(0.8))),
                          Text(Formatters.currency(balance),
                              style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w700, color: Colors.white)),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),

            // Date filter
            SliverToBoxAdapter(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                color: Colors.grey[50],
                child: Row(children: [
                  Icon(Icons.filter_list, size: 16, color: Colors.grey[600]),
                  const SizedBox(width: 8),
                  Expanded(
                    child: GestureDetector(
                      onTap: () => _pickDate(true),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(6), border: Border.all(color: Colors.grey[300]!)),
                        child: Text(_dateFrom != null ? _fmtDate(_dateFrom) : (isUrdu ? 'شروع' : 'From'),
                            style: TextStyle(fontSize: 11, color: _dateFrom != null ? AppTheme.primaryColor : Colors.grey[500])),
                      ),
                    ),
                  ),
                  Padding(padding: const EdgeInsets.symmetric(horizontal: 6), child: Text('-', style: TextStyle(color: Colors.grey[400]))),
                  Expanded(
                    child: GestureDetector(
                      onTap: () => _pickDate(false),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(6), border: Border.all(color: Colors.grey[300]!)),
                        child: Text(_dateTo != null ? _fmtDate(_dateTo) : (isUrdu ? 'آخر' : 'To'),
                            style: TextStyle(fontSize: 11, color: _dateTo != null ? AppTheme.primaryColor : Colors.grey[500])),
                      ),
                    ),
                  ),
                  if (_dateFrom != null || _dateTo != null)
                    IconButton(
                      icon: const Icon(Icons.clear, size: 16),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                      onPressed: () {
                        setState(() { _dateFrom = null; _dateTo = null; });
                        _loadStatement();
                      },
                    ),
                ]),
              ),
            ),

            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                child: Text(isUrdu ? 'لین دین' : 'Transactions',
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppTheme.primaryColor)),
              ),
            ),

            if (_loading)
              const SliverFillRemaining(child: Center(child: CircularProgressIndicator()))
            else if (_transactions.isEmpty)
              SliverFillRemaining(
                child: Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Icon(Icons.receipt_long, size: 48, color: Colors.grey[300]),
                  const SizedBox(height: 8),
                  Text(isUrdu ? 'کوئی لین دین نہیں' : 'No transactions found', style: TextStyle(fontSize: 13, color: Colors.grey[500])),
                ])),
              )
            else
              SliverList(delegate: SliverChildBuilderDelegate(
                (ctx, i) => _buildTxRow(_transactions[i], isUrdu),
                childCount: _transactions.length,
              )),
          ],
        ),
      ),
    );
  }

  Widget _buildTxRow(dynamic tx, bool isUrdu) {
    final date = tx['date']?.toString() ?? '';
    final description = tx['description']?.toString() ?? '-';
    final txType = tx['type']?.toString() ?? '';
    final amount = tx['amount'] ?? 0;
    final runBal = tx['running_balance'] ?? tx['balance'] ?? 0;
    final isIn = txType.toLowerCase() == 'in' || txType.toLowerCase() == 'credit' || txType.toLowerCase() == 'received';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(border: Border(bottom: BorderSide(color: Colors.grey[200]!, width: 0.5))),
      child: Row(children: [
        CircleAvatar(
          radius: 14,
          backgroundColor: (isIn ? AppTheme.accentColor : AppTheme.dangerColor).withOpacity(0.1),
          child: Icon(isIn ? Icons.arrow_downward : Icons.arrow_upward, size: 14, color: isIn ? AppTheme.accentColor : AppTheme.dangerColor),
        ),
        const SizedBox(width: 10),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(description, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppTheme.primaryColor), maxLines: 1, overflow: TextOverflow.ellipsis),
          const SizedBox(height: 2),
          Row(children: [
            Text(date, style: TextStyle(fontSize: 10, color: Colors.grey[500])),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
              decoration: BoxDecoration(color: (isIn ? AppTheme.accentColor : AppTheme.dangerColor).withOpacity(0.1), borderRadius: BorderRadius.circular(3)),
              child: Text(isIn ? (isUrdu ? 'جمع' : 'In') : (isUrdu ? 'خرچ' : 'Out'),
                  style: TextStyle(fontSize: 9, fontWeight: FontWeight.w600, color: isIn ? AppTheme.accentColor : AppTheme.dangerColor)),
            ),
          ]),
        ])),
        Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Text('${isIn ? '+' : '-'} ${Formatters.currency(amount)}',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: isIn ? AppTheme.accentColor : AppTheme.dangerColor)),
          const SizedBox(height: 2),
          Text(Formatters.currency(runBal), style: TextStyle(fontSize: 10, color: Colors.grey[500])),
        ]),
      ]),
    );
  }
}
