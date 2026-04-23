import 'package:flutter/material.dart';
import '../../config/app_config.dart';
import '../../services/api_service.dart';

class PhoneScreen extends StatefulWidget {
  const PhoneScreen({super.key});

  @override
  State<PhoneScreen> createState() => _PhoneScreenState();
}

class _PhoneScreenState extends State<PhoneScreen> {
  String _phone = '';
  bool _showServer = false;
  final _serverController = TextEditingController();

  static const _darkBg = Color(0xFF0a0e21);
  static const _darkCard = Color(0xFF1a1f3a);
  static const _accent = Color(0xFF4facfe);

  @override
  void initState() {
    super.initState();
    _serverController.text = AppConfig.baseUrl;
  }

  void _onKey(String key) {
    setState(() {
      if (key == '⌫') {
        if (_phone.isNotEmpty) _phone = _phone.substring(0, _phone.length - 1);
      } else if (_phone.length < 13) {
        _phone += key;
      }
    });
  }

  void _next() {
    if (_phone.length < 4) return;
    Navigator.pushNamed(context, '/pin', arguments: _phone);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [_darkBg, Color(0xFF0d1230)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 40),
              // Title
              const Text('WELCOME BACK', style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w800, letterSpacing: 1.5)),
              const SizedBox(height: 6),
              Text('Sign in to your ERP Account', style: TextStyle(color: Colors.white.withOpacity(0.45), fontSize: 13)),
              const SizedBox(height: 36),

              // Phone display
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 40),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                decoration: BoxDecoration(
                  color: _darkCard,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: _accent.withOpacity(0.3)),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(color: _accent.withOpacity(0.15), borderRadius: BorderRadius.circular(6)),
                      child: const Text('PK', style: TextStyle(color: _accent, fontSize: 13, fontWeight: FontWeight.w700)),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        _phone.isEmpty ? 'Mobile Number' : _phone,
                        style: TextStyle(
                          color: _phone.isEmpty ? Colors.white.withOpacity(0.3) : Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w500,
                          letterSpacing: 1.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),

              // Numpad
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 50),
                  child: _buildNumpad(),
                ),
              ),

              // Next button
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 40),
                child: SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: _phone.length >= 4 ? _next : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _accent,
                      disabledBackgroundColor: _accent.withOpacity(0.25),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      elevation: 0,
                    ),
                    child: const Text('NEXT', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700, letterSpacing: 2)),
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // Server + Language row
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  TextButton.icon(
                    onPressed: () => setState(() => _showServer = !_showServer),
                    icon: Icon(Icons.dns_outlined, size: 16, color: Colors.white.withOpacity(0.35)),
                    label: Text('Server', style: TextStyle(fontSize: 11, color: Colors.white.withOpacity(0.35))),
                  ),
                ],
              ),

              if (_showServer) ...[
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 40),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _serverController,
                          style: const TextStyle(color: Colors.white, fontSize: 12),
                          decoration: InputDecoration(
                            isDense: true,
                            contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                            hintText: 'http://192.168.1.100:8000/api',
                            hintStyle: TextStyle(color: Colors.white.withOpacity(0.2), fontSize: 11),
                            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: _accent.withOpacity(0.3))),
                            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: _accent)),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton(
                        icon: const Icon(Icons.save, color: _accent, size: 20),
                        onPressed: () async {
                          await ApiService().updateBaseUrl(_serverController.text.trim());
                          if (mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Server saved'), duration: Duration(seconds: 1)));
                            setState(() => _showServer = false);
                          }
                        },
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNumpad() {
    final keys = [
      ['1', '2', '3'],
      ['4', '5', '6'],
      ['7', '8', '9'],
      ['', '0', '⌫'],
    ];

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: keys.map((row) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: row.map((key) {
              if (key.isEmpty) return const SizedBox(width: 70, height: 52);
              return SizedBox(
                width: 70,
                height: 52,
                child: Material(
                  color: _darkCard,
                  borderRadius: BorderRadius.circular(10),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(10),
                    onTap: () => _onKey(key),
                    child: Center(
                      child: key == '⌫'
                          ? Icon(Icons.backspace_outlined, color: Colors.white.withOpacity(0.6), size: 20)
                          : Text(key, style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w500)),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        );
      }).toList(),
    );
  }

  @override
  void dispose() {
    _serverController.dispose();
    super.dispose();
  }
}
