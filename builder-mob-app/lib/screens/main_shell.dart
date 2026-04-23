import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../config/theme.dart';
import '../providers/app_provider.dart';
import '../utils/formatters.dart';
import '../widgets/connectivity_banner.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});
  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _idx = 0;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final activeColor = isDark ? const Color(0xFF4facfe) : AppTheme.secondaryColor;

    return Scaffold(
      body: IndexedStack(index: _idx, children: [
        _DashboardTab(provider: provider),
        _NavTab(title: 'Management', tiles: [
          _T('Clients', Icons.people, AppTheme.accentColor, '/clients'),
          _T('Projects', Icons.folder_open, AppTheme.secondaryColor, '/projects'),
          _T('Suppliers', Icons.local_shipping, AppTheme.warningColor, '/suppliers'),
          _T('Labour', Icons.construction, AppTheme.dangerColor, '/labor'),
        ]),
        _NavTab(title: 'Finance', tiles: [
          _T('Daily Expenses', Icons.receipt_long, AppTheme.dangerColor, '/daily-expenses'),
          _T('Daily Wages', Icons.people_alt, AppTheme.accentColor, '/daily-wages'),
          _T('Payments', Icons.payment, AppTheme.secondaryColor, '/payments'),
          _T('Accounts', Icons.account_balance, AppTheme.warningColor, '/accounts'),
        ]),
        _NavTab(title: 'Documents', tiles: [
          _T('Estimates', Icons.request_quote, AppTheme.secondaryColor, '/quotations'),
          _T('Reports', Icons.bar_chart, AppTheme.primaryColor, '/reports'),
        ]),
        _MoreTab(provider: provider),
      ]),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _idx,
        onTap: (i) => setState(() => _idx = i),
        type: BottomNavigationBarType.fixed,
        selectedItemColor: activeColor,
        unselectedItemColor: isDark ? Colors.white30 : Colors.grey,
        backgroundColor: isDark ? AppTheme.darkCard : Colors.white,
        selectedFontSize: 11, unselectedFontSize: 10,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.dashboard), label: 'Dashboard'),
          BottomNavigationBarItem(icon: Icon(Icons.business_center), label: 'Manage'),
          BottomNavigationBarItem(icon: Icon(Icons.account_balance_wallet), label: 'Finance'),
          BottomNavigationBarItem(icon: Icon(Icons.description), label: 'Docs'),
          BottomNavigationBarItem(icon: Icon(Icons.more_horiz), label: 'More'),
        ],
      ),
    );
  }
}

// ─── DASHBOARD ───
class _DashboardTab extends StatelessWidget {
  final AppProvider provider;
  const _DashboardTab({required this.provider});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final data = provider.dashboardData ?? {};
    final user = provider.auth.currentUser ?? {};
    final counts = data['counts'] ?? {};
    final fin = data['financials'] ?? {};
    final projects = (data['recent_projects'] as List<dynamic>?) ?? [];

