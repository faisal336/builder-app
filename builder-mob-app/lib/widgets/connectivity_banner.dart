import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';

class ConnectivityBanner extends StatelessWidget {
  const ConnectivityBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppProvider>(
      builder: (context, provider, _) {
        if (provider.isOnline) return const SizedBox.shrink();

        final isDark = Theme.of(context).brightness == Brightness.dark;

        return Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF2d1515) : Colors.red.shade50,
            border: Border(bottom: BorderSide(color: isDark ? const Color(0xFF5c2020) : Colors.red.shade200)),
          ),
          child: Row(
            children: [
              Icon(Icons.wifi_off, size: 14, color: isDark ? const Color(0xFFf87171) : Colors.red.shade700),
              const SizedBox(width: 8),
              Text(
                'No Internet Connection',
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: isDark ? const Color(0xFFf87171) : Colors.red.shade700),
              ),
            ],
          ),
        );
      },
    );
  }
}
