import 'package:flutter/material.dart';
import '../../config/theme.dart';
import '../../services/api_service.dart';
import '../../services/locale_service.dart';
import '../../utils/formatters.dart';
import '../../widgets/connectivity_banner.dart';
import 'package:provider/provider.dart';

class LaborListScreen extends StatefulWidget {
  const LaborListScreen({super.key});

  @override
  State<LaborListScreen> createState() => _LaborListScreenState();
}

class _LaborListScreenState extends State<LaborListScreen> {
  final ApiService _api = ApiService();
  List<dynamic> _labor = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadLabor();
  }

  Future<void> _loadLabor() async {
    setState(() => _isLoading = true);
    try {
      final data = await _api.getLabor();
      setState(() {
        _labor = data['data'] ?? [];
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final locale = context.watch<LocaleService>();

    return Scaffold(
      appBar: AppBar(
        title: Text(locale.isUrdu ? 'مزدور' : 'Labor'),
        actions: [
          IconButton(icon: const Icon(Icons.event_available), onPressed: () => Navigator.pushNamed(context, '/daily-wages')),
        ],
      ),
      body: Column(
        children: [
          const ConnectivityBanner(),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : RefreshIndicator(
                    onRefresh: _loadLabor,
                    child: ListView.builder(
                      padding: const EdgeInsets.all(12),
                      itemCount: _labor.length,
                      itemBuilder: (_, i) => _buildLaborCard(_labor[i], locale),
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildLaborCard(Map<String, dynamic> labor, LocaleService locale) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ExpansionTile(
        leading: CircleAvatar(
          backgroundColor: AppTheme.primaryColor.withOpacity(0.1),
          child: Text(
            (labor['name'] ?? 'L')[0].toUpperCase(),
            style: const TextStyle(color: AppTheme.primaryColor, fontWeight: FontWeight.bold),
          ),
        ),
        title: Text(
          locale.tr(labor['name'], labor['name_ur']),
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          '${locale.tr(labor['work_type'], labor['work_type_ur'])} • ${Formatters.currency(labor['daily_wage'])}/day',
          style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
        ),
        children: [
          FutureBuilder<Map<String, dynamic>>(
            future: _api.getLaborDetail(labor['id']),
            builder: (context, snapshot) {
              if (!snapshot.hasData) return const Padding(padding: EdgeInsets.all(16), child: Center(child: CircularProgressIndicator()));

              final detail = snapshot.data!;
              return Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: Column(
                  children: [
                    _detailRow(locale.isUrdu ? 'فون' : 'Phone', detail['phone'] ?? '-'),
                    _detailRow(locale.isUrdu ? 'کل کمائی' : 'Total Earned', Formatters.currency(detail['total_earned'])),
                    _detailRow(locale.isUrdu ? 'کل ادائیگی' : 'Total Paid', Formatters.currency(detail['total_paid'])),
                    _detailRow(locale.isUrdu ? 'پیشگی' : 'Advances', Formatters.currency(detail['total_advances'])),
                    const Divider(),
                    _detailRow(
                      locale.isUrdu ? 'بقایا' : 'Balance',
                      Formatters.currency(detail['balance']),
                      valueColor: (detail['balance'] ?? 0) > 0 ? AppTheme.dangerColor : AppTheme.accentColor,
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _detailRow(String label, String value, {Color? valueColor}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(fontSize: 13, color: Colors.grey.shade700)),
          Text(value, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: valueColor)),
        ],
      ),
    );
  }
}
