import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../providers/app_provider.dart';
import '../../services/locale_service.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final locale = context.watch<LocaleService>();
    final provider = context.watch<AppProvider>();

    return Scaffold(
      appBar: AppBar(title: Text(locale.isUrdu ? 'ترتیبات' : 'Settings')),
      body: ListView(
        children: [
          // User info
          Container(
            padding: const EdgeInsets.all(20),
            color: AppTheme.primaryColor,
            child: Row(
              children: [
                CircleAvatar(
                  radius: 28,
                  backgroundColor: Colors.white24,
                  child: Text(
                    (provider.auth.userName.isNotEmpty ? provider.auth.userName[0] : 'U').toUpperCase(),
                    style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(provider.auth.userName, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                      Text(provider.auth.userRole.toUpperCase(), style: const TextStyle(color: Colors.white70, fontSize: 12)),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Language
          ListTile(
            leading: const Icon(Icons.language),
            title: Text(locale.isUrdu ? 'زبان' : 'Language'),
            subtitle: Text(locale.isUrdu ? 'اردو' : 'English'),
            trailing: Switch(
              value: locale.isUrdu,
              onChanged: (_) => locale.toggleLocale(),
            ),
          ),
          const Divider(),

          // Offline sync
          ListTile(
            leading: const Icon(Icons.sync),
            title: Text(locale.isUrdu ? 'آف لائن ڈیٹا' : 'Offline Queue'),
            subtitle: Text('${provider.offline.pendingCount} ${locale.isUrdu ? 'زیر التوا' : 'pending items'}'),
            trailing: provider.offline.pendingCount > 0
                ? ElevatedButton(
                    onPressed: () async {
                      final result = await provider.syncOfflineData();
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Synced: ${result['synced']}, Failed: ${result['failed']}')),
                        );
                      }
                    },
                    child: Text(locale.isUrdu ? 'مطابقت کریں' : 'Sync Now'),
                  )
                : null,
          ),
          const Divider(),

          // Connection status
          ListTile(
            leading: Icon(provider.isOnline ? Icons.cloud_done : Icons.cloud_off,
                color: provider.isOnline ? AppTheme.accentColor : AppTheme.dangerColor),
            title: Text(locale.isUrdu ? 'کنکشن' : 'Connection'),
            subtitle: Text(provider.isOnline
                ? (locale.isUrdu ? 'آن لائن' : 'Online')
                : (locale.isUrdu ? 'آف لائن' : 'Offline')),
          ),
          const Divider(),

          // Logout
          ListTile(
            leading: const Icon(Icons.logout, color: AppTheme.dangerColor),
            title: Text(
              locale.isUrdu ? 'لاگ آؤٹ' : 'Logout',
              style: const TextStyle(color: AppTheme.dangerColor),
            ),
            onTap: () async {
              final confirm = await showDialog<bool>(
                context: context,
                builder: (_) => AlertDialog(
                  title: Text(locale.isUrdu ? 'لاگ آؤٹ' : 'Logout'),
                  content: Text(locale.isUrdu ? 'کیا آپ لاگ آؤٹ کرنا چاہتے ہیں؟' : 'Are you sure you want to logout?'),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(context, false), child: Text(locale.isUrdu ? 'نہیں' : 'Cancel')),
                    TextButton(onPressed: () => Navigator.pop(context, true), child: Text(locale.isUrdu ? 'ہاں' : 'Logout', style: const TextStyle(color: AppTheme.dangerColor))),
                  ],
                ),
              );

              if (confirm == true && context.mounted) {
                await provider.logout();
                if (context.mounted) Navigator.pushReplacementNamed(context, '/login');
              }
            },
          ),

          // App version
          const SizedBox(height: 32),
          Center(
            child: Text('Builder ERP v1.0.0', style: TextStyle(fontSize: 12, color: Colors.grey.shade400)),
          ),
        ],
      ),
    );
  }
}