    return Scaffold(
      appBar: AppBar(title: const Text('Builder ERP')),
      body: RefreshIndicator(
        onRefresh: () => provider.refreshDashboard(),
        child: ListView(padding: const EdgeInsets.all(14), children: [
          const ConnectivityBanner(),
          Text('Welcome, ${user['name'] ?? 'User'}', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: isDark ? Colors.white : AppTheme.primaryColor)),
          const SizedBox(height: 2),
          Text(Formatters.date(DateTime.now().toIso8601String()), style: TextStyle(fontSize: 11, color: isDark ? Colors.white38 : Colors.grey.shade500)),
          const SizedBox(height: 14),

          // Stats
          GridView.count(crossAxisCount: 2, shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), mainAxisSpacing: 8, crossAxisSpacing: 8, childAspectRatio: 1.7, children: [
            _stat('Active Projects', '${counts['active_projects'] ?? 0}', Icons.folder_open, isDark ? const Color(0xFF2563eb) : AppTheme.secondaryColor),
            _stat('Clients', '${counts['total_clients'] ?? 0}', Icons.people, isDark ? const Color(0xFF059669) : AppTheme.accentColor),
            _stat('Suppliers', '${counts['total_suppliers'] ?? 0}', Icons.local_shipping, isDark ? const Color(0xFFd97706) : AppTheme.warningColor),
            _stat('Labor', '${counts['total_labor'] ?? 0}', Icons.construction, isDark ? const Color(0xFFdc2626) : AppTheme.dangerColor),
          ]),
          const SizedBox(height: 12),

          // Financial summary
          Card(
            clipBehavior: Clip.antiAlias,
            child: Column(children: [
              Container(
                width: double.infinity, padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(gradient: LinearGradient(colors: isDark ? [const Color(0xFF0d1230), const Color(0xFF1a2744)] : [AppTheme.primaryColor, AppTheme.secondaryColor])),
                child: Row(children: [
                  const Icon(Icons.account_balance_wallet, color: Colors.white, size: 18),
                  const SizedBox(width: 6),
                  const Text('Financial Summary', style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600)),
                  const Spacer(),
                  Text(Formatters.currency(fin['total_accounts_balance']), style: TextStyle(color: isDark ? const Color(0xFF4facfe) : Colors.white, fontSize: 12, fontWeight: FontWeight.w700)),
                ]),
              ),
              _finRow('Client Payments', Formatters.currency(fin['total_client_payments']), isDark ? const Color(0xFF34d399) : AppTheme.accentColor, isDark),
              _finRow('Supplier Payments', Formatters.currency(fin['total_supplier_payments']), isDark ? const Color(0xFFfbbf24) : AppTheme.warningColor, isDark),
              _finRow('Labor Payments', Formatters.currency(fin['total_labor_payments']), isDark ? const Color(0xFF60a5fa) : AppTheme.secondaryColor, isDark),
              _finRow('Expenses', Formatters.currency(fin['total_expenses']), isDark ? const Color(0xFFf87171) : AppTheme.dangerColor, isDark),
            ]),
          ),
          const SizedBox(height: 12),

          // Quick actions
          Text('Quick Actions', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: isDark ? Colors.white70 : AppTheme.primaryColor)),
          const SizedBox(height: 6),
          Wrap(spacing: 6, runSpacing: 6, children: [
            _chip(context, 'Expenses', Icons.receipt_long, AppTheme.dangerColor, '/daily-expenses', isDark),
            _chip(context, 'Wages', Icons.people_alt, AppTheme.accentColor, '/daily-wages', isDark),
            _chip(context, 'Payments', Icons.payment, AppTheme.secondaryColor, '/payments', isDark),
            _chip(context, 'Estimates', Icons.request_quote, AppTheme.warningColor, '/quotations', isDark),
            _chip(context, 'Reports', Icons.bar_chart, AppTheme.primaryColor, '/reports', isDark),
          ]),
          const SizedBox(height: 12),

          // Recent projects
          if (projects.isNotEmpty) ...[
            Text('Recent Projects', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: isDark ? Colors.white70 : AppTheme.primaryColor)),
            const SizedBox(height: 6),
            ...projects.take(5).map((p) => Card(
              margin: const EdgeInsets.only(bottom: 6),
              child: ListTile(
                dense: true,
                leading: CircleAvatar(backgroundColor: AppTheme.secondaryColor.withOpacity(0.1), child: Icon(Icons.folder, color: isDark ? const Color(0xFF60a5fa) : AppTheme.secondaryColor, size: 18)),
                title: Text(p['name'] ?? '', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
                subtitle: Text('${p['status'] ?? ''}'.replaceAll('_', ' '), style: TextStyle(fontSize: 10, color: isDark ? Colors.white30 : Colors.grey.shade500)),
                trailing: Text(p['client'] != null ? (p['client']['name'] ?? '') : '', style: TextStyle(fontSize: 10, color: isDark ? Colors.white30 : Colors.grey.shade500)),
                onTap: () => Navigator.pushNamed(context, '/projects'),
              ),
            )),
          ],
        ]),
      ),
    );
  }

  Widget _stat(String label, String val, IconData icon, Color color) => Container(
    decoration: BoxDecoration(gradient: LinearGradient(colors: [color, color.withOpacity(0.7)]), borderRadius: BorderRadius.circular(10)),
    padding: const EdgeInsets.all(12),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      Icon(icon, color: Colors.white.withOpacity(0.8), size: 20),
      const Spacer(),
      Text(val, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800)),
      Text(label, style: TextStyle(color: Colors.white.withOpacity(0.85), fontSize: 10), maxLines: 1),
    ]),
  );

  Widget _finRow(String label, String amt, Color color, bool isDark) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
    child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      Text(label, style: TextStyle(fontSize: 12, color: isDark ? Colors.white54 : Colors.black87)),
      Text(amt, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: color)),
    ]),
  );

  Widget _chip(BuildContext ctx, String label, IconData icon, Color color, String route, bool isDark) => ActionChip(
    avatar: Icon(icon, size: 16, color: isDark ? color.withOpacity(0.8) : color),
    label: Text(label, style: TextStyle(fontSize: 10, color: isDark ? Colors.white70 : Colors.black87)),
    backgroundColor: color.withOpacity(isDark ? 0.1 : 0.06),
    side: BorderSide(color: color.withOpacity(isDark ? 0.2 : 0.15)),
    onPressed: () => Navigator.pushNamed(ctx, route),
  );
}

