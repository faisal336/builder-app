import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../providers/app_provider.dart';
import '../../services/locale_service.dart';

class SupplierFormScreen extends StatefulWidget {
  const SupplierFormScreen({super.key});

  @override
  State<SupplierFormScreen> createState() => _SupplierFormScreenState();
}

class _SupplierFormScreenState extends State<SupplierFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _nameUrController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _businessNameController = TextEditingController();
  final _addressController = TextEditingController();
  final _cityController = TextEditingController();
  bool _isSubmitting = false;

  @override
  Widget build(BuildContext context) {
    final locale = context.watch<LocaleService>();

    return Scaffold(
      appBar: AppBar(
        title: Text(locale.isUrdu ? 'نیا سپلائر' : 'New Supplier'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Name
            TextFormField(
              controller: _nameController,
              decoration: InputDecoration(
                labelText: locale.isUrdu ? 'نام *' : 'Name *',
                prefixIcon: const Icon(Icons.person_outline, size: 20),
              ),
              style: const TextStyle(fontSize: 14),
              validator: (v) => v?.trim().isEmpty == true ? 'Required' : null,
            ),
            const SizedBox(height: 14),

            // Name Urdu
            TextFormField(
              controller: _nameUrController,
              decoration: InputDecoration(
                labelText: locale.isUrdu ? 'نام (اردو)' : 'Name (Urdu)',
                prefixIcon: const Icon(Icons.translate, size: 20),
              ),
              style: const TextStyle(fontSize: 14),
              textDirection: TextDirection.rtl,
            ),
            const SizedBox(height: 14),

            // Phone
            TextFormField(
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(
                labelText: locale.isUrdu ? 'فون نمبر *' : 'Phone *',
                prefixIcon: const Icon(Icons.phone_outlined, size: 20),
              ),
              style: const TextStyle(fontSize: 14),
              validator: (v) => v?.trim().isEmpty == true ? 'Required' : null,
            ),
            const SizedBox(height: 14),

            // Email
            TextFormField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              decoration: InputDecoration(
                labelText: locale.isUrdu ? 'ای میل' : 'Email',
                prefixIcon: const Icon(Icons.email_outlined, size: 20),
              ),
              style: const TextStyle(fontSize: 14),
            ),
            const SizedBox(height: 14),

            // Business Name
            TextFormField(
              controller: _businessNameController,
              decoration: InputDecoration(
                labelText: locale.isUrdu ? 'کاروبار کا نام' : 'Business Name',
                prefixIcon: const Icon(Icons.business_outlined, size: 20),
              ),
              style: const TextStyle(fontSize: 14),
            ),
            const SizedBox(height: 14),

            // Address
            TextFormField(
              controller: _addressController,
              decoration: InputDecoration(
                labelText: locale.isUrdu ? 'پتہ' : 'Address',
                prefixIcon: const Icon(Icons.location_on_outlined, size: 20),
              ),
              style: const TextStyle(fontSize: 14),
              maxLines: 2,
            ),
            const SizedBox(height: 14),

            // City
            TextFormField(
              controller: _cityController,
              decoration: InputDecoration(
                labelText: locale.isUrdu ? 'شہر' : 'City',
                prefixIcon: const Icon(Icons.location_city_outlined, size: 20),
              ),
              style: const TextStyle(fontSize: 14),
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
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      )
                    : const Icon(Icons.save),
                label: Text(locale.isUrdu ? 'محفوظ کریں' : 'Save Supplier'),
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
    final data = {
      'name': _nameController.text.trim(),
      'name_ur': _nameUrController.text.trim().isEmpty ? null : _nameUrController.text.trim(),
      'phone': _phoneController.text.trim(),
      'email': _emailController.text.trim().isEmpty ? null : _emailController.text.trim(),
      'business_name': _businessNameController.text.trim().isEmpty ? null : _businessNameController.text.trim(),
      'address': _addressController.text.trim().isEmpty ? null : _addressController.text.trim(),
      'city': _cityController.text.trim().isEmpty ? null : _cityController.text.trim(),
    };

    final result = await provider.offline.queueOrExecute(
      endpoint: '/suppliers',
      method: 'POST',
      data: data,
    );

    if (mounted) {
      setState(() => _isSubmitting = false);
      final msg = result != null ? 'Supplier saved' : 'Saved offline — will sync later';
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
    _businessNameController.dispose();
    _addressController.dispose();
    _cityController.dispose();
    super.dispose();
  }
}
