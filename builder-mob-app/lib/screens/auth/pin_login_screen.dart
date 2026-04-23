import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/app_config.dart';
import '../../config/theme.dart';
import '../../providers/app_provider.dart';
import '../../services/api_service.dart';
import '../../services/locale_service.dart';

class PinLoginScreen extends StatefulWidget {
  const PinLoginScreen({super.key});

  @override
  State<PinLoginScreen> createState() => _PinLoginScreenState();
}

class _PinLoginScreenState extends State<PinLoginScreen> {
  final _phoneController = TextEditingController();
  final _serverController = TextEditingController();
  String _pin = '';
  bool _isLoading = false;
  String? _error;
  bool _showServerField = false;

  @override
  void initState() {
    super.initState();
    _loadServerUrl();
  }

  Future<void> _loadServerUrl() async {
    await AppConfig.loadBaseUrl();
    _serverController.text = AppConfig.baseUrl;
  }

  @override
  Widget build(BuildContext context) {
    final locale = context.watch<LocaleService>();

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Logo / Title
                Icon(Icons.construction, size: 64, color: AppTheme.primaryColor),
                const SizedBox(height: 16),
                Text(
                  locale.isUrdu ? 'بلڈر ای آر پی' : 'Builder ERP',
                  style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: AppTheme.primaryColor),
                ),
                const SizedBox(height: 8),
                Text(
                  locale.isUrdu ? 'تعمیراتی انتظامی نظام' : 'Construction Management System',
                  style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
                ),
                const SizedBox(height: 48),

                // Phone Number
                TextField(
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                  textDirection: TextDirection.ltr,
                  decoration: InputDecoration(
                    labelText: locale.isUrdu ? 'فون نمبر' : 'Phone Number',
                    prefixIcon: const Icon(Icons.phone),
                    hintText: '0300-0000001',
                  ),
                ),
                const SizedBox(height: 24),

                // PIN Label
                Text(
                  locale.isUrdu ? 'پن کوڈ درج کریں' : 'Enter 4-digit PIN',
                  style: TextStyle(fontSize: 16, color: Colors.grey.shade700),
                ),
                const SizedBox(height: 16),

                // PIN Dots
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(4, (index) {
                    return Container(
                      margin: const EdgeInsets.symmetric(horizontal: 8),
                      width: 20,
                      height: 20,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: index < _pin.length ? AppTheme.primaryColor : Colors.grey.shade300,
                      ),
                    );
                  }),
                ),
                const SizedBox(height: 24),

                // Number Pad
                _buildNumberPad(),

                if (_error != null) ...[
                  const SizedBox(height: 16),
                  Text(_error!, style: const TextStyle(color: AppTheme.dangerColor)),
                ],

                if (_isLoading) ...[
                  const SizedBox(height: 16),
                  const CircularProgressIndicator(),
                ],

                const SizedBox(height: 24),

                // Server URL + Language
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    TextButton.icon(
                      onPressed: () => locale.toggleLocale(),
                      icon: const Icon(Icons.language, size: 18),
                      label: Text(locale.isUrdu ? 'English' : 'اردو', style: const TextStyle(fontSize: 13)),
                    ),
                    const SizedBox(width: 8),
                    TextButton.icon(
                      onPressed: () => setState(() => _showServerField = !_showServerField),
                      icon: const Icon(Icons.settings, size: 18),
                      label: Text(locale.isUrdu ? 'سرور' : 'Server', style: const TextStyle(fontSize: 13)),
                    ),
                  ],
                ),

                // Server URL field (toggleable)
                if (_showServerField) ...[
                  const SizedBox(height: 12),
                  TextField(
                    controller: _serverController,
                    textDirection: TextDirection.ltr,
                    style: const TextStyle(fontSize: 13),
                    decoration: InputDecoration(
                      labelText: 'API Server URL',
                      prefixIcon: const Icon(Icons.dns, size: 20),
                      hintText: 'http://192.168.1.100:8000/api',
                      helperText: locale.isUrdu ? 'سرور کا پتہ تبدیل کریں' : 'Change server address',
                      helperStyle: TextStyle(fontSize: 11, color: Colors.grey.shade500),
                      suffixIcon: IconButton(
                        icon: const Icon(Icons.save, size: 20),
                        onPressed: () async {
                          final url = _serverController.text.trim();
                          if (url.isNotEmpty) {
                            await ApiService().updateBaseUrl(url);
                            if (mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('Server updated to: $url'), duration: const Duration(seconds: 2)),
                              );
                              setState(() => _showServerField = false);
                            }
                          }
                        },
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNumberPad() {
    final buttons = [
      ['1', '2', '3'],
      ['4', '5', '6'],
      ['7', '8', '9'],
      ['', '0', '⌫'],
    ];

    return Column(
      children: buttons.map((row) {
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: row.map((label) {
            if (label.isEmpty) return const SizedBox(width: 72, height: 56);

            return Padding(
              padding: const EdgeInsets.all(4),
              child: SizedBox(
                width: 72,
                height: 56,
                child: ElevatedButton(
                  onPressed: () => _onKeyPress(label),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: label == '⌫' ? Colors.grey.shade200 : AppTheme.surfaceColor,
                    foregroundColor: AppTheme.primaryColor,
                    elevation: 1,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: Text(
                    label,
                    style: TextStyle(fontSize: label == '⌫' ? 20 : 22, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            );
          }).toList(),
        );
      }).toList(),
    );
  }

  void _onKeyPress(String key) {
    setState(() {
      _error = null;
      if (key == '⌫') {
        if (_pin.isNotEmpty) _pin = _pin.substring(0, _pin.length - 1);
      } else if (_pin.length < 4) {
        _pin += key;
        if (_pin.length == 4) _attemptLogin();
      }
    });
  }

  Future<void> _attemptLogin() async {
    if (_phoneController.text.trim().isEmpty) {
      setState(() => _error = 'Please enter phone number');
      _pin = '';
      return;
    }

    setState(() => _isLoading = true);

    final provider = context.read<AppProvider>();
    final success = await provider.login(_phoneController.text.trim(), _pin);

    if (mounted) {
      setState(() => _isLoading = false);

      if (success) {
        Navigator.pushReplacementNamed(context, '/dashboard');
      } else {
        setState(() {
          _error = provider.error ?? 'Login failed';
          _pin = '';
        });
      }
    }
  }

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }
}
