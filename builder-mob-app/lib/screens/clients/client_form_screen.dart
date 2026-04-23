import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../providers/app_provider.dart';
import '../../services/locale_service.dart';

class ClientFormScreen extends StatefulWidget {
  const ClientFormScreen({super.key});

  @override
  State<ClientFormScreen> createState() => _ClientFormScreenState();
}

class _ClientFormScreenState extends State<ClientFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _nameUrController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _cnicController = TextEditingController();
  final _addressController = TextEditingController();
  final _cityController = TextEditingController();
  bool _isSubmitting = false;

  @override
  Widget build(BuildContext context) {
    final locale = context.watch<LocaleService>();

    return Scaffold(
      appBar: AppBar(
        title: Text(locale.isUrdu ? 'نیا کلائنٹ' : 'New Client'),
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
                labelText: locale.isUrdu ? 'نام *' : 'Name *',
                labelStyle: const TextStyle(fontSize: 12),
                prefixIcon: const Icon(Icons.person_outline, size: 20),
              ),
              validator: (v) => v == null || v.trim().isEmpty
                  ? (locale.isUrdu ? 'ضروری ہے' : 'Required')
                  : null,
            ),
            const SizedBox(height: 14),

            // Name Urdu
            TextFormField(
              controller: _nameUrController,
              style: const TextStyle(fontSize: 13),
              textDirection: TextDirection.rtl,
              decoration: InputDecoration(
                labelText: locale.isUrdu ? 'نام (اردو)' : 'Name (Urdu)',
                labelStyle: const TextStyle(fontSize: 12),
                prefixIcon: const Icon(Icons.translate, size: 20),
              ),
            ),
            const SizedBox(height: 14),

            // Phone
            TextFormField(
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              style: const TextStyle(fontSize: 13),
              decoration: InputDecoration(
                labelText: locale.isUrdu ? 'فون نمبر *' : 'Phone *',
                labelStyle: const TextStyle(fontSize: 12),
                prefixIcon: const Icon(Icons.phone_outlined, size: 20),
                hintText: '03XX-XXXXXXX',
                hintStyle: TextStyle(fontSize: 11, color: Colors.grey.shade400),
              ),
              validator: (v) => v == null || v.trim().isEmpty
                  ? (locale.isUrdu ? 'ضروری ہے' : 'Required')
                  : null,
            ),
            const SizedBox(height: 14),

            // Email
            TextFormField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              style: const TextStyle(fontSize: 13),
              decoration: InputDecoration(
                labelText: locale.isUrdu ? 'ای میل' : 'Email',
                labelStyle: const TextStyle(fontSize: 12),
                prefixIcon: const Icon(Icons.email_outlined, size: 20),
              ),
            ),
            const SizedBox(height: 14),

            // CNIC
            TextFormField(
              controller: _cnicController,
              keyboardType: TextInputType.number,
              style: const TextStyle(fontSize: 13),
              decoration: InputDecoration(
                labelText: locale.isUrdu ? 'شناختی کارڈ نمبر' : 'CNIC',
                labelStyle: const TextStyle(fontSize: 12),
                prefixIcon: const Icon(Icons.badge_outlined, size: 20),
                hintText: 'XXXXX-XXXXXXX-X',
                hintStyle: TextStyle(fontSize: 11, color: Colors.grey.shade400),
              ),
            ),
            const SizedBox(height: 14),

            // Address
            TextFormField(
              controller: _addressController,
              style: const TextStyle(fontSize: 13),
              maxLines: 2,
              decoration: InputDecoration(
                labelText: locale.isUrdu ? 'پتہ' : 'Address',
                labelStyle: const TextStyle(fontSize: 12),
                prefixIcon: const Icon(Icons.location_on_outlined, size: 20),
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 14),

            // City
            TextFormField(
              controller: _cityController,
              style: const TextStyle(fontSize: 13),
              decoration: InputDecoration(
                labelText: locale.isUrdu ? 'شہر' : 'City',
                labelStyle: const TextStyle(fontSize: 12),
                prefixIcon: const Icon(Icons.location_city_outlined, size: 20),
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
                  locale.isUrdu ? 'محفوظ کریں' : 'Save Client',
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
      'name_ur': _nameUrController.text.trim().isEmpty ? null : _nameUrController.text.trim(),
      'phone': _phoneController.text.trim(),
      'email': _emailController.text.trim().isEmpty ? null : _emailController.text.trim(),
      'cnic': _cnicController.text.trim().isEmpty ? null : _cnicController.text.trim(),
      'address': _addressController.text.trim().isEmpty ? null : _addressController.text.trim(),
      'city': _cityController.text.trim().isEmpty ? null : _cityController.text.trim(),
    };

    final result = await provider.offline.queueOrExecute(
      endpoint: '/clients',
      method: 'POST',
      data: data,
    );

    if (mounted) {
      setState(() => _isSubmitting = false);
      final msg = result != null
          ? (locale.isUrdu ? 'کلائنٹ محفوظ ہو گیا' : 'Client saved')
          : (locale.isUrdu ? 'آف لائن محفوظ — بعد میں سنک ہو گا' : 'Saved offline — will sync later');
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
      Navigator.pop(context);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _nameUrController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _cnicController.dispose();
    _addressController.dispose();
    _cityController.dispose();
    super.dispose();
  }
}
