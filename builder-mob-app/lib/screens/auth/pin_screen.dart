import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/app_provider.dart';

class PinScreen extends StatefulWidget {
  const PinScreen({super.key});

  @override
  State<PinScreen> createState() => _PinScreenState();
}

class _PinScreenState extends State<PinScreen> {
  String _pin = '';
  bool _isLoading = false;
  String? _error;
  String _phone = '';

  static const _darkBg = Color(0xFF0a0e21);
  static const _darkCard = Color(0xFF1a1f3a);
  static const _accent = Color(0xFF4facfe);
  static const _green = Color(0xFF00e676);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is String) _phone = args;
  }

  void _onKey(String key) {
    if (_isLoading) return;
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
    setState(() => _isLoading = true);

    final provider = context.read<AppProvider>();
    final success = await provider.login(_phone, _pin);

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (success) {
      Navigator.pushNamedAndRemoveUntil(context, '/dashboard', (_) => false);
    } else {
      setState(() {
        _error = provider.error ?? 'Invalid PIN';
        _pin = '';
      });
    }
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
              const SizedBox(height: 20),
              // Back button
              Align(
                alignment: Alignment.centerLeft,
                child: IconButton(
                  icon: Icon(Icons.arrow_back_ios_new, color: Colors.white.withOpacity(0.5), size: 20),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
              const SizedBox(height: 20),
              // Title
              const Text('ENTER PIN', style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w800, letterSpacing: 1.5)),
              const SizedBox(height: 6),
              Text('Enter your 4-digit Security PIN', style: TextStyle(color: Colors.white.withOpacity(0.45), fontSize: 13)),
              const SizedBox(height: 8),
              // Phone display
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                decoration: BoxDecoration(color: _accent.withOpacity(0.12), borderRadius: BorderRadius.circular(20)),
                child: Text(_phone, style: const TextStyle(color: _accent, fontSize: 13, fontWeight: FontWeight.w600, letterSpacing: 1)),
              ),
              const SizedBox(height: 32),

              // PIN dots
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(4, (i) {
                  final filled = i < _pin.length;
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.symmetric(horizontal: 10),
                    width: filled ? 20 : 18,
                    height: filled ? 20 : 18,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: filled ? _accent : Colors.transparent,
                      border: Border.all(color: filled ? _accent : Colors.white.withOpacity(0.25), width: 2),
                      boxShadow: filled ? [BoxShadow(color: _accent.withOpacity(0.4), blurRadius: 10)] : [],
                    ),
                  );
                }),
              ),
              const SizedBox(height: 20),

              // Error
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(_error!, style: const TextStyle(color: Color(0xFFff5252), fontSize: 13)),
                ),

              // Loading
              if (_isLoading)
                const Padding(
                  padding: EdgeInsets.only(bottom: 8),
                  child: SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2, color: _accent)),
                ),

              const Spacer(),

              // Numpad
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 50),
                child: _buildNumpad(),
              ),
              const SizedBox(height: 16),

              // Login button
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 40),
                child: SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: _pin.length == 4 && !_isLoading ? _attemptLogin : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _green,
                      disabledBackgroundColor: _green.withOpacity(0.2),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      elevation: 0,
                    ),
                    child: const Text('LOGIN TO ERP', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700, letterSpacing: 2)),
                  ),
                ),
              ),
              const SizedBox(height: 30),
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
}
