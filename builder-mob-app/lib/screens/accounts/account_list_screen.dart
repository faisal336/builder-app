import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../services/api_service.dart';
import '../../services/locale_service.dart';
import '../../utils/formatters.dart';

class AccountListScreen extends StatefulWidget {
  const AccountListScreen({super.key});

  @override
  State<AccountListScreen> createState() => _AccountListScreenState();
}

class _AccountListScreenState extends State<AccountListScreen> {
  final ApiService _api = ApiService();
  List<dynamic> _accounts = [];
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _loadAccounts();
  }

  Future<void> _loadAccounts() async {
    if (_loading) return;
    setState(() => _loading = true);
    try {
      final data = await _api.getAccounts();
      setState(() => _accounts = data);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString()), backgroundColor: AppTheme.dangerColor));
      }
    } finally {
      setState(() => _loading = false);
    }
  }

  void _showAddAccountDialog() {
    final locale = context.read<LocaleService>();
    final isUrdu = locale.isUrdu;
    final nameCtrl = TextEditingController();
    final balCtrl = TextEditingController(text: '0');
    String selectedType = 'cash';
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          title: Text(isUrdu ? 'نیا اکاؤنٹ' : 'New Account', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: AppTheme.primaryColor)),
          content: Form(
            key: formKey,
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(isUrdu ? 'نام *' : 'Name *', style: const TextStyle(fontSize: 11, color: AppTheme.primaryColor)),
              const SizedBox(height: 4),
              TextFormField(
                controller: nameCtrl,
                style: const TextStyle(fontSize: 13),
                decoration: InputDecoration(hintText: isUrdu ? 'اکاؤنٹ کا نام' : 'Account name', hintStyle: TextStyle(fontSize: 12, color: Colors.grey[400]),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8), border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)), isDense: true),
                validator: (v) => v == null || v.trim().isEmpty ? (isUrdu ? 'ضروری ہے' : 'Required') : null,
              ),
              const SizedBox(height: 12),
              Text(isUrdu ? 'قسم' : 'Type', style: const TextStyle(fontSize: 11, color: AppTheme.primaryColor)),
              const SizedBox(height: 4),
              DropdownButtonFormField<String>(
                value: selectedType,
                style: const TextStyle(fontSize: 13, color: AppTheme.primaryColor),
                decoration: InputDecoration(contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)), isDense: true),
                items: [
                  DropdownMenuItem(value: 'cash', child: Text(isUrdu ? 'نقد' : 'Cash', style: const TextStyle(fontSize: 13))),
                  DropdownMenuItem(value: 'bank', child: Text(isUrdu ? 'بینک' : 'Bank', style: const TextStyle(fontSize: 13))),
                ],
                onChanged: (v) => setDialogState(() => selectedType = v ?? 'cash'),
              ),
              const SizedBox(height: 12),
              Text(isUrdu ? 'ابتدائی بیلنس' : 'Opening Balance', style: const TextStyle(fontSize: 11, color: AppTheme.primaryColor)),
              const SizedBox(height: 4),
              TextFormField(
                controller: balCtrl,
                keyboardType: TextInputType.number,
                style: const TextStyle(fontSize: 13),
                decoration: InputDecoration(hintText: '0', hintStyle: TextStyle(fontSize: 12, color: Colors.grey[400]),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8), border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)), isDense: true),
              ),
            ]),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: Text(isUrdu ? 'منسوخ' : 'Cancel', style: TextStyle(fontSize: 12, color: Colors.grey[600]))),
            ElevatedButton(
              onPressed: () async {
                if (!formKey.currentState!.validate()) return;
                Navigator.pop(ctx);
                try {
                  await _api.createAccount({
                    'name': nameCtrl.text.trim(),
                    'type': selectedType,
                    'opening_balance': double.tryParse(balCtrl.text) ?? 0,
                  });
                  _loadAccounts();
                } catch (e) {
                  if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
                }
              },
              style: ElevatedButton.styleFrom(backgroundColor: AppTheme.secondaryColor, foregroundColor: Colors.white, elevation: 0,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
              child: Text(isUrdu ? 'محفوظ کریں' : 'Save', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final locale = context.watch<LocaleService>();
    final isUrdu = locale.isUrdu;

    return Scaffold(
      appBar: AppBar(
        title: Text(isUrdu ? 'اکاؤنٹس' : 'Accounts', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
        backgroundColor: AppTheme.primaryColor, foregroundColor: Colors.white, elevation: 0,
      ),
      body: _loading && _accounts.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : _accounts.isEmpty
              ? Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Icon(Icons.account_balance_wallet, size: 48, color: Colors.grey[300]),
                  const SizedBox(height: 8),
                  Text(isUrdu ? 'کوئی اکاؤنٹ نہیں' : 'No accounts found', style: TextStyle(fontSize: 13, color: Colors.grey[500])),
                ]))
              : RefreshIndicator(
                  onRefresh: _loadAccounts,
                  child: ListView.builder(padding: const EdgeInsets.all(12), itemCount: _accounts.length,
                      itemBuilder: (ctx, i) => _buildAccountCard(_accounts[i], isUrdu)),
                ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppTheme.secondaryColor, onPressed: _showAddAccountDialog,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _buildAccountCard(dynamic account, bool isUrdu) {
    final name = account['name']?.toString() ?? '-';
    final type = account['type']?.toString() ?? 'cash';
    final balance = account['balance'] ?? account['current_balance'] ?? 0;
    final isCash = type.toLowerCase() == 'cash';
    final gradient = isCash ? [AppTheme.accentColor, const Color(0xFF2ECC71)] : [AppTheme.secondaryColor, const Color(0xFF2980B9)];

    return GestureDetector(
      onTap: () => Navigator.pushNamed(context, '/accounts/detail', arguments: account),
      child: Card(
        margin: const EdgeInsets.only(bottom: 10), elevation: 0.5,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)), clipBehavior: Clip.antiAlias,
        child: Container(
          width: double.infinity, padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(gradient: LinearGradient(colors: gradient, begin: Alignment.topLeft, end: Alignment.bottomRight)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(child: Text(name, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.white))),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), borderRadius: BorderRadius.circular(4)),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  Icon(isCash ? Icons.money : Icons.account_balance, size: 12, color: Colors.white),
                  const SizedBox(width: 4),
                  Text(isCash ? (isUrdu ? 'نقد' : 'Cash') : (isUrdu ? 'بینک' : 'Bank'),
                      style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w500, color: Colors.white)),
                ]),
              ),
            ]),
            const SizedBox(height: 8),
            Text(isUrdu ? 'موجودہ بیلنس' : 'Current Balance', style: TextStyle(fontSize: 10, color: Colors.white.withOpacity(0.8))),
            const SizedBox(height: 2),
            Text(Formatters.currency(balance), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: Colors.white)),
          ]),
        ),
      ),
    );
  }
}
