import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../services/api_service.dart';
import '../../services/locale_service.dart';
import '../../utils/formatters.dart';

class PaymentFormScreen extends StatefulWidget {
  const PaymentFormScreen({super.key});

  @override
  State<PaymentFormScreen> createState() => _PaymentFormScreenState();
}

class _PaymentFormScreenState extends State<PaymentFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final ApiService _api = ApiService();
  final _amountController = TextEditingController();
  final _notesController = TextEditingController();

  String _paymentType = 'client';
  String _paymentMethod = 'cash';
  dynamic _selectedEntity;
  dynamic _selectedProject;
  dynamic _selectedAccount;

  List<dynamic> _entities = [];
  List<dynamic> _projects = [];
  List<dynamic> _accounts = [];
  bool _loadingEntities = false;
  bool _loadingAccounts = false;
  bool _saving = false;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      final args = ModalRoute.of(context)?.settings.arguments;
      if (args is String) _paymentType = args;
      _loadDropdownData();
      _initialized = true;
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _loadDropdownData() async {
    setState(() { _loadingEntities = true; _loadingAccounts = true; });
    try {
      final results = await Future.wait([_loadEntities(), _api.getAccounts()]);
      setState(() {
        _accounts = results[1] as List<dynamic>;
        _loadingAccounts = false;
      });
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
      setState(() { _loadingEntities = false; _loadingAccounts = false; });
    }
  }

  Future<dynamic> _loadEntities() async {
    try {
      Map<String, dynamic> data;
      switch (_paymentType) {
        case 'client': data = await _api.getClients(); break;
        case 'supplier': data = await _api.getSuppliers(); break;
        case 'labor': data = await _api.getLabor(); break;
        default: data = {'data': []};
      }
      setState(() {
        _entities = (data['data'] as List<dynamic>?) ?? [];
        _loadingEntities = false;
        _selectedEntity = null;
      });
    } catch (e) {
      setState(() => _loadingEntities = false);
      rethrow;
    }
  }

  Future<void> _loadProjects() async {
    if (_paymentType != 'client') return;
    try {
      final data = await _api.getProjects();
      setState(() => _projects = (data['data'] as List<dynamic>?) ?? []);
    } catch (_) {}
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedEntity == null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Please select a $_paymentType')));
      return;
    }
    if (_selectedAccount == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please select an account')));
      return;
    }

    setState(() => _saving = true);
    try {
      final payload = {
        'amount': double.tryParse(_amountController.text) ?? 0,
        'payment_type': _paymentMethod,
        'account_id': _selectedEntity is Map ? _selectedAccount['id'] : _selectedAccount,
        'notes': _notesController.text.trim(),
      };

      // Fix account_id
      payload['account_id'] = _selectedAccount['id'];

      switch (_paymentType) {
        case 'client':
          payload['client_id'] = _selectedEntity['id'];
          if (_selectedProject != null) payload['project_id'] = _selectedProject['id'];
          await _api.createClientPayment(payload);
          break;
        case 'supplier':
          payload['supplier_id'] = _selectedEntity['id'];
          await _api.createSupplierPayment(payload);
          break;
        case 'labor':
          payload['labor_id'] = _selectedEntity['id'];
          await _api.createLaborPayment(payload);
          break;
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Payment saved successfully'), backgroundColor: AppTheme.accentColor),
        );
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString()), backgroundColor: AppTheme.dangerColor));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  String _getTitle(bool isUrdu) {
    switch (_paymentType) {
      case 'client': return isUrdu ? 'کلائنٹ ادائیگی' : 'Client Payment';
      case 'supplier': return isUrdu ? 'سپلائر ادائیگی' : 'Supplier Payment';
      case 'labor': return isUrdu ? 'مزدور ادائیگی' : 'Labor Payment';
      default: return isUrdu ? 'ادائیگی' : 'Payment';
    }
  }

  String _getEntityLabel(bool isUrdu) {
    switch (_paymentType) {
      case 'client': return isUrdu ? 'کلائنٹ' : 'Client';
      case 'supplier': return isUrdu ? 'سپلائر' : 'Supplier';
      case 'labor': return isUrdu ? 'مزدور' : 'Labor';
      default: return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    final locale = context.watch<LocaleService>();
    final isUrdu = locale.isUrdu;

    return Scaffold(
      appBar: AppBar(
        title: Text(_getTitle(isUrdu), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
        backgroundColor: AppTheme.primaryColor, foregroundColor: Colors.white, elevation: 0,
      ),
      body: _loadingEntities || _loadingAccounts
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Form(key: _formKey, child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                _label('${_getEntityLabel(isUrdu)} *'),
                const SizedBox(height: 4),
                DropdownButtonFormField<dynamic>(
                  value: _selectedEntity, isExpanded: true,
                  style: const TextStyle(fontSize: 13, color: AppTheme.primaryColor),
                  decoration: InputDecoration(hintText: '${isUrdu ? 'منتخب کریں' : 'Select'} ${_getEntityLabel(isUrdu)}'),
                  items: _entities.map((e) => DropdownMenuItem(value: e, child: Text(e['name']?.toString() ?? '-', style: const TextStyle(fontSize: 13), overflow: TextOverflow.ellipsis))).toList(),
                  onChanged: (v) { setState(() => _selectedEntity = v); if (_paymentType == 'client') _loadProjects(); },
                  validator: (v) => v == null ? (isUrdu ? 'ضروری ہے' : 'Required') : null,
                ),
                const SizedBox(height: 14),

                if (_paymentType == 'client') ...[
                  _label(isUrdu ? 'پروجیکٹ' : 'Project'),
                  const SizedBox(height: 4),
                  DropdownButtonFormField<dynamic>(
                    value: _selectedProject, isExpanded: true,
                    style: const TextStyle(fontSize: 13, color: AppTheme.primaryColor),
                    decoration: InputDecoration(hintText: isUrdu ? 'پروجیکٹ منتخب کریں' : 'Select Project'),
                    items: _projects.map((p) => DropdownMenuItem(value: p, child: Text(p['name']?.toString() ?? '-', style: const TextStyle(fontSize: 13)))).toList(),
                    onChanged: (v) => setState(() => _selectedProject = v),
                  ),
                  const SizedBox(height: 14),
                ],

                _label('${isUrdu ? 'رقم' : 'Amount'} *'),
                const SizedBox(height: 4),
                TextFormField(
                  controller: _amountController, keyboardType: TextInputType.number, style: const TextStyle(fontSize: 13),
                  decoration: InputDecoration(hintText: isUrdu ? 'رقم درج کریں' : 'Enter amount', prefixIcon: const Icon(Icons.attach_money, size: 18)),
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) return isUrdu ? 'رقم ضروری ہے' : 'Amount is required';
                    if ((double.tryParse(v) ?? 0) <= 0) return isUrdu ? 'درست رقم درج کریں' : 'Enter a valid amount';
                    return null;
                  },
                ),
                const SizedBox(height: 14),

                _label(isUrdu ? 'ادائیگی کا طریقہ' : 'Payment Method'),
                const SizedBox(height: 4),
                Row(children: [
                  Expanded(child: _methodBtn('cash', isUrdu ? 'نقد' : 'Cash', Icons.money, AppTheme.accentColor)),
                  const SizedBox(width: 10),
                  Expanded(child: _methodBtn('bank', isUrdu ? 'بینک' : 'Bank', Icons.account_balance, AppTheme.secondaryColor)),
                ]),
                const SizedBox(height: 14),

                _label('${isUrdu ? 'اکاؤنٹ' : 'Account'} *'),
                const SizedBox(height: 4),
                DropdownButtonFormField<dynamic>(
                  value: _selectedAccount, isExpanded: true,
                  style: const TextStyle(fontSize: 13, color: AppTheme.primaryColor),
                  decoration: InputDecoration(hintText: isUrdu ? 'اکاؤنٹ منتخب کریں' : 'Select Account'),
                  items: _accounts.map((a) {
                    final t = a['type']?.toString() ?? '';
                    return DropdownMenuItem(value: a, child: Row(children: [
                      Icon(t == 'cash' ? Icons.money : Icons.account_balance, size: 14, color: t == 'cash' ? AppTheme.accentColor : AppTheme.secondaryColor),
                      const SizedBox(width: 6),
                      Flexible(child: Text(a['name']?.toString() ?? '-', style: const TextStyle(fontSize: 13), overflow: TextOverflow.ellipsis)),
                    ]));
                  }).toList(),
                  onChanged: (v) => setState(() => _selectedAccount = v),
                  validator: (v) => v == null ? (isUrdu ? 'ضروری ہے' : 'Required') : null,
                ),
                const SizedBox(height: 14),

                _label(isUrdu ? 'نوٹس' : 'Notes'),
                const SizedBox(height: 4),
                TextFormField(controller: _notesController, maxLines: 3, style: const TextStyle(fontSize: 13),
                    decoration: InputDecoration(hintText: isUrdu ? 'نوٹس (اختیاری)' : 'Notes (optional)')),
                const SizedBox(height: 24),

                SizedBox(height: 44, child: ElevatedButton(
                  onPressed: _saving ? null : _save,
                  style: ElevatedButton.styleFrom(backgroundColor: AppTheme.secondaryColor, foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)), elevation: 0),
                  child: _saving
                      ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                      : Text(isUrdu ? 'محفوظ کریں' : 'Save Payment', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                )),
              ])),
            ),
    );
  }

  Widget _label(String text) => Text(text, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppTheme.primaryColor));

  Widget _methodBtn(String value, String label, IconData icon, Color color) {
    final selected = _paymentMethod == value;
    return GestureDetector(
      onTap: () => setState(() => _paymentMethod = value),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: selected ? color.withOpacity(0.1) : Colors.grey[100],
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: selected ? color : Colors.grey[300]!, width: selected ? 1.5 : 1),
        ),
        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(icon, size: 16, color: selected ? color : Colors.grey[500]),
          const SizedBox(width: 6),
          Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: selected ? color : Colors.grey[600])),
        ]),
      ),
    );
  }
}
