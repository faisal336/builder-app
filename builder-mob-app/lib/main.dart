import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'config/app_config.dart';
import 'config/routes.dart';
import 'config/theme.dart';
import 'providers/app_provider.dart';
import 'services/api_service.dart';
import 'services/locale_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  await AppConfig.loadBaseUrl();
  await ApiService().reloadBaseUrl();

  final localeService = LocaleService();
  await localeService.init();

  final appProvider = AppProvider();
  await appProvider.init();

  final appTheme = AppTheme();
  await appTheme.init();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: localeService),
        ChangeNotifierProvider.value(value: appProvider),
        ChangeNotifierProvider.value(value: appTheme),
      ],
      child: const BuilderApp(),
    ),
  );
}

class BuilderApp extends StatelessWidget {
  const BuilderApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<AppTheme>();

    return MaterialApp(
      title: 'Builder ERP',
      debugShowCheckedModeBanner: false,
      theme: themeProvider.theme,
      routes: AppRoutes.routes,
      home: const SplashScreen(),
    );
  }
}

// ---------------------------------------------------------------------------
// SPLASH SCREEN
// ---------------------------------------------------------------------------
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _fade;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 1200));
    _fade = Tween<double>(begin: 0, end: 1).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOut));
    _ctrl.forward();
    _checkAuth();
  }

  Future<void> _checkAuth() async {
    await Future.delayed(const Duration(seconds: 2));
    if (!mounted) return;
    final provider = context.read<AppProvider>();
    final isLoggedIn = await provider.tryAutoLogin();
    if (!mounted) return;
    Navigator.pushReplacementNamed(context, isLoggedIn ? AppRoutes.dashboard : AppRoutes.login);
  }

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity, height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF0a0e21), Color(0xFF1a1f3a), Color(0xFF0d1230)]),
        ),
        child: FadeTransition(
          opacity: _fade,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 90, height: 90,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(22),
                  gradient: const LinearGradient(colors: [Color(0xFF4facfe), Color(0xFF00f2fe)]),
                  boxShadow: [BoxShadow(color: const Color(0xFF4facfe).withOpacity(0.4), blurRadius: 30, spreadRadius: 2)],
                ),
                child: const Icon(Icons.apartment_rounded, size: 48, color: Colors.white),
              ),
              const SizedBox(height: 28),
              const Text('BUILDER ERP', style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w800, letterSpacing: 3)),
              const SizedBox(height: 8),
              Text('Enterprise Management Platform', style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 13, letterSpacing: 1)),
              const SizedBox(height: 60),
              SizedBox(width: 28, height: 28, child: CircularProgressIndicator(strokeWidth: 2.5, color: const Color(0xFF4facfe).withOpacity(0.8))),
              const SizedBox(height: 14),
              Text('Loading...', style: TextStyle(color: Colors.white.withOpacity(0.35), fontSize: 12)),
            ],
          ),
        ),
      ),
    );
  }
}
