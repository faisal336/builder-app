import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../providers/app_provider.dart';
import '../../services/api_service.dart';
import '../../services/locale_service.dart';
import '../../utils/formatters.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final ApiService _api = ApiService();
  final _formKey = GlobalKey<FormState>();
  final _pinFormKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _currentPinController = TextEditingController();
  final _newPinController = TextEditingController();
  final _confirmPinController = TextEditingController();

  bool _isSavingProfile = false;
  bool _isSavingPin = false;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  void _loadUserData() {
    final user = context.read<AppProvider>().auth.currentUser;
    if (user != null) {
      _nameController.text = user['name'] ?? '';
      _emailController.text = user['email'] ?? '';
      _phoneController.text = user['phone'] ?? '';
    }
  }

  @override
  Widget build(BuildContext context) {
    final locale = context.watch<LocaleService>();
    final user = context.watch<AppProvider>().auth.currentUser;
    final name = user?['name'] ?? '';
    final role = user?['role'] ?? '';
    final company = user?['company']?['name'] ?? '';

    return Scaffold(
      appBar: AppBar(
        title: Text(locale.isUrdu ? 'پروفائل' : 'Profile'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Avatar header
          _buildAvatarHeader(name, role, company, locale),
          const SizedBox(height: 20),

          // Personal Info Section
          _buildSectionTitle(
            locale.isUrdu ? 'ذاتی معلومات' : 'Personal Info',
            Icons.person_outline,
          ),
          const SizedBox(height: 8),
          _buildProfileForm(locale),
          const SizedBox(height: 24),

          // Change PIN Section
          _buildSectionTitle(
            locale.isUrdu ? 'پن تبدیل کریں' : 'Change PIN',
            Icons.lock_outline,
          ),
          const SizedBox(height: 8),
          _buildPinForm(locale),
        ],
      ),
    );
  }

  Widget _buildAvatarHeader(String name, String role, String company, LocaleService locale) {
    final initial = name.isNotEmpty ? name[0].toUpperCase() : '?';
    final roleLabel = _roleLabel(role, locale);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            CircleAvatar(
              radius: 36,
              backgroundColor: AppTheme.primaryColor,
              child: Text(
                initial,
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              name,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              roleLabel,
              style: TextStyle(fontSize: 12, color: AppTheme.secondaryColor),
            ),
            if (company.isNotEmpty) ...[
              const SizedBox(height: 2),
              Text(
                company,
                style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _roleLabel(String role, LocaleService locale) {
    switch (role) {
      case 'super_admin':
        return locale.isUrdu ? 'سپر ایڈمن' : 'Super Admin';
      case 'admin':
        return locale.isUrdu ? 'ایڈمن' : 'Admin';
      case 'manager':
        return locale.isUrdu ? 'مینیجر' : 'Manager';
      case 'accountant':
        return locale.isUrdu ? 'اکاؤنٹنٹ' : 'Accountant';
      case 'engineer':
        return locale.isUrdu ? 'انجینئر' : 'Engineer';
      default:
        return locale.isUrdu ? 'ورکر' : 'Worker';
    }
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

  Widget _buildProfileForm(LocaleService locale) {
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
                  labelText: locale.isUrdu ? 'نام' : 'Name',
                  prefixIcon: const Icon(Icons.person_outline, size: 18),
                ),
                style: const TextStyle(fontSize: 13),
                validator: (v) => v?.trim().isEmpty == true ? 'Required' : null,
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
                controller: _phoneController,
                decoration: InputDecoration(
                  labelText: locale.isUrdu ? 'فون' : 'Phone',
                  prefixIcon: const Icon(Icons.phone_outlined, size: 18),
                ),
                style: const TextStyle(fontSize: 13),
                keyboardType: TextInputType.phone,
                readOnly: true,
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 44,
                child: ElevatedButton.icon(
                  onPressed: _isSavingProfile ? null : _saveProfile,
                  icon: _isSavingProfile
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        )
                      : const Icon(Icons.save, size: 18),
                  label: Text(
                    locale.isUrdu ? 'پروفائل محفوظ کریں' : 'Save Profile',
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

  Widget _buildPinForm(LocaleService locale) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _pinFormKey,
          child: Column(
            children: [
              TextFormField(
                controller: _currentPinController,
                decoration: InputDecoration(
                  labelText: locale.isUrdu ? 'موجودہ پن' : 'Current PIN',
                  prefixIcon: const Icon(Icons.lock_outline, size: 18),
                ),
                style: const TextStyle(fontSize: 13),
                keyboardType: TextInputType.number,
                maxLength: 4,
                obscureText: true,
                validator: (v) {
                  if (v?.trim().isEmpty == true) return 'Required';
                  if (v!.trim().length != 4) return '4 digits required';
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _newPinController,
                decoration: InputDecoration(
                  labelText: locale.isUrdu ? 'نیا پن' : 'New PIN',
                  prefixIcon: const Icon(Icons.lock_reset, size: 18),
                ),
                style: const TextStyle(fontSize: 13),
                keyboardType: TextInputType.number,
                maxLength: 4,
                obscureText: true,
                validator: (v) {
                  if (v?.trim().isEmpty == true) return 'Required';
                  if (v!.trim().length != 4) return '4 digits required';
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _confirmPinController,
                decoration: InputDecoration(
                  labelText: locale.isUrdu ? 'نئے پن کی تصدیق' : 'Confirm New PIN',
                  prefixIcon: const Icon(Icons.lock_outline, size: 18),
                ),
                style: const TextStyle(fontSize: 13),
                keyboardType: TextInputType.number,
                maxLength: 4,
                obscureText: true,
                validator: (v) {
                  if (v?.trim().isEmpty == true) return 'Required';
                  if (v!.trim() != _newPinController.text.trim()) return 'PINs do not match';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 44,
                child: ElevatedButton.icon(
                  onPressed: _isSavingPin ? null : _changePin,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.warningColor,
                  ),
                  icon: _isSavingPin
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        )
                      : const Icon(Icons.lock_reset, size: 18),
                  label: Text(
                    locale.isUrdu ? 'پن تبدیل کریں' : 'Change PIN',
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

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSavingProfile = true);

    try {
      await _api.updateProfile({
        'name': _nameController.text.trim(),
        'email': _emailController.text.trim().isEmpty ? null : _emailController.text.trim(),
      });

      if (mounted) {
        final locale = context.read<LocaleService>();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(locale.isUrdu ? 'پروفائل اپ ڈیٹ ہو گئی' : 'Profile updated')),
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
      if (mounted) setState(() => _isSavingProfile = false);
    }
  }

  Future<void> _changePin() async {
    if (!_pinFormKey.currentState!.validate()) return;

    setState(() => _isSavingPin = true);

    try {
      await _api.changePin({
        'current_pin': _currentPinController.text.trim(),
        'new_pin': _newPinController.text.trim(),
        'new_pin_confirmation': _confirmPinController.text.trim(),
      });

      if (mounted) {
        _currentPinController.clear();
        _newPinController.clear();
        _confirmPinController.clear();
        final locale = context.read<LocaleService>();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(locale.isUrdu ? 'پن تبدیل ہو گئی' : 'PIN changed successfully')),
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
      if (mounted) setState(() => _isSavingPin = false);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _currentPinController.dispose();
    _newPinController.dispose();
    _confirmPinController.dispose();
    super.dispose();
  }
}
