import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../services/api_service.dart';
import '../../services/locale_service.dart';
import '../../utils/formatters.dart';
import '../../widgets/connectivity_banner.dart';

class ClientDetailScreen extends StatefulWidget {
  const ClientDetailScreen({super.key});

  @override
  State<ClientDetailScreen> createState() => _ClientDetailScreenState();
}

class _ClientDetailScreenState extends State<ClientDetailScreen> {
  final ApiService _api = ApiService();
  Map<String, dynamic>? _detail;
  bool _isLoading = true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_detail == null) {
      final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
      if (args != null) {
        _loadDetail(args['id']);
      }
    }
  }

  Future<void> _loadDetail(int id) async {
    setState(() => _isLoading = true);
    try {
      final data = await _api.getClientDetail(id);
      setState(() {
        _detail = data['data'] ?? data;
        _isLoading = false;
      });
    } catch (e) {
      // Fall back to passed arguments
      final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
      setState(() {
        _detail = args;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final locale = context.watch<LocaleService>();
    final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>? ?? {};
    final clientName = locale.tr(
      _detail?['name'] ?? args['name'],
      _detail?['name_ur'] ?? args['name_ur'],
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(locale.isUrdu ? 'کلائنٹ تفصیلات' : 'Client Detail'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: () => _loadDetail(_detail?['id'] ?? args['id']),
              child: ListView(
                padding: const EdgeInsets.all(12),
                children: [
                  const ConnectivityBanner(),
                  // Gradient header card
                  _buildHeaderCard(clientName, locale),
                  const SizedBox(height: 12),
                  // Info card
                  _buildInfoCard(locale),
                  const SizedBox(height: 12),
                  // Projects section
                  _buildSectionTitle(
                    locale.isUrdu ? 'پروجیکٹس' : 'Projects',
                    Icons.work_outline,
                  ),
                  const SizedBox(height: 6),
                  _buildProjectsList(locale),
                  const SizedBox(height: 12),
                  // Payment history
                  _buildSectionTitle(
                    locale.isUrdu ? 'ادائیگی کی تاریخ' : 'Payment History',
                    Icons.payment,
                  ),
                  const SizedBox(height: 6),
                  _buildPaymentHistory(locale),
                ],
              ),
            ),
    );
  }

  Widget _buildHeaderCard(String name, LocaleService locale) {
    final phone = _detail?['phone'] ?? '';
    final email = _detail?['email'] ?? '';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        gradient: const LinearGradient(
          colors: [AppTheme.primaryColor, AppTheme.secondaryColor],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: Colors.white.withOpacity(0.2),
                child: Text(
                  (name.isNotEmpty ? name[0] : '?').toUpperCase(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (phone.isNotEmpty)
                      Row(
                        children: [
                          const Icon(Icons.phone, size: 12, color: Colors.white70),
                          const SizedBox(width: 4),
                          Text(
                            phone,
                            style: const TextStyle(color: Colors.white70, fontSize: 12),
                          ),
                        ],
                      ),
                    if (email.isNotEmpty)
                      Row(
                        children: [
                          const Icon(Icons.email, size: 12, color: Colors.white70),
                          const SizedBox(width: 4),
                          Text(
                            email,
                            style: const TextStyle(color: Colors.white70, fontSize: 12),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard(LocaleService locale) {
    final cnic = _detail?['cnic'] ?? '-';
    final address = _detail?['address'] ?? '-';
    final city = _detail?['city'] ?? '-';
    final createdAt = Formatters.date(_detail?['created_at']?.toString());

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            _infoRow(Icons.badge_outlined, locale.isUrdu ? 'شناختی کارڈ' : 'CNIC', cnic),
            const Divider(height: 16),
            _infoRow(Icons.location_on_outlined, locale.isUrdu ? 'پتہ' : 'Address', address),
            const Divider(height: 16),
            _infoRow(Icons.location_city, locale.isUrdu ? 'شہر' : 'City', city),
            const Divider(height: 16),
            _infoRow(Icons.calendar_today, locale.isUrdu ? 'اندراج' : 'Registered', createdAt),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 16, color: Colors.grey.shade500),
        const SizedBox(width: 8),
        SizedBox(
          width: 80,
          child: Text(
            label,
            style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
          ),
        ),
      ],
    );
  }

  Widget _buildSectionTitle(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 18, color: AppTheme.primaryColor),
        const SizedBox(width: 6),
        Text(
          title,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppTheme.primaryColor),
        ),
      ],
    );
  }

  Widget _buildProjectsList(LocaleService locale) {
    final projects = (_detail?['projects'] as List<dynamic>?) ?? [];

    if (projects.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Center(
            child: Text(
              locale.isUrdu ? 'کوئی پروجیکٹ نہیں' : 'No projects',
              style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
            ),
          ),
        ),
      );
    }

    return Column(
      children: projects.map<Widget>((project) {
        final status = project['status'] ?? 'pending';
        final statusColor = _statusColor(status);

        return Card(
          margin: const EdgeInsets.only(bottom: 6),
          child: ListTile(
            dense: true,
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
            onTap: () {
              Navigator.pushNamed(context, '/projects/detail', arguments: project);
            },
            leading: CircleAvatar(
              radius: 16,
              backgroundColor: statusColor.withOpacity(0.1),
              child: Icon(Icons.work, size: 16, color: statusColor),
            ),
            title: Text(
              locale.tr(project['name'], project['name_ur']),
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
            ),
            subtitle: Text(
              Formatters.currency(project['budget']),
              style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
            ),
            trailing: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: statusColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                status.replaceAll('_', ' '),
                style: TextStyle(fontSize: 10, color: statusColor, fontWeight: FontWeight.w600),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildPaymentHistory(LocaleService locale) {
    final payments = (_detail?['payments'] as List<dynamic>?) ?? [];

    if (payments.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Center(
            child: Text(
              locale.isUrdu ? 'کوئی ادائیگی نہیں' : 'No payments',
              style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
            ),
          ),
        ),
      );
    }

    return Column(
      children: payments.map<Widget>((payment) {
        return Card(
          margin: const EdgeInsets.only(bottom: 6),
          child: ListTile(
            dense: true,
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
            leading: CircleAvatar(
              radius: 16,
              backgroundColor: AppTheme.accentColor.withOpacity(0.1),
              child: const Icon(Icons.payments, size: 16, color: AppTheme.accentColor),
            ),
            title: Text(
              Formatters.currency(payment['amount']),
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            ),
            subtitle: Text(
              '${payment['method'] ?? 'cash'} • ${Formatters.date(payment['payment_date']?.toString())}',
              style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
            ),
            trailing: Text(
              payment['project']?['name'] ?? '-',
              style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
            ),
          ),
        );
      }).toList(),
    );
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'in_progress':
        return AppTheme.accentColor;
      case 'completed':
        return AppTheme.secondaryColor;
      case 'on_hold':
        return AppTheme.warningColor;
      case 'cancelled':
        return AppTheme.dangerColor;
      default:
        return Colors.grey;
    }
  }
}
