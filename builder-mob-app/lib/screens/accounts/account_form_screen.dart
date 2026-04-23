import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../services/api_service.dart';
import '../../services/locale_service.dart';

class AccountFormScreen extends StatefulWidget {
  const AccountFormScreen({super.key});

  @override
  State<AccountFormScreen> createState() => _AccountFormScreenState();
}

class _AccountFormScreenState extends State<AccountFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final ApiService _api = ApiService();
  final _nameController = TextEditingController();
  final _balanceController = TextEditingController(text: '0');
  String _accountType = 'cash';
  bool _saving = false;

  @override
  void dispose() {
    _nameController.dispose();
    _balanceController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      await _api.createAccount({
        'name': _nameController.text.trim(),
        'type': _accountType,
        'opening_balance': double.tryParse(_balanceController.text) ?? 0,
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Account saved successfully'), backgroundColor: AppTheme.accentColor),
        );
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString()), backgroundColor: AppTheme.dangerColor));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final locale = context.watch<LocaleService>();
    final isUrdu = locale.isUrdu;

    return Scaffold(
      appBar: AppBar(
        title: Text(isUrdu ? 'نیا اکاؤنٹ' : 'New Account', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
        backgroundColor: AppTheme.primaryColor, foregroundColor: Colors.white, elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text(isUrdu ? 'اکاؤنٹ کا نام *' : 'Account Name *', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppTheme.primaryColor)),
            const SizedBox(height: 4),
            TextFormField(
              controller: _nameController, style: const TextStyle(fontSize: 13),
              decoration: InputDecoration(hintText: isUrdu ? 'نام درج کریں' : 'Enter account name', prefixIcon: const Icon(Icons.account_balance_wallet, size: 18)),
              validator: (v) => v == null || v.trim().isEmpty ? (isUrdu ? 'نام ضروری ہے' : 'Name is required') : null,
            ),
            const SizedBox(height: 16),
            Text(isUrdu ? 'اکاؤنٹ کی قسم' : 'Account Type', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppTheme.primaryColor)),
            const SizedBox(height: 4),
            DropdownButtonFormField<String>(
              value: _accountType, style: const TextStyle(fontSize: 13, color: AppTheme.primaryColor),
              decoration: const InputDecoration(contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10)),
              items: [
                DropdownMenuItem(value: 'cash', child: Row(children: [Icon(Icons.money, size: 16, color: AppTheme.accentColor), const SizedBox(width: 8), Text(isUrdu ? 'نقد' : 'Cash')])),
                DropdownMenuItem(value: 'bank', child: Row(children: [Icon(Icons.account_balance, size: 16, color: AppTheme.secondaryColor), const SizedBox(width: 8), Text(isUrdu ? 'بینک' : 'Bank')])),
              ],
              onChanged: (v) => setState(() => _accountType = v ?? 'cash'),
            ),
            const SizedBox(height: 16),
            Text(isUrdu ? 'ابتدائی بیلنس' : 'Opening Balance', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppTheme.primaryColor)),
            const SizedBox(height: 4),
            TextFormField(
              controller: _balanceController, keyboardType: TextInputType.number, style: const TextStyle(fontSize: 13),
              decoration: const InputDecoration(hintText: '0', prefixIcon: Icon(Icons.attach_money, size: 18)),
            ),
            const SizedBox(height: 28),
            SizedBox(
              height: 44,
              child: ElevatedButton(
                onPressed: _saving ? null : _save,
                style: ElevatedButton.styleFrom(backgroundColor: AppTheme.secondaryColor, foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)), elevation: 0),
                child: _saving
                    ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : Text(isUrdu ? 'محفوظ کریں' : 'Save Account', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}