// ─── NAV TAB ───
class _T { final String l; final IconData i; final Color c; final String r; const _T(this.l, this.i, this.c, this.r); }

class _NavTab extends StatelessWidget {
  final String title;
  final List<_T> tiles;
  const _NavTab({required this.title, required this.tiles});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: ListView(padding: const EdgeInsets.all(14), children: [
        const ConnectivityBanner(),
        GridView.count(
          crossAxisCount: 3, shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 10, crossAxisSpacing: 10, childAspectRatio: 1.0,
          children: tiles.map((t) => Card(
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () => Navigator.pushNamed(context, t.r),
              child: Padding(padding: const EdgeInsets.all(10), child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(color: t.c.withOpacity(isDark ? 0.12 : 0.08), shape: BoxShape.circle),
                    child: Icon(t.i, color: isDark ? t.c.withOpacity(0.8) : t.c, size: 24),
                  ),
                  const SizedBox(height: 6),
                  Text(t.l, textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: isDark ? Colors.white70 : AppTheme.primaryColor)),
                ],
              )),
            ),
          )).toList(),
        ),
      ]),
    );
  }
}

// ─── MORE TAB ───
class _MoreTab extends StatelessWidget {
  final AppProvider provider;
  const _MoreTab({required this.provider});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final themeProvider = context.watch<AppTheme>();
    final iconColor = isDark ? const Color(0xFF60a5fa) : AppTheme.secondaryColor;
    final textColor = isDark ? Colors.white : AppTheme.primaryColor;

    return Scaffold(
      appBar: AppBar(title: const Text('More')),
      body: ListView(children: [
        const ConnectivityBanner(),
        const SizedBox(height: 6),
        _tile(Icons.person, 'Profile', iconColor, textColor, () => Navigator.pushNamed(context, '/profile')),
        _tile(Icons.business, 'Company Settings', iconColor, textColor, () => Navigator.pushNamed(context, '/company-settings')),
        _tile(Icons.settings, 'Settings', iconColor, textColor, () => Navigator.pushNamed(context, '/settings')),
        const Divider(height: 1),

        // Dark mode toggle
        SwitchListTile(
          secondary: Icon(isDark ? Icons.dark_mode : Icons.light_mode, color: isDark ? const Color(0xFFfbbf24) : Colors.grey.shade600),
          title: Text('Dark Mode', style: TextStyle(fontSize: 13, color: textColor)),
          subtitle: Text(isDark ? 'Dark theme active' : 'Light theme active', style: TextStyle(fontSize: 11, color: isDark ? Colors.white30 : Colors.grey.shade500)),
          value: isDark,
          activeColor: const Color(0xFF4facfe),
          onChanged: (_) => themeProvider.toggleTheme(),
        ),
        const Divider(height: 1),

        // Connection status
        ListTile(
          leading: Icon(provider.isOnline ? Icons.cloud_done : Icons.wifi_off, color: provider.isOnline ? AppTheme.accentColor : AppTheme.dangerColor),
          title: Text(provider.isOnline ? 'Online' : 'Offline', style: TextStyle(fontSize: 13, color: textColor)),
          subtitle: Text(provider.isOnline ? 'Connected' : 'No internet', style: TextStyle(fontSize: 11, color: isDark ? Colors.white30 : Colors.grey.shade500)),
        ),
        const Divider(height: 1),

        ListTile(
          leading: Icon(Icons.info_outline, color: isDark ? Colors.white24 : Colors.grey),
          title: Text('App Version', style: TextStyle(fontSize: 13, color: textColor)),
          subtitle: Text('1.0.0', style: TextStyle(fontSize: 11, color: isDark ? Colors.white24 : Colors.grey.shade500)),
        ),
        const Divider(height: 1),

        ListTile(
          leading: const Icon(Icons.logout, color: AppTheme.dangerColor),
          title: const Text('Logout', style: TextStyle(fontSize: 13, color: AppTheme.dangerColor, fontWeight: FontWeight.w600)),
          onTap: () async {
            final ok = await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(
              title: const Text('Logout?'),
              content: const Text('Are you sure?'),
              actions: [TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')), TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Logout', style: TextStyle(color: AppTheme.dangerColor)))],
            ));
            if (ok == true && context.mounted) { await provider.logout(); if (context.mounted) Navigator.pushNamedAndRemoveUntil(context, '/login', (_) => false); }
          },
        ),
      ]),
    );
  }

  Widget _tile(IconData icon, String label, Color iconColor, Color textColor, VoidCallback onTap) => ListTile(
    leading: Icon(icon, color: iconColor),
    title: Text(label, style: TextStyle(fontSize: 13, color: textColor)),
    trailing: Icon(Icons.chevron_right, size: 18, color: textColor.withOpacity(0.3)),
    onTap: onTap,
  );
}
