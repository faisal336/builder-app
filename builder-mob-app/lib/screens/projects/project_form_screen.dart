import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../config/theme.dart';
import '../../providers/app_provider.dart';
import '../../services/api_service.dart';
import '../../services/locale_service.dart';

class ProjectFormScreen extends StatefulWidget {
  const ProjectFormScreen({super.key});

  @override
  State<ProjectFormScreen> createState() => _ProjectFormScreenState();
}

class _ProjectFormScreenState extends State<ProjectFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final ApiService _api = ApiService();
  final _nameController = TextEditingController();
  final _locationController = TextEditingController();
  final _budgetController = TextEditingController();
  final _descriptionController = TextEditingController();
  int? _clientId;
  String _status = 'pending';
  DateTime? _startDate;
  bool _isSubmitting = false;
  List<dynamic> _clients = [];
  bool _loadingClients = true;

  final List<Map<String, String>> _statusOptions = [
    {'value': 'pending', 'en': 'Pending', 'ur': 'زیرِ التوا'},
    {'value': 'in_progress', 'en': 'In Progress', 'ur': 'جاری'},
    {'value': 'on_hold', 'en': 'On Hold', 'ur': 'معطل'},
    {'value': 'completed', 'en': 'Completed', 'ur': 'مکمل'},
  ];

  @override
  void initState() {
    super.initState();
    _loadClients();
  }

  Future<void> _loadClients() async {
    try {
      final data = await _api.getClients();
      setState(() {
        _clients = data['data'] ?? [];
        _loadingClients = false;
      });
    } catch (e) {
      setState(() => _loadingClients = false);
    }
  }

  Future<void> _pickStartDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _startDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked != null) {
      setState(() => _startDate = picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final locale = context.watch<LocaleService>();

    return Scaffold(
      appBar: AppBar(
        title: Text(locale.isUrdu ? 'نیا پروجیکٹ' : 'New Project'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Name
            TextFormField(
              controller: _nameController,
              style: const TextStyle(fontSize: 13),
              decoration: InputDecoration(
                labelText: locale.isUrdu ? 'پروجیکٹ کا نام *' : 'Project Name *',
                labelStyle: const TextStyle(fontSize: 12),
                prefixIcon: const Icon(Icons.work_outline, size: 20),
              ),
              validator: (v) => v == null || v.trim().isEmpty
                  ? (locale.isUrdu ? 'ضروری ہے' : 'Required')
                  : null,
            ),
            const SizedBox(height: 14),

            // Client dropdown
            _loadingClients
                ? const Padding(
                    padding: EdgeInsets.symmetric(vertical: 8),
                    child: LinearProgressIndicator(),
                  )
                : DropdownButtonFormField<int>(
                    value: _clientId,
                    isExpanded: true,
                    style: const TextStyle(fontSize: 13, color: Colors.black87),
                    decoration: InputDecoration(
                      labelText: locale.isUrdu ? 'کلائنٹ' : 'Client',
                      labelStyle: const TextStyle(fontSize: 12),
                      prefixIcon: const Icon(Icons.person_outline, size: 20),
                    ),
                    items: _clients.map<DropdownMenuItem<int>>((c) {
                      return DropdownMenuItem(
                        value: c['id'] as int,
                        child: Text(
                          locale.tr(c['name'], c['name_ur']),
                          style: const TextStyle(fontSize: 13),
                          overflow: TextOverflow.ellipsis,
                        ),
                      );
                    }).toList(),
                    onChanged: (v) => setState(() => _clientId = v),
                  ),
            const SizedBox(height: 14),

            // Location
            TextFormField(
              controller: _locationController,
              style: const TextStyle(fontSize: 13),
              decoration: InputDecoration(
                labelText: locale.isUrdu ? 'مقام' : 'Location',
                labelStyle: const TextStyle(fontSize: 12),
                prefixIcon: const Icon(Icons.location_on_outlined, size: 20),
              ),
            ),
            const SizedBox(height: 14),

            // Budget
            TextFormField(
              controller: _budgetController,
              keyboardType: TextInputType.number,
              style: const TextStyle(fontSize: 13),
              decoration: InputDecoration(
                labelText: locale.isUrdu ? 'بجٹ (Rs.)' : 'Budget (Rs.)',
                labelStyle: const TextStyle(fontSize: 12),
                prefixIcon: const Icon(Icons.account_balance_wallet_outlined, size: 20),
                prefixText: 'Rs. ',
                prefixStyle: const TextStyle(fontSize: 13),
              ),
              validator: (v) {
                if (v != null && v.isNotEmpty && double.tryParse(v) == null) {
                  return locale.isUrdu ? 'غلط رقم' : 'Invalid amount';
                }
                return null;
              },
            ),
            const SizedBox(height: 14),

            // Start Date
            GestureDetector(
              onTap: _pickStartDate,
              child: AbsorbPointer(
                child: TextFormField(
                  style: const TextStyle(fontSize: 13),
                  decoration: InputDecoration(
                    labelText: locale.isUrdu ? 'شروع کی تاریخ' : 'Start Date',
                    labelStyle: const TextStyle(fontSize: 12),
                    prefixIcon: const Icon(Icons.calendar_today, size: 20),
                    hintText: _startDate != null
                        ? DateFormat('dd MMM yyyy').format(_startDate!)
                        : (locale.isUrdu ? 'تاریخ منتخب کریں' : 'Select date'),
                    hintStyle: TextStyle(
                      fontSize: 13,
                      color: _startDate != null ? Colors.black87 : Colors.grey.shade400,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 14),

            // Status
            DropdownButtonFormField<String>(
              value: _status,
              style: const TextStyle(fontSize: 13, color: Colors.black87),
              decoration: InputDecoration(
                labelText: locale.isUrdu ? 'حیثیت' : 'Status',
                labelStyle: const TextStyle(fontSize: 12),
                prefixIcon: const Icon(Icons.flag_outlined, size: 20),
              ),
              items: _statusOptions.map<DropdownMenuItem<String>>((s) {
                return DropdownMenuItem(
                  value: s['value'],
                  child: Text(
                    locale.isUrdu ? s['ur']! : s['en']!,
                    style: const TextStyle(fontSize: 13),
                  ),
                );
              }).toList(),
              onChanged: (v) => setState(() => _status = v ?? 'pending'),
            ),
            const SizedBox(height: 14),

            // Description
            TextFormField(
              controller: _descriptionController,
              style: const TextStyle(fontSize: 13),
              maxLines: 3,
              decoration: InputDecoration(
                labelText: locale.isUrdu ? 'تفصیل' : 'Description',
                labelStyle: const TextStyle(fontSize: 12),
                prefixIcon: const Icon(Icons.notes, size: 20),
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 24),

            // Submit
            SizedBox(
              width: double.infinity,
              height: 46,
              child: ElevatedButton.icon(
                onPressed: _isSubmitting ? null : _submit,
                icon: _isSubmitting
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      )
                    : const Icon(Icons.save, size: 20),
                label: Text(
                  locale.isUrdu ? 'محفوظ کریں' : 'Save Project',
                  style: const TextStyle(fontSize: 14),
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

    final provider = context.read<AppProvider>();
    final locale = context.read<LocaleService>();

    final data = {
      'name': _nameController.text.trim(),
      'client_id': _clientId,
      'location': _locationController.text.trim().isEmpty ? null : _locationController.text.trim(),
      'budget': _budgetController.text.trim().isEmpty ? null : double.tryParse(_budgetController.text.trim()),
      'start_date': _startDate != null ? DateFormat('yyyy-MM-dd').format(_startDate!) : null,
      'status': _status,
      'description': _descriptionController.text.trim().isEmpty ? null : _descriptionController.text.trim(),
    };

    final result = await provider.offline.queueOrExecute(
      endpoint: '/projects',
      method: 'POST',
      data: data,
    );

    if (mounted) {
      setState(() => _isSubmitting = false);
      final msg = result != null
          ? (locale.isUrdu ? 'پروجیکٹ محفوظ ہو گیا' : 'Project saved')
          : (locale.isUrdu ? 'آف لائن محفوظ — بعد میں سنک ہو گا' : 'Saved offline — will sync later');
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
      Navigator.pop(context);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _locationController.dispose();
    _budgetController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }
}
