import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../providers/app_provider.dart';
import '../../services/api_service.dart';
import '../../services/locale_service.dart';
import '../../utils/formatters.dart';

class QuotationFormScreen extends StatefulWidget {
  const QuotationFormScreen({super.key});

  @override
  State<QuotationFormScreen> createState() => _QuotationFormScreenState();
}

class _QuotationFormScreenState extends State<QuotationFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final ApiService _api = ApiService();
  bool _isSubmitting = false;
  bool _clientsLoaded = false;

  int? _clientId;
  int? _projectId;
  DateTime? _validUntil;
  List<dynamic> _clients = [];

  // Dynamic items list
  final List<Map<String, TextEditingController>> _items = [];

  @override
  void initState() {
    super.initState();
    _addItem(); // Start with one item row
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_clientsLoaded) {
      _clientsLoaded = true;
      _loadClients();
    }
  }

  Future<void> _loadClients() async {
    try {
      final data = await _api.getClients();
      setState(() {
        _clients = data['data'] ?? [];
      });
    } catch (_) {}
  }

  void _addItem() {
    setState(() {
      _items.add({
        'description': TextEditingController(),
        'quantity': TextEditingController(),
        'unit': TextEditingController(),
        'rate': TextEditingController(),
      });
    });
  }

  void _removeItem(int index) {
    if (_items.length <= 1) return;
    setState(() {
      for (final c in _items[index].values) {
        c.dispose();
      }
      _items.removeAt(index);
    });
  }

  double _calculateItemAmount(int index) {
    final qty =
        double.tryParse(_items[index]['quantity']!.text) ?? 0;
    final rate = double.tryParse(_items[index]['rate']!.text) ?? 0;
    return qty * rate;
  }

  double _calculateTotal() {
    double total = 0;
    for (int i = 0; i < _items.length; i++) {
      total += _calculateItemAmount(i);
    }
    return total;
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _validUntil ?? DateTime.now().add(const Duration(days: 30)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() => _validUntil = picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final locale = context.watch<LocaleService>();
    final provider = context.watch<AppProvider>();

    return Scaffold(
      appBar: AppBar(
        title: Text(locale.isUrdu ? 'نئی کوٹیشن' : 'New Quotation'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Client
            DropdownButtonFormField<int>(
              value: _clientId,
              decoration: InputDecoration(
                labelText: locale.isUrdu ? 'کلائنٹ *' : 'Client *',
              ),
              items: _clients.map<DropdownMenuItem<int>>((c) {
                return DropdownMenuItem(
                    value: c['id'] as int, child: Text(c['name'] ?? ''));
              }).toList(),
              onChanged: (v) => setState(() => _clientId = v),
              validator: (v) => v == null ? 'Required' : null,
            ),
            const SizedBox(height: 16),

            // Project
            DropdownButtonFormField<int>(
              value: _projectId,
              decoration: InputDecoration(
                labelText: locale.isUrdu ? 'پروجیکٹ *' : 'Project *',
              ),
              items: provider.projects.map<DropdownMenuItem<int>>((p) {
                return DropdownMenuItem(
                    value: p['id'] as int, child: Text(p['name'] ?? ''));
              }).toList(),
              onChanged: (v) => setState(() => _projectId = v),
              validator: (v) => v == null ? 'Required' : null,
            ),
            const SizedBox(height: 16),

            // Valid Until
            InkWell(
              onTap: _pickDate,
              child: InputDecorator(
                decoration: InputDecoration(
                  labelText: locale.isUrdu ? 'میعاد تک' : 'Valid Until',
                  suffixIcon: const Icon(Icons.calendar_today, size: 18),
                ),
                child: Text(
                  _validUntil != null
                      ? Formatters.date(_validUntil!.toIso8601String())
                      : locale.isUrdu
                          ? 'تاریخ منتخب کریں'
                          : 'Select date',
                  style: TextStyle(
                    fontSize: 14,
                    color: _validUntil != null ? null : Colors.grey.shade500,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Items header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  locale.isUrdu ? 'آئٹمز' : 'Items',
                  style: const TextStyle(
                      fontSize: 14, fontWeight: FontWeight.w600),
                ),
                TextButton.icon(
                  onPressed: _addItem,
                  icon: const Icon(Icons.add, size: 18),
                  label: Text(locale.isUrdu ? 'آئٹم شامل کریں' : 'Add Item',
                      style: const TextStyle(fontSize: 12)),
                ),
              ],
            ),
            const SizedBox(height: 8),

            // Items list
            ..._items.asMap().entries.map((entry) {
              final i = entry.key;
              return _buildItemRow(i, locale);
            }),

            const SizedBox(height: 16),

            // Total display
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppTheme.primaryColor.withOpacity(0.05),
                borderRadius: BorderRadius.circular(8),
                border:
                    Border.all(color: AppTheme.primaryColor.withOpacity(0.15)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    locale.isUrdu ? 'کل رقم' : 'Total',
                    style: const TextStyle(
                        fontSize: 14, fontWeight: FontWeight.w600),
                  ),
                  Text(
                    Formatters.currency(_calculateTotal()),
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.primaryColor,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Submit
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton.icon(
                onPressed: _isSubmitting ? null : _submit,
                icon: _isSubmitting
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: Colors.white))
                    : const Icon(Icons.save),
                label: Text(
                    locale.isUrdu ? 'کوٹیشن محفوظ کریں' : 'Save Quotation'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildItemRow(int index, LocaleService locale) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 12,
                  backgroundColor: AppTheme.secondaryColor.withOpacity(0.1),
                  child: Text('${index + 1}',
                      style: const TextStyle(
                          fontSize: 11, color: AppTheme.secondaryColor)),
                ),
                const Spacer(),
                if (_items.length > 1)
                  InkWell(
                    onTap: () => _removeItem(index),
                    child: const Icon(Icons.close,
                        size: 18, color: AppTheme.dangerColor),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _items[index]['description'],
              decoration: InputDecoration(
                labelText: locale.isUrdu ? 'تفصیل *' : 'Description *',
                isDense: true,
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              ),
              style: const TextStyle(fontSize: 13),
              validator: (v) => v?.trim().isEmpty == true ? 'Required' : null,
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: TextFormField(
                    controller: _items[index]['quantity'],
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: locale.isUrdu ? 'مقدار' : 'Qty',
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 10),
                    ),
                    style: const TextStyle(fontSize: 13),
                    onChanged: (_) => setState(() {}),
                    validator: (v) {
                      if (v?.trim().isEmpty == true) return 'Required';
                      if (double.tryParse(v!) == null) return 'Invalid';
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  flex: 2,
                  child: TextFormField(
                    controller: _items[index]['unit'],
                    decoration: InputDecoration(
                      labelText: locale.isUrdu ? 'اکائی' : 'Unit',
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 10),
                    ),
                    style: const TextStyle(fontSize: 13),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  flex: 3,
                  child: TextFormField(
                    controller: _items[index]['rate'],
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: locale.isUrdu ? 'ریٹ (Rs.)' : 'Rate (Rs.)',
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 10),
                    ),
                    style: const TextStyle(fontSize: 13),
                    onChanged: (_) => setState(() {}),
                    validator: (v) {
                      if (v?.trim().isEmpty == true) return 'Required';
                      if (double.tryParse(v!) == null) return 'Invalid';
                      return null;
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Align(
              alignment: Alignment.centerRight,
              child: Text(
                '= ${Formatters.currency(_calculateItemAmount(index))}',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.secondaryColor,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);

    try {
      final itemsData = _items.map((item) {
        final qty = double.parse(item['quantity']!.text.trim());
        final rate = double.parse(item['rate']!.text.trim());
        return {
          'description': item['description']!.text.trim(),
          'quantity': qty,
          'unit': item['unit']!.text.trim(),
          'rate': rate,
          'amount': qty * rate,
        };
      }).toList();

      final data = {
        'client_id': _clientId,
        'project_id': _projectId,
        if (_validUntil != null)
          'valid_until': _validUntil!.toIso8601String().split('T').first,
        'items': itemsData,
        'total': _calculateTotal(),
      };

      await _api.createQuotation(data);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Quotation saved successfully')),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: AppTheme.dangerColor,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  void dispose() {
    for (final item in _items) {
      for (final c in item.values) {
        c.dispose();
      }
    }
    super.dispose();
  }
}
