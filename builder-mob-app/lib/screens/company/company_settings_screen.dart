import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../providers/app_provider.dart';
import '../../services/api_service.dart';
import '../../services/locale_service.dart';
import '../../utils/formatters.dart';

class CompanySettingsScreen extends StatefulWidget {
  const CompanySettingsScreen({super.key});

  @override
  State<CompanySettingsScreen> createState() => _CompanySettingsScreenState();
}

class _CompanySettingsScreenState extends State<CompanySettingsScreen> {
  final ApiService _api = ApiService();
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _nameUrController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _addressController = TextEditingController();

  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _loadCompanyData();
  }

  void _loadCompanyData() {
    final user = context.read<AppProvider>().auth.currentUser;
    final company = user?['company'] as Map<String, dynamic>?;
    if (company != null) {
      _nameController.text = company['name'] ?? '';
      _nameUrController.text = company['name_ur'] ?? '';
      _phoneController.text = company['phone'] ?? '';
      _emailController.text = company['email'] ?? '';
      _addressController.text = company['address'] ?? '';
    }
  }

  @override
  Widget build(BuildContext context) {
    final locale = context.watch<LocaleService>();
    final user = context.watch<AppProvider>().auth.currentUser;
    final company = user?['company'] as Map<String, dynamic>?;

    return Scaffold(
      appBar: AppBar(
        title: Text(locale.isUrdu ? 'کمپنی کی ترتیبات' : 'Company Settings'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Subscription Info Card
          if (company != null) _buildSubscriptionCard(company, locale),
          const SizedBox(height: 16),

          // Company Info Form
          _buildSectionTitle(
            locale.isUrdu ? 'کمپنی کی معلومات' : 'Company Information',
            Icons.business,
          ),
          const SizedBox(height: 8),
          _buildCompanyForm(locale),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 18, color: AppTheme.primaryColor),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),
      ],
    );
  }

  Widget _buildSubscriptionCard(Map<String, dynamic> company, LocaleService locale) {
    final plan = company['plan'] ?? company['subscription_plan'] ?? 'basic';
    final status = company['subscription_status'] ?? company['status'] ?? 'active';
    final isActive = status == 'active' || status == 'trialing';

    return Card(
      color: isActive ? AppTheme.accentColor.withOpacity(0.05) : AppTheme.dangerColor.withOpacity(0.05),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.workspace_premium,
                  size: 20,
                  color: isActive ? AppTheme.accentColor : AppTheme.dangerColor,
                ),
                const SizedBox(width: 8),
                Text(
                  locale.isUrdu ? 'سبسکرپشن' : 'Subscription',
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                _infoChip(
                  locale.isUrdu ? 'پلان' : 'Plan',
                  _formatPlan(plan),
                  AppTheme.secondaryColor,
                ),
                const SizedBox(width: 10),
                _infoChip(
                  locale.isUrdu ? 'حالت' : 'Status',
                  _formatStatus(status, locale),
                  isActive ? AppTheme.accentColor : AppTheme.dangerColor,
                ),
              ],
            ),
            if (company['trial_ends_at'] != null) ...[
              const SizedBox(height: 8),
              Text(
                '${locale.isUrdu ? 'ٹرائل ختم:' : 'Trial ends:'} ${Formatters.date(company['trial_ends_at'])}',
                style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
              ),
            ],
            if (company['subscription_ends_at'] != null) ...[
              const SizedBox(height: 4),
              Text(
                '${locale.isUrdu ? 'تجدید:' : 'Renewal:'} ${Formatters.date(company['subscription_ends_at'])}',
                style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _infoChip(String label, String value, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: TextStyle(fontSize: 10, color: color)),
            const SizedBox(height: 2),
            Text(
              value,
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: color),
            ),
          ],
        ),
      ),
    );
  }

  String _formatPlan(String plan) {
    return plan.substring(0, 1).toUpperCase() + plan.substring(1);
  }

  String _formatStatus(String status, LocaleService locale) {
    switch (status) {
      case 'active':
        return locale.isUrdu ? 'فعال' : 'Active';
      case 'trialing':
        return locale.isUrdu ? 'ٹرائل' : 'Trial';
      case 'expired':
        return locale.isUrdu ? 'ختم شدہ' : 'Expired';
      case 'cancelled':
        return locale.isUrdu ? 'منسوخ' : 'Cancelled';
      default:
        return status;
    }
  }

  Widget _buildCompanyForm(LocaleService locale) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _nameController,
                decoration: InputDecoration(
                  labelText: locale.isUrdu ? 'کمپنی کا نام *' : 'Company Name *',
                  prefixIcon: const Icon(Icons.business, size: 18),
                ),
                style: const TextStyle(fontSize: 13),
                validator: (v) => v?.trim().isEmpty == true ? 'Required' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _nameUrController,
                decoration: InputDecoration(
                  labelText: locale.isUrdu ? 'کمپنی کا نام (اردو)' : 'Company Name (Urdu)',
                  prefixIcon: const Icon(Icons.translate, size: 18),
                ),
                style: const TextStyle(fontSize: 13),
                textDirection: TextDirection.rtl,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _phoneController,
                decoration: InputDecoration(
                  labelText: locale.isUrdu ? 'فون' : 'Phone',
                  prefixIcon: const Icon(Icons.phone_outlined, size: 18),
                ),
                style: const TextStyle(fontSize: 13),
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _emailController,
                decoration: InputDecoration(
                  labelText: locale.isUrdu ? 'ای میل' : 'Email',
                  prefixIcon: const Icon(Icons.email_outlined, size: 18),
                ),
                style: const TextStyle(fontSize: 13),
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _addressController,
                decoration: InputDecoration(
                  labelText: locale.isUrdu ? 'پتہ' : 'Address',
                  prefixIcon: const Icon(Icons.location_on_outlined, size: 18),
                ),
                style: const TextStyle(fontSize: 13),
                maxLines: 2,
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton.icon(
                  onPressed: _isSaving ? null : _save,
                  icon: _isSaving
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        )
                      : const Icon(Icons.save),
                  label: Text(
                    locale.isUrdu ? 'محفوظ کریں' : 'Save Settings',
                    style: const TextStyle(fontSize: 13),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    try {
      await _api.updateCompanySettings({
        'name': _nameController.text.trim(),
        'name_ur': _nameUrController.text.trim().isEmpty ? null : _nameUrController.text.trim(),
        'phone': _phoneController.text.trim().isEmpty ? null : _phoneController.text.trim(),
        'email': _emailController.text.trim().isEmpty ? null : _emailController.text.trim(),
        'address': _addressController.text.trim().isEmpty ? null : _addressController.text.trim(),
      });

      if (mounted) {
        final locale = context.read<LocaleService>();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(locale.isUrdu ? 'ترتیبات محفوظ ہو گئیں' : 'Settings saved')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: AppTheme.dangerColor,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _nameUrController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _addressController.dispose();
    super.dispose();
  }
}
